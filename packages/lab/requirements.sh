#!/usr/bin/env bash
# cardine-lab requirements — every known environment failure, in dependency order.
#
#   cardine-lab requirements        (and:  make requirements)
#
# Pre-flights a machine before install. For each thing that can go wrong it
# prints a clear error plus the EXACT command to fix it, and auto-runs
# package-manager fixes (with sudo) where possible. Checks are ordered so a
# missing foundation (npm, build toolchain) is fixed before the tools that
# depend on it.
#
#   --dry-run   print every error + fix, run NO fix (read-only audit)
#   --json      append a machine-readable summary:  name:pass|fail|fixed
#   --help      this help
set -uo pipefail

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
LAB_DIR="$(cd "$(dirname "$SELF")" && pwd)"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; BOLD='\033[1m'; NC='\033[0m'
ok()   { echo -e "${GREEN}  ok${NC}   $1"; }
err()  { echo -e "${RED}  ✗${NC}   $1"; }
warn() { echo -e "${YELLOW}  !${NC}   $1"; }
fix()  { echo -e "         run: $1"; }

ARCH=0; [ -f /etc/arch-release ] && ARCH=1; grep -qi '^ID=arch' /etc/os-release 2>/dev/null && ARCH=1
SUDO=""
if command -v sudo >/dev/null 2>&1; then
  if [ -t 0 ]; then SUDO="sudo"; elif sudo -n true 2>/dev/null; then SUDO="sudo"; fi
fi
PKG="pacman -S --needed --noconfirm"
CAN_AUTO=0; command -v pacman >/dev/null 2>&1 && [ -n "$SUDO" ] && CAN_AUTO=1

DRY=0; JSON=0
for a in "$@"; do
  case "$a" in --dry-run) DRY=1;; --json) JSON=1;; --help|-h) sed -n '2,16p' "$BASH_SOURCE"; exit 0;; esac
done

FAILS=0; WARNS=0
summary=()

# --- generic check for a simple binary -------------------------------------------------
check() { # name  probe  fix_cmd
  local name="$1" probe="$2" fixc="$3"
  if eval "$probe" >/dev/null 2>&1; then ok "$name"; summary+=("$name:pass"); return 0; fi
  err "$name"
  if [ "$DRY" -eq 0 ] && [ "$CAN_AUTO" -eq 1 ] && [ -n "$fixc" ]; then
    echo "         auto-fixing: $fixc"
    eval "$fixc" >/dev/null 2>&1 || true
    if eval "$probe" >/dev/null 2>&1; then ok "$name (fixed)"; summary+=("$name:fixed"); return 0; fi
    err "$name (still failing after auto-fix)"
  fi
  fix "${fixc:-see the note above}"
  FAILS=$((FAILS+1)); summary+=("$name:fail"); return 1
}

# --- composite helpers ------------------------------------------------------------------
node_req() {
  command -v node >/dev/null 2>&1 || return 1
  v="$(node --version 2>/dev/null | sed 's/^v//')"; [ -n "$v" ] || return 1
  maj="${v%%.*}"; rest="${v#*.}"; minor="${rest%%.*}"
  { [ "$maj" -gt 24 ] || { [ "$maj" -eq 24 ] && [ "$minor" -ge 9 ]; }; }
}
dsh_req()  { [ -x "$HOME/.local/bin/dsh" ] && "$HOME/.local/bin/dsh" --version 2>/dev/null | grep -q '0.2.2-rc.1'; }
wrapper_req() { [ -x "$HOME/.local/bin/jarvis-server-wrapper.sh" ]; }
profile_req() { find "$HOME/.dsh/profiles" -name cordis.patch.yml 2>/dev/null | grep -q .; }

dsh_install() {
  mkdir -p "$HOME/.local/bin"
  npm install -g --prefix "$HOME/.local" \
    --allow-scripts='@deepseek-ai/dsh-subprocess-local,koffi,node-pty,@google/genai,protobufjs' \
    '@deepseek-ai/dsh@0.2.2-rc.1' >/dev/null 2>&1
}
wrapper_install() {
  # find the real jarvis-server, then write a bwrap-safe wrapper
  local real
  real=$(command -v jarvis-server 2>/dev/null) || real=$(find "$HOME/.local/share/uv/tools" -name jarvis-server -type f 2>/dev/null | head -1)
  if [ -n "$real" ]; then
    printf '#!/usr/bin/env bash\nexec %s "$@"\n' "$real" > "$HOME/.local/bin/jarvis-server-wrapper.sh"
    chmod +x "$HOME/.local/bin/jarvis-server-wrapper.sh"
  fi
}

echo
echo "${BOLD}cardine-lab requirements${NC}  ordered pre-flight"
if [ "$ARCH" -eq 1 ]; then echo "(Arch Linux / derivative - pacman fixes are enabled when sudo works)"; else echo "(non-Arch - tool checks still run; use your own package manager)"; fi
echo

WARN_NODE=0
# 1 dependency layer: OS, sudo, foundation tools --------------------------------
check "git "            "command -v git"                      "$SUDO $PKG git"
check "curl "           "command -v curl"                     "$SUDO $PKG curl"

if node_req; then
  ok "node >= 24.9 ($(node --version 2>/dev/null))"; summary+=("node:pass")
