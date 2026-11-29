#!/usr/bin/env bash
# cardine-status.sh — check the status of DSH, Jarvis and related tooling.
#
# Usage:
#   bash packages/lab/cardine-status.sh              (default check)
#   bash packages/lab/cardine-status.sh --json       (machine-readable output)
#   bash packages/lab/cardine-status.sh --verbose    (extra detail)
#   bash packages/lab/cardine-status.sh --fix        (repair sandbox paths in the DSH profile)
#
# This script is idempotent. --fix only writes to the DSH profile.
set -euo pipefail

###############################################################################
# Configuration
###############################################################################
DSH_BIN="${HOME}/.local/bin/dsh"
JARVIS_SERVER="${HOME}/.local/bin/jarvis-server"
JARVIS_CLI="${HOME}/.local/bin/jarvis"
JARVIS_BIN_DIR="${HOME}/.jarvis/bin"
DSH_ENV_FILE="${HOME}/.dsh/.env"
ZED_SETTINGS="${HOME}/.config/zed/settings.json"
NODE_MIN_MAJOR=24
NODE_MIN_MINOR=9
# Two different roots, and the distinction is essential:
#
#   PROJECT_DIR — the project you work in (workspaceRoot, index, scripts/).
#                 The git root of $PWD, the way install-lab.sh does it.
#   LAB_DIR     — this script's folder: the lab package itself. In the repo that is
#                 <repo>/packages/lab/; via `npm i -g @lennaertds/cardine-lab`
#                 it is <prefix>/lib/node_modules/@lennaertds/cardine-lab/.
#
# Never derive LAB_DIR from PROJECT_DIR (`${PROJECT_DIR}/packages/lab`): it
# does not exist in an arbitrary project or an npm install, and then
# the status cannot find cardine-bwrap and the slice-check.
SELF="$(readlink -f "${BASH_SOURCE[0]}")"
LAB_DIR="$(cd "$(dirname "${SELF}")" && pwd)"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
# DSH_HOME wins, the way DSH itself finds the profile. The cardine profile
# (specs/cardine-profile.md) sets workspaceRoot to ~/Documents, an ANCESTOR of
# each repo it opens, so match "project is under the root". The single default
# is `cardine`.
DSH_HOME_DIR="${DSH_HOME:-${HOME}/.dsh}"
DSH_PROFILE=""
for p in "${DSH_HOME_DIR}"/profiles/*/cordis.patch.yml; do
  [ -f "$p" ] || continue
  root="$(awk '/^ *workspaceRoot:/{sub(/^ *workspaceRoot: */,""); print; exit}' "$p")"
  root="${root%/}/"
  if [[ "${PROJECT_DIR%/}/" == "$root"* ]]; then
    DSH_PROFILE="$p"
    break
  fi
done
[ -n "$DSH_PROFILE" ] || DSH_PROFILE="${DSH_HOME_DIR}/profiles/cardine/cordis.patch.yml"
VERBOSE=false
JSON=false
FIX=false
# Detect whether we are in a DSH/bwrap sandbox
IN_SANDBOX=false
if [ -n "${DSH_SESSION_ID:-}" ] && [ -n "${DSH_SHELL:-}" ]; then
  IN_SANDBOX=true
fi

# Parse flags
for arg in "$@"; do
  case "$arg" in
    --verbose|-v) VERBOSE=true ;;
    --json|-j)    JSON=true ;;
    --fix|-f)     FIX=true ;;
  esac
done

###############################################################################
# Helper-functies
###############################################################################
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BOLD='\033[1m'
NC='\033[0m'

# Store results for the JSON output
RESULTS=()
FAILED=0
WARNED=0

pass() {
  local label="$1" detail="${2:-}"
  RESULTS+=("{\"component\":\"${label}\",\"status\":\"ok\",\"detail\":\"${detail}\"}")
  if ! $JSON; then
    printf "  ${GREEN}✓${NC} %s" "$label"
    $VERBOSE && [ -n "$detail" ] && printf " — %s" "$detail"
    echo ""
  fi
}

