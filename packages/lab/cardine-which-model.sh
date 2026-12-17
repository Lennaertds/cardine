#!/usr/bin/env bash
# cardine-which-model.sh — which models are usable right now?
#
# Measures response time for every model in the active profiles
# (ACP primary, repo-specific secondary) and combines with live pricing
# from the DeepInfra API and the Artificial Analysis Coding Agent Index.
# Ranks by that coding score, then speed and price. Skips stale models.
#
# Usage:
#   bash packages/lab/cardine-which-model.sh
#   make which-model
#   cardine-lab which-model
set -euo pipefail

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
LAB_DIR="$(cd "$(dirname "${SELF}")" && pwd)"
DSH_HOME_DIR="${DSH_HOME:-${HOME}/.dsh}"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
DSH_ENV_FILE="${DSH_HOME_DIR}/.env"
RENDERER="$LAB_DIR/cardine-which-model-render.py"

# ── Profile detection ──────────────────────────────────────────────
# One profile: cardine (specs/cardine-profile.md) is the primary. It sets
# workspaceRoot to ~/Documents, an ancestor of each repo it opens, so pick the
# profile the project is under.
ACP_PROFILE="$DSH_HOME_DIR/profiles/cardine/cordis.patch.yml"
REPO_PROFILE=""
for p in "$DSH_HOME_DIR"/profiles/*/cordis.patch.yml; do
  [[ -f "$p" ]] || continue
  root="$(awk '/^ *workspaceRoot:/{sub(/^ *workspaceRoot: */,""); print; exit}' "$p")"
  root="${root%/}/"
  if [[ "${PROJECT_DIR%/}/" == "$root"* ]]; then
    REPO_PROFILE="$p"
    break
  fi
done
PROFILE="${REPO_PROFILE:-$ACP_PROFILE}"
SECONDARY=""

# ── API key ────────────────────────────────────────────────────────
API_KEY=""
if [[ -f "$DSH_ENV_FILE" ]]; then
  API_KEY="$(grep '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" | head -1 | cut -d= -f2- || true)"
fi

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; DIM='\033[2m'; NC='\033[0m'

if [[ -z "$API_KEY" ]]; then
  echo -e "${RED}✗${NC} No API key found in $DSH_ENV_FILE"
  if [[ "$DSH_HOME_DIR" != "${HOME}/.dsh" ]]; then
    echo "  Note: DSH_HOME is set to '$DSH_HOME_DIR' (not the default ${HOME}/.dsh), so the key is looked up there."
  fi
  echo "  The key must live in ${HOME}/.dsh/.env -- outside the workspace, chmod 600:"
  echo "      DEEPSEEK_API_KEY=sk-..."
  echo "  An '.env' inside the workspace is masked by the sandbox (cardine-bwrap + secrets-guard),"
  echo "  so it reads empty and is never the fix. Do not create one there. Fill in ${HOME}/.dsh/.env and re-run."
  exit 1
fi

echo -e "${BOLD}🔍 cardine-which-model${NC}  $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# ── Fetch pricing ─────────────────────────────────────────────────
echo -ne "  Fetching pricing... "
pricing_json="$(curl -sS -m 20 -H "Authorization: Bearer $API_KEY" \
  "https://api.deepinfra.com/v1/openai/models" 2>/dev/null || echo "")"
if [[ -z "$pricing_json" ]]; then
  echo -e "${RED}failed${NC}"
  exit 1
fi
echo -e "${GREEN}done${NC}"

# Coding Agent Index from the public leaderboard page. The free models API
# leaves the coding index null, and the coding-agents API is a paid tier.
# A failed fetch does not hide speed and price.
echo -ne "  Fetching coding scores... "
coding_html="$(mktemp)"
coding_json='{}'
if curl -fsS -m 25 -A 'cardine-which-model' -o "$coding_html" \
  'https://artificialanalysis.ai/agents/coding-agents' 2>/dev/null; then
  coding_json="$(python3 "$RENDERER" --coding-json "$coding_html" 2>/dev/null || echo '{}')"
  echo -e "${GREEN}done${NC}"
else
  echo -e "${YELLOW}unavailable${NC}"
fi
rm -f "$coding_html"

# ── Extract models from profiles ──────────────────────────────────
MODEL_IDS=()
MODEL_NAMES=()

