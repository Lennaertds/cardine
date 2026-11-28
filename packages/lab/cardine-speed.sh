#!/usr/bin/env bash
# cardine-speed.sh — why is every repo slow? Measure, don't guess.
#
# Five phases, in this order:
#   1. installed  — are the binaries the lab needs there, and the right version?
#   2. working    — do they actually work (index fresh, locks clear, cage, network, disk)?
#   3. models     — model API reachability and response time (the #1 session blocker)
#   4. timed      — time the real commands you run every session (git, make, jarvis, fs)
#   5. tests      — run the checks and record every failure and its time
#
# Everything goes to a log file. The log lives OUTSIDE the repo by default:
# `make links` walks the whole tree (including bron/pdfs/), and every extra file
# in the repo makes every later `make check` slower — the very thing we measure.
#
# Usage:
#   bash packages/lab/cardine-speed.sh                  full run, log in ~/.local/state/cardine/lab/
#   bash packages/lab/cardine-speed.sh --quick          skip the test suite (no `make check`)
#   bash packages/lab/cardine-speed.sh --log ./speed.log   explicit log path
#   cardine-lab doctor [--quick]                        installed entry point
#
# Exit: 0 = no failure, 1 = at least one FAIL, 2 = usage error.
# Read-only: this script never repairs anything. It prints the repair command.
set -euo pipefail

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
LAB_DIR="$(cd "$(dirname "${SELF}")" && pwd)"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
DSH_HOME_DIR="${DSH_HOME:-${HOME}/.dsh}"
JARVIS_BIN_DIR="${HOME}/.jarvis/bin"
DSH_BIN="${HOME}/.local/bin/dsh"
JARVIS_CLI="${HOME}/.local/bin/jarvis"

QUICK=false
LOG_FILE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --quick|-q) QUICK=true ;;
    --log)      LOG_FILE="${2:?--log needs a path}"; shift ;;
    -h|--help)
      sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "cardine-speed: unknown option '$1'" >&2; exit 2 ;;
  esac
  shift
done

if [[ -z "$LOG_FILE" ]]; then
  STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/cardine/lab"
  mkdir -p "$STATE_DIR"
  LOG_FILE="${STATE_DIR}/speed-$(date +%Y%m%dT%H%M%S).log"
fi
: >"$LOG_FILE"

# Everything below also goes to the log. tee keeps the terminal useful too.
exec > >(tee -a "$LOG_FILE") 2>&1

FAILS=0
WARNS=0
SECTION=""

say()  { printf '%s\n' "$*"; }
head_() { SECTION="$1"; say ""; say "=== $1 ==="; }
ok()   { printf '  ok         %s\n' "$*"; }
warn() { WARNS=$((WARNS + 1)); printf '  WARNING    %s\n' "$*"; }
bad()  { FAILS=$((FAILS + 1)); printf '  FAIL       %s\n' "$*"; }
info() { printf '  info       %s\n' "$*"; }

# time_cmd <label> <command...> — runs it, prints the wall time in ms, records failures.
time_cmd() {
  local label="$1"; shift
  local start end ms out rc=0
  start="$(date +%s%N)"
  out="$("$@" 2>&1)" || rc=$?
  end="$(date +%s%N)"
  ms=$(( (end - start) / 1000000 ))
  if [[ $rc -eq 0 ]]; then
    printf '  %8d ms  %s\n' "$ms" "$label"
  else
    printf '  %8d ms  %s  (exit %d)\n' "$ms" "$label" "$rc"
    printf '%s\n' "$out" | tail -n 5 | sed 's/^/            /'
  fi
  LAST_MS="$ms"
  return 0
}

# ---------------------------------------------------------------- header
say "cardine-speed  $(date '+%Y-%m-%d %H:%M:%S')"
say "repo           $PROJECT_DIR"
say "lab            $LAB_DIR"
say "log            $LOG_FILE"
say "mode           $($QUICK && echo quick || echo full)"
say "kernel         $(uname -sr)"
say "pid1           $(ps -p 1 -o comm= 2>/dev/null || echo '?')"
if [[ -n "${DSH_SESSION_ID:-}" && -n "${DSH_SHELL:-}" ]]; then
  say "in cage        yes (DSH_SESSION_ID=${DSH_SESSION_ID:0:8}…)"
