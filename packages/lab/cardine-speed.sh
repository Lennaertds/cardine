#!/usr/bin/env bash
# cardine-speed.sh — why is every repo slow? Measure, don't guess.
#
# Four phases, in this order:
#   1. installed  — are the binaries the lab needs there, and the right version?
#   2. working    — do they actually work (index fresh, locks clear, cage, network, disk)?
#   3. timed      — time the real commands you run every session (git, make, jarvis, fs)
#   4. tests      — run the checks and record every failure and its time
#
# Everything goes to a log file. The log lives OUTSIDE the repo by default:
# `make links` walks the whole tree (including bron/pdfs/), and every extra file
# in the repo makes every later `make check` slower — the very thing we measure.
#
# Usage:
#   bash packages/lab/cardine-speed.sh                  full run, log in ~/.local/state/cardine/lab/
#   bash packages/lab/cardine-speed.sh --quick          skip the test suite (no `make check`)
#   bash packages/lab/cardine-speed.sh --log ./speed.log   explicit log path
#   cardine-lab speed [--quick]                         installed front door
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
    printf '%s\n' "$out" | tail -n 15 | sed 's/^/            /'
    FAILS=$((FAILS + 1))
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

for bin in dsh jarvis jarvis-server; do
  if [[ -x "${HOME}/.local/bin/$bin" ]]; then
    ok "$bin  ${HOME}/.local/bin/$bin"
  elif have "$bin"; then
    warn "$bin found on PATH but not in ~/.local/bin ($(command -v "$bin"))"
  else
    bad "$bin missing — run cardine-lab install"
  fi
done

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

# ================================================================= 2. working
head_ "2. working"

# jarvis CLI must be callable, not just present.
if [[ -x "$JARVIS_CLI" ]] && timeout 10 "$JARVIS_CLI" --version >/dev/null 2>&1; then
  ok "jarvis CLI responds ($("$JARVIS_CLI" --version 2>/dev/null | head -1))"
else
  bad "jarvis CLI not callable — make context/index fall back to grep; run: cardine-lab move --fix"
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

# Index freshness for THIS repo, via the MCP-free JSON path of the CLI.
if [[ -x "$JARVIS_CLI" ]]; then
  if status="$(timeout 30 "$JARVIS_CLI" get-index-status "$PROJECT_DIR" 2>&1)"; then
    if grep -qi '"freshness"[[:space:]]*:[[:space:]]*"fresh"' <<<"$status" || grep -qi 'fresh' <<<"$status"; then
      ok "index fresh"
    else
      bad "index stale or missing for this repo — run outside the cage: make index"
      printf '%s\n' "$status" | head -n 20 | sed 's/^/            /'
    fi
  else
    bad "jarvis get-index-status failed"
    printf '%s\n' "$status" | head -n 10 | sed 's/^/            /'
  fi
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

# ================================================================= 3. timed
head_ "3. timed — the commands that make a session feel slow"

cd "$PROJECT_DIR"
time_cmd "git status --short"            git status --short
time_cmd "git log -1"                    git log -1 --format=%h
time_cmd "make --version"                make --version
time_cmd "make lang"                     make -s lang
time_cmd "make links"                    make -s links
time_cmd "make context"                  make -s context
time_cmd "jarvis search (zoekt)"         "$JARVIS_CLI" search --help
time_cmd "node cold start"               node -e ''
time_cmd "fs: find all .md in repo"      bash -c 'find . -name "*.md" -not -path "./.git/*" | wc -l'
time_cmd "fs: size of bron/pdfs"         bash -c 'du -sh bron/pdfs 2>/dev/null || true'

if [[ -d "$PROJECT_DIR/.git" ]]; then
  # A nested .git makes jarvis index the wrong root — a known, logged failure mode.
  nested="$(find "$PROJECT_DIR" -mindepth 2 -maxdepth 4 -name .git -type d -not -path "$PROJECT_DIR/.git" 2>/dev/null | head -5)"
  if [[ -n "$nested" ]]; then
    bad "nested git roots found (index targets the wrong tree):"
    printf '%s\n' "$nested" | sed 's/^/            /'
  else
    ok "no nested git roots"
  fi
fi

# ================================================================= 4. tests
head_ "4. tests"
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
say "  Read the slowest lines under '3. timed' first; the usual suspects:"
say "    - index stale / locks      -> make index (outside the cage) after rm -f ~/.jarvis/index-*.lock"
say "    - profile path MISSING     -> cardine-lab move --fix, then restart DSH"
say "    - make links slow          -> scope it in the Makefile (bron/ incl. PDFs)"

if (( FAILS > 0 )); then
  say ""
  say "  cardine-speed: NO-GO ($FAILS failure(s))"
  exit 1
fi
say ""
say "  cardine-speed: GO (no failures)"