merge_models() {
  local f="$1"
  [[ ! -f "$f" ]] && return
  while IFS='|' read -r id name; do
    [[ -z "$id" ]] && continue
    local found=0
    for existing in "${MODEL_IDS[@]-}"; do
      [[ "$existing" = "$id" ]] && found=1 && break
    done
    [[ "$found" -eq 0 ]] && MODEL_IDS+=("$id") && MODEL_NAMES+=("$name")
  done < <(paste -d'|' \
    <(grep -E '^[[:space:]]+- id: [^[:space:]]+/' "$f" | sed 's/.*id: //' | tr -d ' ') \
    <(grep -E '^[[:space:]]+name: ' "$f" | sed 's/.*name: //' | tr -d '"') )
}

# The model/provider list no longer lives in the profiles: install-lab.sh moved
# it to the shared patch (~/.dsh/shared/models.patch.yml) applied via --patch, so
# a profile that follows ADR 0008 has no `- id: .../model` rows. Merge that
# shared patch here too, or `make which-model` would list zero models.
# Fallback: read directly from models.yml when the patch does not exist yet.
SHARED_MODELS="$DSH_HOME_DIR/shared/models.patch.yml"
if [[ -f "$SHARED_MODELS" ]]; then
  merge_models "$SHARED_MODELS"
elif [[ -f "${LAB_DIR}/models.yml" ]]; then
  merge_models "${LAB_DIR}/models.yml"
fi

merge_models "$PROFILE"
if [[ -n "$SECONDARY" ]]; then
  merge_models "$SECONDARY"
fi

echo "  Profile:       $PROFILE"
[[ -n "$SECONDARY" ]] && echo "  Also from:     $SECONDARY"
echo "  Models found:  ${#MODEL_IDS[@]}"
echo ""

# ── Ping each model ────────────────────────────────────────────────
echo -e "${BOLD}  ⏱  Testing model response times...${NC}"
TIMEOUT_S=14
TIMINGS_JSON=""

for i in "${!MODEL_IDS[@]}"; do
  mid="${MODEL_IDS[$i]}"
  short="${mid#deepseek-ai/}"
  echo -ne "    $short... "

  start_ns="$(date +%s%N)"
  resp="$(curl -sS -m "$TIMEOUT_S" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $API_KEY" \
    -d '{"model":"'"$mid"'","messages":[{"role":"user","content":"say OK"}],"max_tokens":3,"stream":false}' \
    "https://api.deepinfra.com/v1/openai/chat/completions" 2>&1)" || true
  elapsed_ms=$(( ($(date +%s%N) - start_ns) / 1000000 ))

  if echo "$resp" | grep -q '"content"' 2>/dev/null; then
    ttft=$(echo "$resp" | grep -o '"time_to_first_token":[0-9.]*' | head -1 | cut -d: -f2 || echo "$elapsed_ms")
    ttft_int="${ttft%.*}"
    echo -e "${GREEN}${elapsed_ms}ms${NC} (first token: ${ttft_int}ms)"
    status="ok"
  elif echo "$resp" | grep -q "429\|rate_limit" 2>/dev/null; then
    echo -e "${YELLOW}429 rate limited${NC}"
    status="rate_limited"; ttft_int=9999
  elif echo "$resp" | grep -q "503\|overloaded" 2>/dev/null; then
    echo -e "${YELLOW}503 overloaded${NC}"
    status="overloaded"; ttft_int=9999
  elif [[ "$elapsed_ms" -ge 11000 ]]; then
    echo -e "${RED}timeout (${elapsed_ms}ms)${NC}"
    status="timeout"; ttft_int=9999
  else
    echo -e "${RED}failed (${elapsed_ms}ms)${NC}"
    status="failed"; ttft_int=9999
  fi

  TIMINGS_JSON+="{\"id\":\"$mid\",\"total_ms\":$elapsed_ms,\"ttft_ms\":$ttft_int,\"status\":\"$status\"},"
done
TIMINGS_JSON="[${TIMINGS_JSON%,}]"

# ── Encode model names to JSON ─────────────────────────────────────
model_json="$(python3 -c "
import json
ids = [${MODEL_IDS[@]+$(printf '"%s",' "${MODEL_IDS[@]}")}]
names = [${MODEL_NAMES[@]+$(printf '"%s",' "${MODEL_NAMES[@]}")}]
print(json.dumps({'ids': ids, 'names': names}))
")"

# ── Render results ─────────────────────────────────────────────────
echo ""
echo -ne "  Rendering... "
python3 "$RENDERER" "$pricing_json" "$TIMINGS_JSON" "$model_json" "$coding_json"
echo -e "${GREEN}done${NC}"