fail() {
  local label="$1" detail="${2:-}"
  RESULTS+=("{\"component\":\"${label}\",\"status\":\"fail\",\"detail\":\"${detail}\"}")
  FAILED=$((FAILED + 1))
  if ! $JSON; then
    printf "  ${RED}✗${NC} %s" "$label"
    $VERBOSE && [ -n "$detail" ] && printf " — %s" "$detail"
    echo ""
  fi
}

warn() {
  local label="$1" detail="${2:-}"
  RESULTS+=("{\"component\":\"${label}\",\"status\":\"warn\",\"detail\":\"${detail}\"}")
  WARNED=$((WARNED + 1))
  if ! $JSON; then
    printf "  ${YELLOW}~${NC} %s" "$label"
    $VERBOSE && [ -n "$detail" ] && printf " — %s" "$detail"
    echo ""
  fi
}

header() {
  if ! $JSON; then
    echo ""
    echo "${BOLD}$1${NC}"
  fi
}

###############################################################################
# 0. Sandbox status
###############################################################################
header "0. Sandbox / bwrap"

if $IN_SANDBOX; then
  pass "sandbox" "actief (DSH_SESSION_ID=${DSH_SESSION_ID:0:8}...)"
  # Check of ~/.dsh persistent is
  if [ -d "${HOME}/.dsh" ] && [ -f "${HOME}/.dsh/profiles/cardine/cordis.patch.yml" ]; then
    pass "~/.dsh persistent" "profiel bereikbaar binnen sandbox"
  else
    warn "~/.dsh persistent" "not found — the bwrap mount does not work yet"
  fi
else
  warn "sandbox" "not detected (no DSH_SESSION_ID/DSH_SHELL)"
fi

if [ "$(ps -p 1 -o comm= 2>/dev/null || true)" = "bwrap" ]; then
  pass "PID 1" "bwrap"
elif $IN_SANDBOX; then
  fail "PID 1" "not bwrap"
else
  warn "PID 1" "this shell is not in the cage"
fi

mount_line="$(awk -v dir="$PROJECT_DIR" '$5 == dir { print $0; exit }' /proc/self/mountinfo 2>/dev/null || true)"
case "$mount_line" in
  *overlay*)
    fail "write route" "overlay — a write disappears (ADR 0017 expects a bind)"
    ;;
  "")
    if $IN_SANDBOX; then
      warn "write route" "no mountinfo for $PROJECT_DIR"
    else
      warn "write route" "not in the cage"
    fi
    ;;
  *)
    pass "schrijfroute" "bind"
    ;;
esac

if [ -f "$DSH_PROFILE" ]; then
  if grep -q 'policy: never' "$DSH_PROFILE" \
    && grep -q 'mode: workspace-write' "$DSH_PROFILE" \
    && ! grep -q 'process.cwd()' "$DSH_PROFILE"; then
    if grep -q 'write: false' "$DSH_PROFILE" || grep -q 'write: true' "$DSH_PROFILE"; then
      pass "profiel" "$(basename "$(dirname "$DSH_PROFILE")") — workspace-write, approval never"
    else
      warn "profile" "$DSH_PROFILE — tool-fs write knob missing"
    fi
  else
    warn "profile" "differs from ADR 0017 — run install-lab.sh and restart DSH"
  fi
else
  warn "profile" "not found ($DSH_PROFILE)"
fi

###############################################################################
# 1. DSH — DeepSeek Harness
###############################################################################
header "1. DSH (DeepSeek Harness)"

if [ -x "$DSH_BIN" ]; then
  DSH_VER=$("$DSH_BIN" --version 2>/dev/null | head -1 || echo "onbekend")
  if echo "$DSH_VER" | grep -qE '[0-9]+\.[0-9]+\.[0-9]+'; then
    pass "dsh" "versie $DSH_VER op $DSH_BIN"
  else
    warn "dsh" "binary ok but version not recognised: $DSH_VER"
  fi
else
  fail "dsh" "binary not found at $DSH_BIN — run packages/lab/install-lab.sh"
fi

###############################################################################
# 2. jarvis-server & jarvis CLI
###############################################################################
header "2. Jarvis"

if [ -x "$JARVIS_SERVER" ]; then
  JARVIS_VER=$("$JARVIS_CLI" --version 2>/dev/null || true)
  pass "jarvis-server" "gevonden op $JARVIS_SERVER${JARVIS_VER:+ — $JARVIS_VER}"