else
  say "in cage        no"
fi

# ================================================================= 1. installed
head_ "1. installed"
have() { command -v "$1" >/dev/null 2>&1; }

for tool in git make node npm bwrap rg curl dig; do
  if have "$tool"; then
    ok "$tool  $(command -v "$tool")"
  else
    bad "$tool missing"
  fi
done

if have node; then
  node_v="$(node --version 2>/dev/null | sed 's/^v//')"
  node_major="${node_v%%.*}"
  if [[ "${node_major:-0}" -ge 24 ]]; then
    ok "node v$node_v (>= 24)"
  else
    warn "node v$node_v — lab minimum is v24.9"
  fi
fi

# dsh is essential, jarvis-server is essential (MCP), jarvis CLI is optional (indexing)
for bin in dsh jarvis-server; do
  if [[ -x "${HOME}/.local/bin/$bin" ]]; then
    ok "$bin  ${HOME}/.local/bin/$bin"
  elif have "$bin"; then
    warn "$bin found on PATH but not in ~/.local/bin ($(command -v "$bin"))"
  else
    bad "$bin missing — run cardine-lab install"
  fi
done

# jarvis CLI — needed for `make index`, not for the DSH agent (which uses MCP)
if [[ -x "$JARVIS_CLI" ]]; then
  ok "jarvis CLI  $JARVIS_CLI"
elif have jarvis; then
  warn "jarvis found on PATH but not in ~/.local/bin ($(command -v jarvis))"
else
  info "jarvis CLI not found — run 'cardine-lab install' for `make index`, or install via 'uv tool install jarvis-mcp'"
fi

for bin in zoekt-git-index zoekt-webserver scip scip-python; do
  if [[ -x "$JARVIS_BIN_DIR/$bin" ]]; then
    ok "$bin  $JARVIS_BIN_DIR/$bin"
  else
    warn "$bin missing in $JARVIS_BIN_DIR (SCIP/Zoekt features degrade to grep)"
  fi
done

if have bwrap; then ok "bwrap  $(bwrap --version 2>&1 | head -1)"; fi

# The profile is where the "spawn … ENOENT" comes from. Check the paths it names.
PROFILE=""
for p in "$DSH_HOME_DIR"/profiles/*/cordis.patch.yml; do
  [[ -f "$p" ]] || continue
  if [[ "$(awk '/^ *workspaceRoot:/{sub(/^ *workspaceRoot: */,""); print; exit}' "$p")" = "$PROJECT_DIR" ]]; then
    PROFILE="$p"; break
  fi
done
if [[ -n "$PROFILE" ]]; then
  ok "profile for this repo: $PROFILE"
  while IFS= read -r path; do
    if [[ -e "$path" ]]; then
      ok "profile path exists: $path"
    else
      bad "profile path MISSING: $path  (this is a 'spawn … ENOENT' — run: cardine-lab move --fix)"
    fi
  done < <(grep -oE '"?(/|~/)[^" ]+cardine-(bwrap|slice-check)[^" ]*' "$PROFILE" | tr -d '"' | sort -u)
else
  warn "no profile in $DSH_HOME_DIR owns $PROJECT_DIR (run: cardine-lab install)"
fi

# Check the MCP jarvis wrapper (the agent uses this, not the CLI)
if grep -q "jarvis-server-wrapper" "$PROFILE" 2>/dev/null; then
  wrapper_path="$(grep "jarvis-server-wrapper" "$PROFILE" | head -1 | sed 's/.*command: *//' | tr -d ' "')"
  if [[ -x "$wrapper_path" ]]; then
    ok "jarvis-server-wrapper: $wrapper_path"
  else
    warn "jarvis-server-wrapper MISSING: $wrapper_path — MCP will fail; run: cardine-lab move --fix"
  fi
fi

# ================================================================= 2. working
head_ "2. working"