else
  err "node (needs >= 24.9)"
  if [ "$DRY" -eq 0 ] && [ "$CAN_AUTO" -eq 1 ]; then
    echo "         auto-fixing: $SUDO $PKG nodejs npm"
    "$SUDO" $PKG nodejs npm >/dev/null 2>&1 || true
    if node_req; then ok "node >= 24.9 (fixed)"; summary+=("node:fixed"); else err "node still < 24.9"; fi
  fi
  fix "fnm: 'fnm install 24'   or   nvm: 'nvm install 24'   (or on Arch: $SUDO $PKG nodejs npm)"
  FAILS=$((FAILS+1)); summary+=("node:fail"); WARN_NODE=1
fi
[ "$WARN_NODE" -eq 0 ] && check "npm "             "command -v npm"                          "$SUDO $PKG npm"
check "python3 "        "command -v python3"                 "$SUDO $PKG python"
check "uv "             "command -v uv"                      "$SUDO $PKG uv"
check "jq "             "command -v jq"                      "$SUDO $PKG jq"
check "make "           "command -v make"                    "$SUDO $PKG base-devel"
check "bwrap "          "command -v bwrap"                   "$SUDO $PKG bubblewrap"
check "go + cargo "     "command -v go >/dev/null 2>&1 && command -v cargo >/dev/null 2>&1" "$SUDO $PKG go base-devel rust"
check "zed / zeditor "  "command -v zed >/dev/null 2>&1 || command -v zeditor >/dev/null 2>&1" "$SUDO $PKG zed"

# 2 toolchain layer -------------------------------------------------------------
if dsh_req; then ok "dsh pinned 0.2.2-rc.1"; summary+=("dsh:pass");
else
  err "dsh (pinned @deepseek-ai/dsh@0.2.2-rc.1)"
  if [ "$DRY" -eq 0 ]; then
    echo "         auto-fixing: npm install -g --prefix $HOME/.local @deepseek-ai/dsh@0.2.2-rc.1"
    dsh_install || true
    if dsh_req; then ok "dsh (fixed)"; summary+=("dsh:fixed"); else err "dsh install failed"; fi
  fi
  fix "npm install -g --prefix $HOME/.local --allow-scripts='@deepseek-ai/dsh-subprocess-local,koffi,node-pty,@google/genai,protobufjs' @deepseek-ai/dsh@0.2.2-rc.1"
  FAILS=$((FAILS+1)); summary+=("dsh:fail")
fi
check "jarvis CLI "     "command -v jarvis >/dev/null 2>&1 && command -v jarvis-server >/dev/null 2>&1" "uv tool install --python 3.13 jarvis-mcp"

if wrapper_req; then ok "jarvis-server-wrapper.sh"; summary+=("jarvis-wrapper:pass");
else
  err "jarvis-server-wrapper.sh (bwrap cannot follow symlinks)"
  if [ "$DRY" -eq 0 ]; then wrapper_install; if wrapper_req; then ok "(fixed)"; summary+=("jarvis-wrapper:fixed"); else err "wrapper: needs jarvis-server first"; fi; fi
  fix "wrapper is created by 'cardine-lab install' once jarvis-server exists"
  FAILS=$((FAILS+1)); summary+=("jarvis-wrapper:fail")
fi

# 3 config layer ----------------------------------------------------------------
mkdir -p "$HOME/.dsh"
if [ -f "$HOME/.dsh/.env" ]; then ok "dsh.env"; summary+=("dsh-env:pass")
else
  err "dsh.env (missing)"
  if [ "$DRY" -eq 0 ]; then : > "$HOME/.dsh/.env"; chmod 600 "$HOME/.dsh/.env"; ok "dsh.env (created, empty)"; summary+=("dsh-env:fixed"); else fix "echo 'DEEPSEEK_API_KEY=sk-...' > $HOME/.dsh/.env && chmod 600 $HOME/.dsh/.env"; fi
fi
if grep -q '^DEEPSEEK_API_KEY=.' "$HOME/.dsh/.env" 2>/dev/null; then ok "api-key set"; summary+=("api-key:pass")
else
  err "api-key (DEEPSEEK_API_KEY empty/missing in $HOME/.dsh/.env)"
  fix "echo 'DEEPSEEK_API_KEY=sk-...' >> $HOME/.dsh/.env   (get the key from DeepInfra/console)"
  FAILS=$((FAILS+1)); summary+=("api-key:fail")
fi
if profile_req; then ok "profile (some cordis.patch.yml)"; summary+=("profile:pass")
else
  err "profile (no ~/.dsh/profiles/*/cordis.patch.yml)"
  if [ "$DRY" -eq 0 ] && command -v cardine-lab >/dev/null 2>&1; then
    echo "         auto-fixing: cardine-lab install"
    cardine-lab install >/dev/null 2>&1 || true
    if profile_req; then ok "(fixed)"; summary+=("profile:fixed"); else err "profile still missing"; fi
  else
    fix "cardine-lab install   (creates the profile for this project)"
  fi
  FAILS=$((FAILS+1)); summary+=("profile:fail")
fi

# 4 summary ---------------------------------------------------------------------
echo
echo "${BOLD}requirements summary:${NC}  ${GREEN}pass${NC}=ok  $( [ "$FAILS" -eq 0 ] && echo OK || echo "$FAILS unresolved" )"
if [ "$JSON" -eq 1 ]; then for s in "${summary[@]:-}"; do echo "  $s"; done; fi
if [ "$FAILS" -gt 0 ]; then
  echo; err "unsatisfied requirements — run the 'run:' commands above (or 'cardine-lab requirements' after fixing the environment)."
  exit 1
fi
ok "all known requirements are met"