else
  # Check via uv tool
  if command -v uv &>/dev/null && uv tool list 2>/dev/null | grep -q jarvis-mcp; then
    warn "jarvis-server" "binary not at $JARVIS_SERVER, but installed via uv"
  else
    fail "jarvis-server" "not found — run packages/lab/install-lab.sh"
  fi
fi

if [ -x "$JARVIS_CLI" ]; then
  pass "jarvis CLI" "gevonden op $JARVIS_CLI"
else
  fail "jarvis CLI" "not found"
fi

###############################################################################
# 3. Zoekt + SCIP binaries
###############################################################################
header "3. Zoekt + SCIP binaries"

ZOEKT_OK=true
for bin in zoekt-git-index zoekt-webserver; do
  if [ -x "${JARVIS_BIN_DIR}/${bin}" ]; then
    pass "${bin}" "gevonden in $JARVIS_BIN_DIR"
  else
    fail "${bin}" "not found in $JARVIS_BIN_DIR"
    ZOEKT_OK=false
  fi
done

SCIP_OK=true
for bin in scip; do
  if [ -x "${JARVIS_BIN_DIR}/${bin}" ]; then
    pass "${bin}" "gevonden in $JARVIS_BIN_DIR"
  else
    warn "${bin}" "not found — only needed for SCIP indexing"
    SCIP_OK=false
  fi
done

if [ -x "${JARVIS_BIN_DIR}/scip-python" ]; then
  pass "scip-python" "gevonden"
else
  warn "scip-python" "not found — optional for Python SCIP indexing"
fi

###############################################################################
# 4. DSH ACP-profiel
###############################################################################
header "4. DSH cardine-profiel"

# DSH loads the profile from DSH_HOME, not necessarily ~/.dsh
DSH_HOME_DIR="${DSH_HOME:-${HOME}/.dsh}"
DSH_PROFILE_ACTUAL="${DSH_HOME_DIR}/profiles/cardine/cordis.patch.yml"

# The runner path is a top-level "- /path/cardine-bwrap" line (4 spaces in the
# generated file). An unanchored 'jarvis-server' also matches the mcp-jarvis
# 'cwd:' line, so the check must name the executable.
if [ -f "$DSH_PROFILE_ACTUAL" ]; then
  if grep -q 'deepinfra' "$DSH_PROFILE_ACTUAL" 2>/dev/null && \
     grep -qE '^[[:space:]]+[-*][[:space:]]+\S*/cardine-bwrap[[:space:]]*$' "$DSH_PROFILE_ACTUAL" 2>/dev/null && \
     grep -q 'sandbox-policy' "$DSH_PROFILE_ACTUAL" 2>/dev/null; then
    pass "DSH profiel" "$DSH_PROFILE_ACTUAL (deepinfra + jarvis + sandbox)"
  else
    warn "DSH profile" "$DSH_PROFILE_ACTUAL exists but lacks components"
  fi
elif [ -f "$DSH_PROFILE" ]; then
  # Fallback to ~/.dsh for when DSH_HOME is not set
  if grep -q 'deepinfra' "$DSH_PROFILE" 2>/dev/null && \
     grep -qE '^[[:space:]]+[-*][[:space:]]+\S*/cardine-bwrap[[:space:]]*$' "$DSH_PROFILE" 2>/dev/null && \
     grep -q 'sandbox-policy' "$DSH_PROFILE" 2>/dev/null; then
    pass "DSH profiel" "$DSH_PROFILE (deepinfra + jarvis + sandbox)"
  else
    warn "DSH profile" "$DSH_PROFILE exists but lacks components"
  fi
else
  fail "DSH profile" "not found in $DSH_PROFILE_ACTUAL or $DSH_PROFILE — run packages/lab/install-lab.sh"
fi

###############################################################################
# 4b. Shared model patch (ADR 0008, DRY) - profiles must NOT inline models
###############################################################################
header "4b. Shared DeepInfra model patch (one source of truth)"

SHARED_MODELS="${HOME}/.dsh/shared/models.patch.yml"
if [ -f "$SHARED_MODELS" ]; then
  pass "shared model patch" "$SHARED_MODELS"