# jarvis-server (MCP) — the one the agent actually uses. Check it responds.
if [[ -x "${HOME}/.local/bin/jarvis-server" ]]; then
  # jarvis-server is a Python entrypoint; check at least the wrapper exists
  wrapper="${HOME}/.local/bin/jarvis-server-wrapper.sh"
  if [[ -x "$wrapper" ]]; then
    ok "jarvis-server wrapper exists"
  else
    warn "no jarvis-server-wrapper.sh — MCP may fail; run: cardine-lab move --fix"
  fi
fi

# Check jarvis-server process (if running)
server_pid="$(pgrep -f "jarvis-server" 2>/dev/null | head -1 || true)"
if [[ -n "$server_pid" ]]; then
  ok "jarvis-server process running (PID $server_pid)"
else
  info "jarvis-server not running as a daemon (started on-demand by DSH)"
fi

# Stale locks block reindexing — the #1 known cause of a permanently stale index.
stale_locks=0
for lock in "${HOME}/.jarvis"/index-*.lock; do
  [[ -e "$lock" ]] || continue
  pid="$(cat "$lock" 2>/dev/null || true)"
  if [[ -n "$pid" ]] && ! kill -0 "$pid" 2>/dev/null; then
    bad "stale lock $lock (PID $pid gone) — rm -f '$lock'"
    stale_locks=$((stale_locks + 1))
  else
    info "lock active: $lock (PID ${pid:-?})"
  fi
done
(( stale_locks == 0 )) && ok "no stale jarvis locks"

# Index freshness — use `jarvis status <slug>` if the CLI exists
if [[ -x "$JARVIS_CLI" ]]; then
  slug="$(basename "$PROJECT_DIR" | tr '[:upper:]' '[:lower:]')"
  if status_out="$(timeout 15 "$JARVIS_CLI" status "$slug" 2>&1)"; then
    ok "jarvis index status for '$slug': indexed"
  else
    bad "jarvis index for '$slug' not found or stale — make index (outside the cage)"
    printf '%s\n' "$status_out" | head -n 5 | sed 's/^/            /'
  fi
else
  info "jarvis CLI absent — index status skipped (agent still works via MCP)"
fi

# Disk and memory: a full disk makes git and node pathologically slow.
if have df; then
  df -h "$PROJECT_DIR" | tail -1 | awk '{ printf "  info       disk on %s: %s used of %s (%s)\n", $6, $3, $2, $5 }'
fi
if [[ -r /proc/meminfo ]]; then
  awk '/MemAvailable|SwapFree/ { printf "  info       %s %d MB\n", $1, $2/1024 }' /proc/meminfo
fi

# .git health — a huge object store or a packless repo makes every git call slow.
if have git; then
  objects="$(git -C "$PROJECT_DIR" count-objects -v 2>/dev/null | awk '/size-pack/{print $2}')"
  loose="$(git -C "$PROJECT_DIR" count-objects -v 2>/dev/null | awk '/^count/{print $2}')"
  info ".git pack=${objects:-?}KB loose=${loose:-?}"
  if [[ "${loose:-0}" -gt 500 ]]; then
    warn "$loose loose objects — run: git gc"
  fi
fi

# Network: the index fetch and npm both need it; a slow DNS shows up everywhere.
if have curl; then
  dns="$(date +%s%N)"
  curl -sS -o /dev/null -m 10 -w '%{time_namelookup}' https://registry.npmjs.org/ 2>/dev/null \
    && ok "npm registry reachable ($(date +%s%N | awk -v s="$dns" '{printf "%d", ($1-s)/1000000}') ms)" \
    || bad "npm registry unreachable within 10s"
fi

# ================================================================= 3. models
head_ "3. models — API reachability and response time"

# Load the API key
DSH_ENV_FILE="${DSH_HOME_DIR}/.env"
API_KEY=""
if [[ -f "$DSH_ENV_FILE" ]]; then
  API_KEY="$(grep '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" | head -1 | cut -d= -f2- || true)"
fi

if [[ -z "$API_KEY" ]]; then
  bad "API key not found in $DSH_ENV_FILE (DEEPSEEK_API_KEY is empty) — fill it in (${HOME}/.dsh/.env, outside the workspace; an in-workspace .env is sandbox-masked and is never the fix)"
else
  key_preview="${API_KEY:0:8}...${API_KEY: -4}"
  ok "API key found ($key_preview)"

  # Test 1: DNS resolution for DeepInfra
  if have dig; then
    dns_start="$(date +%s%N)"
    if dig +short api.deepinfra.com A >/dev/null 2>&1; then
      dns_ms=$(( ($(date +%s%N) - dns_start) / 1000000 ))
      ok "deepinfra.com DNS resolution (${dns_ms}ms)"
    else
      bad "deepinfra.com DNS resolution failed — DNS is broken"
    fi
  elif have host; then
    dns_start="$(date +%s%N)"
    if host api.deepinfra.com >/dev/null 2>&1; then
      dns_ms=$(( ($(date +%s%N) - dns_start) / 1000000 ))
      ok "deepinfra.com host resolution (${dns_ms}ms)"
    else
      bad "deepinfra.com host resolution failed"
    fi
  else
    warn "no dig/host — DNS check skipped"
  fi

  # Test 2: TCP connectivity to api.deepinfra.com:443
  if have curl; then
    tcp_ms=$(curl -sS -o /dev/null -m 10 -w '%{time_connect}' https://api.deepinfra.com/v1/openai/models 2>/dev/null || true)
    if [[ -n "$tcp_ms" ]]; then
      tcp_int="${tcp_ms%.*}"; tcp_int="${tcp_int:-0}"
      ok "deepinfra.com TCP connect (${tcp_int}ms)"
    else
      bad "deepinfra.com unreachable (TCP timeout) — check proxy/firewall"
    fi
  fi

  # Test 3: Model list endpoint (authenticated) — proves the key works
  if have curl; then
    models_start="$(date +%s%N)"
    models_resp="$(curl -sS -m 15 \
      -H "Authorization: Bearer $API_KEY" \
      https://api.deepinfra.com/v1/openai/models 2>&1)" || true
    models_ms=$(( ($(date +%s%N) - models_start) / 1000000 ))

    if grep -q '"id"' <<<"$models_resp" 2>/dev/null; then
      ok "models API responds (${models_ms}ms) — key works"

      for model_id in "deepseek-ai/DeepSeek-V4.1-Flash-1017" "deepseek-ai/DeepSeek-V4-Flash" "deepseek-ai/DeepSeek-V4-Flash-0731" "deepseek-ai/DeepSeek-V3.2" "deepseek-ai/DeepSeek-V4-Pro" "deepseek-ai/DeepSeek-R1-0528"; do
        if grep -q "$model_id" <<<"$models_resp" 2>/dev/null; then
          ok "model available: $model_id"
        else
          info "model not in list (might still work): $model_id"
        fi
      done
    elif grep -q "401\|unauthorized\|invalid" <<<"$models_resp" 2>/dev/null; then
      bad "API key rejected — check DEEPSEEK_API_KEY in $DSH_ENV_FILE"
      printf '%s\n' "$models_resp" | head -n 3 | sed 's/^/            /'
    else
      warn "models API status unclear (${models_ms}ms)"
      printf '%s\n' "$models_resp" | head -n 5 | sed 's/^/            /'
    fi
  fi

  # Test 4: Chat completion — the real test (lightweight, 10s timeout)
  # This is the test that catches "model too busy" — the most common problem.
  if have curl; then
    chat_start="$(date +%s%N)"
    chat_resp="$(curl -sS -m 15 \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $API_KEY" \
      -d '{"model":"deepseek-ai/DeepSeek-V4.1-Flash-1017","messages":[{"role":"user","content":"say hi"}],"max_tokens":5,"stream":false}' \
      https://api.deepinfra.com/v1/openai/chat/completions 2>&1)" || true
    chat_ms=$(( ($(date +%s%N) - chat_start) / 1000000 ))

    if grep -q '"content"' <<<"$chat_resp" 2>/dev/null; then
      ttft=$(grep -o '"time_to_first_token":[0-9.]*' <<<"$chat_resp" | head -1 | cut -d: -f2 || true)
      if [[ -n "$ttft" ]]; then
        ok "chat completion — ${chat_ms}ms total, first token in ${ttft}ms"
      else
        ok "chat completion — ${chat_ms}ms total"
      fi
    elif grep -q "429\|rate_limit\|too many requests" <<<"$chat_resp" 2>/dev/null; then
      warn "DeepInfra rate limited (429) — model too busy, try later or switch models"
      printf '%s\n' "$chat_resp" | head -n 3 | sed 's/^/            /'
    elif grep -q "503\|overloaded\|temporarily\|overloaded_error" <<<"$chat_resp" 2>/dev/null; then
      warn "DeepInfra overloaded (503) — model too busy, try: switch model in profile"
      printf '%s\n' "$chat_resp" | head -n 3 | sed 's/^/            /'
    elif grep -q "401\|unauthorized\|invalid" <<<"$chat_resp" 2>/dev/null; then
      bad "API key unauthorized for chat completions"
    elif [[ "$chat_ms" -ge 14000 ]]; then
      # Timed out after 15s — model is too busy or connection dropped
      warn "chat completion timed out (${chat_ms}ms) — model too busy, try: switch to another model in the DSH profile"
    else
      warn "chat completion failed (${chat_ms}ms) — check API key and model name"
      printf '%s\n' "$chat_resp" | head -n 5 | sed 's/^/            /'
    fi
  fi
fi

# ================================================================= 4. timed
head_ "4. timed — the commands that make a session feel slow"

cd "$PROJECT_DIR"
time_cmd "git status --short"            git status --short
time_cmd "git log -1"                    git log -1 --format=%h
time_cmd "make --version"                make --version
time_cmd "make lang"                     make -s lang
time_cmd "make links"                    make -s links
time_cmd "make context"                  make -s context
time_cmd "node cold start"               node -e ''
time_cmd "fs: find all .md in repo"      bash -c 'find . -name "*.md" -not -path "./.git/*" | wc -l'
time_cmd "fs: size of bron/pdfs"         bash -c 'du -sh bron/pdfs 2>/dev/null || true'

if [[ -d "$PROJECT_DIR/.git" ]]; then
  nested="$(find "$PROJECT_DIR" -mindepth 2 -maxdepth 4 -name .git -type d -not -path "$PROJECT_DIR/.git" 2>/dev/null | head -5)"
  if [[ -n "$nested" ]]; then
    bad "nested git roots found (index targets the wrong tree):"
    printf '%s\n' "$nested" | sed 's/^/            /'
  else
    ok "no nested git roots"
  fi
fi

# ================================================================= 5. tests
head_ "5. tests"
if $QUICK; then
  info "--quick: skipping make check"
else
  time_cmd "make check (language, links, sandbox, secrets)" make -s check
fi

if [[ -x "$LAB_DIR/scripts/check-sandbox.sh" ]]; then
  time_cmd "check-sandbox.sh (cage proof matrix)" bash "$LAB_DIR/scripts/check-sandbox.sh"
fi

# ================================================================= summary
head_ "summary"
say "  failures  $FAILS"
say "  warnings  $WARNS"
say "  log       $LOG_FILE"
say ""
say "  Read the slowest lines under '4. timed' first; the usual suspects:"
say "    - chat completion timeout -> model is busy (V4.1 Flash overloaded on DeepInfra)"
say "                                  fix: switch to another model in the DSH profile"
say "    - index stale / locks      -> make index (outside the cage) after rm -f ~/.jarvis/index-*.lock"
say "    - profile path MISSING     -> cardine-lab move --fix, then restart DSH"
say "    - jarvis CLI missing       -> 'uv tool install jarvis-mcp' for make index"
say "    - make links slow          -> scope it in the Makefile (bron/ incl. PDFs)"

if (( FAILS > 0 )); then
  say ""
  say "  cardine-speed: NO-GO ($FAILS failure(s))"
  exit 1
fi
say ""
say "  cardine-speed: GO (no failures)"