else
  fail "shared model patch" "missing $SHARED_MODELS - run install-lab.sh to create it"
fi

# A profile that still inlines the llm-pi-ai deepinfra model/provider block is
# the old duplicated state: models would NOT come from the shared patch, so a
# model added there would not reach that project. Flag it; --fix strips the
# inlined block (the shared patch then applies via --patch on the server).
for p in "${DSH_HOME_DIR}"/profiles/*/cordis.patch.yml; do
  [ -f "$p" ] || continue
  # The old install-lab embedded "- id: llm-pi-ai" plus a deepinfra block.
  # A profile respecting ADR 0008 has neither.
  if grep -q '^- id: llm-pi-ai' "$p" 2>/dev/null && grep -q 'deepinfra' "$p" 2>/dev/null; then
    fail "profile inlines models" "$p (edit $SHARED_MODELS instead)"
    if $FIX; then
      if ! $JSON; then echo "    ${BOLD}--- ${GREEN}FIX${NC}: stripping inlined model block from $p${NC}"; fi
      # Drop lines from "# Generated by" through the agent-default-model block,
      # i.e. everything before the "- id: tool-web" marker.
      awk 'BEGIN{skip=0}
           /^# Generated/{print; skip=1; next}
           skip && /^- id: llm-pi-ai/{skip=2; next}
           skip==2 && /^- id: tool-web/{skip=0; print; next}
           skip==2{next}
           skip==1 && /^- id: tool-web/{skip=0; print; next}
           {print}' "$p" > "$p.tmp" && mv "$p.tmp" "$p"
      if grep -q -- 'llm-pi-ai' "$p" 2>/dev/null; then
        fail "profile strip FAILED" "$p"
      else
        pass "profile stripped" "$p (models now via shared patch)"
      fi
    fi
  else
    pass "profile has no inlined models" "$p"
  fi
done

# Zed server: args must carry --patch so a Zed-started thread loads the shared
# models. install-lab.sh writes it; a stale/old file lacks it.
if [ -f "$ZED_SETTINGS" ]; then
  if grep -q -- '--patch' "$ZED_SETTINGS" 2>/dev/null; then
    pass "Zed servers use --patch" "$ZED_SETTINGS"
  else
    fail "Zed servers missing --patch" "re-run: bash packages/lab/install-lab.sh"
  fi
else
  fail "Zed settings" "not found: $ZED_SETTINGS - run install-lab.sh"
fi

# 5. API-key
###############################################################################
header "5. API-key (credentials)"

if [ -f "$DSH_ENV_FILE" ]; then
  if grep -q '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" 2>/dev/null; then
    KEY_VAL=$(grep '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" | head -1 | cut -d= -f2)
    if [ -n "$KEY_VAL" ]; then
      KEY_PREVIEW="${KEY_VAL:0:8}...${KEY_VAL: -4}"
      pass "API-key" "$DSH_ENV_FILE ($KEY_PREVIEW)"
    else
      fail "API key" "$DSH_ENV_FILE exists but DEEPSEEK_API_KEY is empty"
    fi
  else
    fail "API key" "$DSH_ENV_FILE has no DEEPSEEK_API_KEY"
  fi
else
  fail "API key" "$DSH_ENV_FILE not found — run packages/lab/install-lab.sh"
fi

###############################################################################
# 6. Node-versie
###############################################################################
header "6. Node.js"

if command -v node &>/dev/null; then
  NODE_VER="$(node --version | sed 's/^v//')"
  NODE_MAJOR="${NODE_VER%%.*}"
  NODE_MINOR="${NODE_VER#*.}"
  NODE_MINOR="${NODE_MINOR%%.*}"
  if [ "$NODE_MAJOR" -lt "$NODE_MIN_MAJOR" ] || \
     { [ "$NODE_MAJOR" -eq "$NODE_MIN_MAJOR" ] && [ "$NODE_MINOR" -lt "$NODE_MIN_MINOR" ]; }; then
    fail "node" "v$NODE_VER — minimum is v$NODE_MIN_MAJOR.$NODE_MIN_MINOR"
  else
    pass "node" "v$NODE_VER (≥ v$NODE_MIN_MAJOR.$NODE_MIN_MINOR)"
  fi
else
  fail "node" "not on PATH"
fi

###############################################################################
# 7. cardine's own Node packages
###############################################################################
header "7. Cardine packages"

CARDINE_PKG="${LAB_DIR}/package.json"
if [ -f "$CARDINE_PKG" ]; then
  CARDINE_VER=$(node -e "const p=require('${CARDINE_PKG}'); console.log(p.version||'onbekend')" 2>/dev/null || echo "onbekend")
  pass "cardine" "versie $CARDINE_VER"
else
  warn "cardine" "no package.json in $LAB_DIR"
fi

# Check cardine-slice-check package
SLICE_PKG="${LAB_DIR}/cardine-slice-check/package.json"
if [ -f "$SLICE_PKG" ]; then
  SLICE_VER=$(node -e "const p=require('${SLICE_PKG}'); console.log(p.version||'onbekend')" 2>/dev/null || echo "onbekend")
  pass "cardine-slice-check" "versie $SLICE_VER"
else
  warn "cardine-slice-check" "no package.json"
fi

###############################################################################
# 8. Stale Jarvis lockfiles?
###############################################################################
header "8. Stale Jarvis locks"

STALE_LOCKS=false
if [ -d "${HOME}/.jarvis" ]; then
  for lock in "${HOME}/.jarvis"/index-*.lock; do
    [ -e "$lock" ] || continue
    pid=$(cat "$lock" 2>/dev/null || true)
    if [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; then
      STALE_LOCKS=true
      if $FIX; then
        rm -f "$lock" 2>/dev/null || true
        pass "stale lock cleaned up" "$lock (PID $pid no longer exists)"
      else
        fail "stale lock" "$lock (PID $pid no longer exists — run with --fix to clean up)"
      fi
    else
      pass "lock actief" "$lock (PID $pid)"
    fi
  done
fi
if ! $STALE_LOCKS; then
  $VERBOSE && pass "jarvis locks" "no stale locks in ${HOME}/.jarvis/"
fi

###############################################################################
# 9. Is de repo geïndexeerd?
###############################################################################
header "9. Repo-indexering"

if [ -x "$JARVIS_CLI" ]; then
  INDEX_STATUS=$("$JARVIS_CLI" get-index-status "$PROJECT_DIR" 2>/dev/null || true)
  if echo "$INDEX_STATUS" | grep -qiE 'indexed.*true|freshness.*fresh' 2>/dev/null; then
    pass "jarvis index" "cardine repo is geïndexeerd"
  elif echo "$INDEX_STATUS" | grep -qi 'indexed.*false' 2>/dev/null; then
    warn "jarvis index" "the cardine repo is not indexed yet — run: make index"
  else
    warn "jarvis index" "status not determined (run: make index)"
  fi
else
  warn "jarvis index" "jarvis CLI not available to check the index status"
fi

###############################################################################
# 10. DSH integratietest (optioneel)
###############################################################################
header "10. DSH integratietest (snel)"

if [ -x "$DSH_BIN" ]; then
  echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' | \
    "$DSH_BIN" --profile cardine 2>&1 | head -5 | grep -q 'session/new' && \
    pass "dsh integratietest" "DSH start correct op met --profile cardine" || \
    warn "dsh integration test" "could not start DSH briefly — check that the API key and config are right"
else
  warn "dsh integration test" "skipped — DSH not available"
fi

###############################################################################
# 11. Sandbox-configuratie en fixes
###############################################################################
header "11. Sandbox-configuratie"

CARDINE_BWRAP_EXPECTED="${LAB_DIR}/cardine-bwrap"
SLICE_CHECK_EXPECTED="${LAB_DIR}/cardine-slice-check/index.js"
SANDBOX_OK=true

# 11a. Bestaat cardine-bwrap op de verwachte plek?
if [ -f "$CARDINE_BWRAP_EXPECTED" ]; then
  pass "cardine-bwrap" "gevonden op $CARDINE_BWRAP_EXPECTED"
else
  fail "cardine-bwrap" "not found at $CARDINE_BWRAP_EXPECTED"
  SANDBOX_OK=false
fi

# 11a2. Bewaakt cardine-bwrap de .env-grens?
# ADR 0017 chooses --bind (no overlay) and masks secrets with a read-only bind of
# an empty file. The earlier 'overlay-src' check looked at the old setup.
if [ -f "$CARDINE_BWRAP_EXPECTED" ]; then
  SECRET_CHECK="${LAB_DIR}/scripts/check-bwrap-secrets.sh"
  BWRAP_HAS_BIND=false
  BWRAP_MASKS=false
  grep -q -- '--bind "\$src"' "$CARDINE_BWRAP_EXPECTED" 2>/dev/null && BWRAP_HAS_BIND=true
  grep -q -- '--ro-bind "\$mask_file"' "$CARDINE_BWRAP_EXPECTED" 2>/dev/null && BWRAP_MASKS=true
  if $BWRAP_HAS_BIND && $BWRAP_MASKS && [ -f "$SECRET_CHECK" ]; then
    pass "secrets-grens" "cardine-bwrap bindt de workspace en maskeert .env/keys (bewijs: make sandbox-secrets)"
  else
    if ! $BWRAP_HAS_BIND; then
      fail "secrets boundary" "cardine-bwrap does not bind the workspace with --bind (ADR 0017)"
    elif ! $BWRAP_MASKS; then
      fail "secrets boundary" "cardine-bwrap does not mask .env/keys — old version? (make sandbox-secrets)"
    else
      fail "secrets boundary" "evidence missing: $SECRET_CHECK not found"
    fi
    SANDBOX_OK=false
  fi
fi

# 11b. Bestaat slice-check op de verwachte plek?
if [ -f "$SLICE_CHECK_EXPECTED" ]; then
  pass "cardine-slice-check" "gevonden op $SLICE_CHECK_EXPECTED"
else
  fail "cardine-slice-check" "not found at $SLICE_CHECK_EXPECTED"
  SANDBOX_OK=false
fi

# 11c. Check the DSH profile: is the path to cardine-bwrap right?
if [ -f "$DSH_PROFILE" ]; then
  BWRAP_IN_PROFILE=$(grep -o '/[^"]*cardine-bwrap' "$DSH_PROFILE" 2>/dev/null || head -1)
  if [ -n "$BWRAP_IN_PROFILE" ]; then
    if [ "$BWRAP_IN_PROFILE" = "$CARDINE_BWRAP_EXPECTED" ]; then
      pass "DSH profiel → cardine-bwrap" "pad klopt: $BWRAP_IN_PROFILE"
    elif [ -f "$BWRAP_IN_PROFILE" ]; then
      # Another install that does exist (repo next to npm) is not an error:
      # the profile starts a working wrapper. Only a dead path is red.
      pass "DSH profiel → cardine-bwrap" "andere geldige installatie: $BWRAP_IN_PROFILE"
    else
      fail "DSH profile → cardine-bwrap" "path does not exist: ${BWRAP_IN_PROFILE}"$'\n'"    expected: ${CARDINE_BWRAP_EXPECTED}"
      SANDBOX_OK=false
      if $FIX; then
        if $JSON; then
          echo "  {\"fix\":\"DSH profiel cardine-bwrap pad\"},"
        else
          echo "    ${BOLD}─── ${GREEN}FIXEN${NC} met sed ...${NC}"
        fi
        sed -i "s|${BWRAP_IN_PROFILE}|${CARDINE_BWRAP_EXPECTED}|g" "$DSH_PROFILE"
        echo "    ${GREEN}✓${NC} gepatched"
        SANDBOX_OK=true
      fi
    fi
  else
    warn "DSH profile → cardine-bwrap" "no cardine-bwrap path found in the profile"
  fi

  # 11d. Check the DSH profile: is the path to cardine-slice-check right?
  SLICE_IN_PROFILE=$(grep -o '/[^"]*cardine-slice-check/index\.js' "$DSH_PROFILE" 2>/dev/null || head -1)
  if [ -n "$SLICE_IN_PROFILE" ]; then
    if [ "$SLICE_IN_PROFILE" = "$SLICE_CHECK_EXPECTED" ]; then
      pass "DSH profiel → slice-check" "pad klopt: $SLICE_IN_PROFILE"
    elif [ -f "$SLICE_IN_PROFILE" ]; then
      pass "DSH profiel → slice-check" "andere geldige installatie: $SLICE_IN_PROFILE"
    else
      fail "DSH profile → slice-check" "path does not exist: ${SLICE_IN_PROFILE}"$'\n'"    expected: ${SLICE_CHECK_EXPECTED}"
      SANDBOX_OK=false
      if $FIX; then
        if ! $JSON; then
          echo "    ${BOLD}─── ${GREEN}FIXEN${NC} met sed ...${NC}"
        fi
        sed -i "s|${SLICE_IN_PROFILE}|${SLICE_CHECK_EXPECTED}|g" "$DSH_PROFILE"
        echo "    ${GREEN}✓${NC} gepatched"
        SANDBOX_OK=true
      fi
    fi
  else
    # slice-check can be optional — only warn in verbose mode
    $VERBOSE && warn "DSH profile → slice-check" "no slice-check path in the profile (optional)"
  fi
else
  fail "DSH profile" "not found — cannot verify the sandbox configuration"
  SANDBOX_OK=false
fi

# 11e. Check DSH_HOME environment variable
DSH_HOME_VAL="${DSH_HOME:-}"
if [ -n "$DSH_HOME_VAL" ]; then
  if [ "$DSH_HOME_VAL" = "${HOME}/.dsh" ]; then
    pass "DSH_HOME" "correct: $DSH_HOME_VAL"
  else
    warn "DSH_HOME" "afwijkend: $DSH_HOME_VAL (verwacht: ${HOME}/.dsh)"
  fi
else
  $VERBOSE && pass "DSH_HOME" "not set (the default ~/.dsh is used)"
fi

# 11f. Test of bwrap zelf werkt
if command -v bwrap &>/dev/null; then
  if bwrap --version &>/dev/null; then
    pass "bwrap" "geïnstalleerd ($(bwrap --version 2>&1))"
  else
    warn "bwrap" "binary found but not working (seccomp? user namespaces?)"
  fi
else
  fail "bwrap" "not installed — run: sudo pacman -S bubblewrap"
  SANDBOX_OK=false
fi

# 11g. Check whether old scripts/ paths still exist outside the DSH profile
OLD_PATTERN="${PROJECT_DIR}/scripts/"
if [ -d "$OLD_PATTERN" ] 2>/dev/null; then
  warn "old scripts/" "a folder ${OLD_PATTERN} still exists — it should be empty"
fi

# 11h. If SANDBOX_OK is false, show a summary fix command
if ! $SANDBOX_OK && ! $FIX && ! $JSON; then
  echo ""
  echo "  ${YELLOW}─── The sandbox configuration has problems.${NC}"
  echo "  Repair with: ${BOLD}cardine-lab status --fix${NC}${NC}"
fi

###############################################################################
# 11. `kit/` status
###############################################################################
###############################################################################
# Summary
###############################################################################
header ""
header "========================================"
if ! $JSON; then
  echo "${BOLD}Summary:${NC}"
  echo "  $((${#RESULTS[@]})) checks — ${GREEN}$(( ${#RESULTS[@]} - FAILED - WARNED )) OK${NC}, ${YELLOW}${WARNED} warnings${NC}, ${RED}${FAILED} failures${NC}"
  if [ "$FAILED" -gt 0 ]; then
    echo ""
    if ! $SANDBOX_OK; then
      echo "${RED}Recommended:${NC} run ${BOLD}cardine-lab status --fix${NC} to repair the sandbox paths"
      echo "           Or ${BOLD}cardine-lab install${NC} for a full reinstall"
    else
      echo "${RED}Recommended:${NC} run ${BOLD}bash packages/lab/install-lab.sh${NC} to repair"
    fi
  fi
  echo ""
  echo "${BOLD}Full version:${NC} run with ${BOLD}--verbose${NC} or ${BOLD}--json${NC}"
fi

# JSON output
if $JSON; then
  echo "["
  for i in "${!RESULTS[@]}"; do
    sep=","
    [ $i -eq $((${#RESULTS[@]} - 1)) ] && sep=""
    echo "  ${RESULTS[$i]}${sep}"
  done
  echo "]"
fi

exit $FAILED
