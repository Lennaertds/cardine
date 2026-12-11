#!/usr/bin/env bash
# install-lab: reproducible lab environment on a fresh Arch Linux / Hyprland machine.
# Idempotent: a second run only changes what is not right yet.
#
# Automatic installation of dependencies via sudo pacman (if available).
# In a container/sandbox without sudo, only checks run + instructions are printed.
set -euo pipefail

###############################################################################
# Configuration
###############################################################################
DSH_VERSION="@deepseek-ai/dsh@0.2.2-rc.1"
DSH_PREFIX="${HOME}/.local"
DSH_BIN="${DSH_PREFIX}/bin/dsh"
JARVIS_BIN="${HOME}/.local/bin/jarvis-server"
DSH_ENV_FILE="${HOME}/.dsh/.env"
ZED_SETTINGS="${HOME}/.config/zed/settings.json"
JARVIS_PYTHON="3.13"
NODE_MIN_MAJOR=24
NODE_MIN_MINOR=9

# Determine REPO_ROOT = the project you install the lab for.
# That is the git root of the cwd (the project that is open), not this script's
# folder: after `npm i -g` the script sits in the npm prefix, and ../.. would
# point at the prefix — then workspaceRoot, cwd and the plugins would land there.
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

# The cardine profile is the one and only default (2026-11-30). A project next
# to this repo still gets its own: install-lab.sh --profile bp --name "bp". The
# profile name is also the file name, so `dsh --profile <name>` finds it.
PROFILE_NAME="cardine"
DISPLAY_NAME=""
PROFILE_ROOT=""          # cardine only: workspaceRoot + PATH base
# --wide: the "full" setup (ADR 0020). The profile asks (approval ask, tools on)
# and the cage does the widening (CARDINE_BWRAP_WIDE=1: $HOME rw, secrets
# read-only). The sandbox mode stays workspace-write on purpose: the upstream
# mode that skips the runner is banned here, and check-sandbox.sh fails if it
# comes back.
WIDE_PROFILE=0
while [ $# -gt 0 ]; do
    case "$1" in
        --profile) PROFILE_NAME="${2:?--profile needs a name}"; shift 2 ;;
        --name) DISPLAY_NAME="${2:?--name needs a value}"; shift 2 ;;
        --wide) WIDE_PROFILE=1; shift ;;
        --root) PROFILE_ROOT="${2:?--root needs a path}"; shift 2 ;;
        *) echo "install-lab: unknown option '$1' (--profile NAME, --name LABEL, --wide, --root PATH)" >&2; exit 1 ;;
    esac
done
case "$PROFILE_NAME" in
    *[!a-z0-9-]* | "") echo "install-lab: profile name must be [a-z0-9-]: '$PROFILE_NAME'" >&2; exit 1 ;;
esac
CARDINE_PROFILE=0
if [ "$PROFILE_NAME" = "cardine" ]; then
    CARDINE_PROFILE=1
    [ -z "$PROFILE_ROOT" ] && PROFILE_ROOT="${HOME}/Documents"
else
    PROFILE_ROOT="$REPO_ROOT"
fi

[ -n "$DISPLAY_NAME" ] || DISPLAY_NAME="$PROFILE_NAME"
DSH_PROFILE_DIR="${HOME}/.dsh/profiles/${PROFILE_NAME}"
# The lab package itself (this script's folder). The profile's plugin paths use
# it, so a profile of another repo still loads THIS lab.
LAB_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"

green()  { tput setaf 2 2>/dev/null || true; echo "$*"; tput sgr0 2>/dev/null || true; }
red()    { tput setaf 1 2>/dev/null || true; echo "$*" >&2; tput sgr0 2>/dev/null || true; }
yellow() { tput setaf 3 2>/dev/null || true; echo "$*"; tput sgr0 2>/dev/null || true; }

# Pre-flight: ordered environment requirements with a clear fix per failure.
# Runs first so a missing foundation (npm, build toolchain) is fixed before the
# steps that depend on it. Non-zero here stops the install with recommendations.
echo ""
echo "=== Pre-flight: requirements ==="
if ! bash "${LAB_DIR}/requirements.sh" "${@:-}"; then
    red "  ✗ some requirements could not be fixed — see the 'run:' commands above, fix, then re-run."
    exit 1
fi

# Detect whether we can use sudo (on a real Arch machine).
SUDO=""
if command -v sudo &>/dev/null; then
    if [ -t 0 ]; then
        # Interactive TTY: we can use sudo — pacman_install will ask for a
        # password if needed (--noconfirm is set).
        SUDO="sudo"
    else
        # No TTY (CI/CD, pipe, etc.) — only a NOPASSWD rule works.
        if sudo -n true 2>/dev/null; then
            SUDO="sudo"
        else
            yellow "  ~ sudo is not available without a password — manual install needed"
        fi
    fi
fi

PACMAN_FAILED=0

pacman_install() {
    # Install a list of packages if sudo+pacman is available.
    # Otherwise just a message; PACMAN_FAILED=1 — the rest of the script continues.
    local pkgs=("$@")
    local missing=()
    local pkg
    for pkg in "${pkgs[@]}"; do
        if ! pacman -Qi "$pkg" &>/dev/null; then
            missing+=("$pkg")
        fi
    done
    if [ ${#missing[@]} -eq 0 ]; then
        return 0
    fi
    if [ -n "$SUDO" ]; then
        echo "  → pacman -S --needed --noconfirm ${missing[*]}"
        # A failed pacman run must not let the script through silently.
        if ! $SUDO pacman -S --needed --noconfirm "${missing[@]}"; then
            red "  ✗ pacman -S failed for: ${missing[*]}"
            PACMAN_FAILED=1
        fi
    else
        red "  ✗ missing packages: ${missing[*]}"
        red "    Install them by hand: sudo pacman -S --needed ${missing[*]}"
        PACMAN_FAILED=1
    fi
    return 0
}

is_arch() {
    # Check whether this is an Arch Linux machine (or a derivative).
    [ -f /etc/arch-release ] || grep -qi '^ID=arch' /etc/os-release 2>/dev/null
    return $?
}

###############################################################################
# 1. Pacman dependencies — everything in one sudo call
###############################################################################
echo "=== Arch Linux system packages ==="

if is_arch; then
    # List of candidate packages; pacman ignores what is already installed.
    ARCH_PKGS=()
    # zeditor is usually called 'zed' or 'zeditor' in pacman
    if ! command -v zeditor &>/dev/null && ! command -v zed &>/dev/null; then
        for p in zed zeditor; do
            if pacman -Si "$p" &>/dev/null 2>&1; then
                ARCH_PKGS+=("$p")
                break
            fi
        done
        if [ ${#ARCH_PKGS[@]} -eq 0 ]; then
            # We are not sure of the name, try 'zed' as the default
            ARCH_PKGS+=("zed")
        fi
    else
        green "  ✓ zeditor/zed already present"
    fi
    if ! command -v bwrap &>/dev/null; then
        ARCH_PKGS+=("bubblewrap")
    else
        green "  ✓ bwrap already present"
    fi
    # node — check whether pacman has >= 24.9
    NEED_NODE=0
    if command -v node &>/dev/null; then
        NODE_VER="$(node --version | sed 's/^v//')"
        NODE_MAJOR="${NODE_VER%%.*}"
        NODE_MINOR="${NODE_VER#*.}"
        NODE_MINOR="${NODE_MINOR%%.*}"
        if [ "$NODE_MAJOR" -lt "$NODE_MIN_MAJOR" ] || \
           { [ "$NODE_MAJOR" -eq "$NODE_MIN_MAJOR" ] && [ "$NODE_MINOR" -lt "$NODE_MIN_MINOR" ]; }; then
            red "  ✗ node v$NODE_VER — ≥ $NODE_MIN_MAJOR.$NODE_MIN_MINOR required"
            NEED_NODE=1
        else
            green "  ✓ node v$NODE_VER (≥ $NODE_MIN_MAJOR.$NODE_MIN_MINOR)"
        fi
    else
        NEED_NODE=1
    fi
    if [ "$NEED_NODE" -eq 1 ]; then
        ARCH_PKGS+=("nodejs" "npm")
    fi
    # uv (Python package manager, needed for jarvis-mcp)
    if ! command -v uv &>/dev/null; then
        ARCH_PKGS+=("uv")
    else
        green "  ✓ uv already present"
    fi
    # jq (helper for setup.sh)
    if ! command -v jq &>/dev/null; then
        ARCH_PKGS+=("jq")
    else
        green "  ✓ jq already present"
    fi
    # base-devel (cargo/rustc/make/gcc — needed for the Zoekt/scip build)
    if ! command -v cargo &>/dev/null || ! command -v go &>/dev/null; then
        ARCH_PKGS+=("base-devel" "go")
    else
        green "  ✓ build tools (cargo, go) already present"
    fi

    if [ ${#ARCH_PKGS[@]} -gt 0 ]; then
        pacman_install "${ARCH_PKGS[@]}"
    fi
    if [ "$PACMAN_FAILED" -eq 1 ]; then
        yellow "  ~ Some packages could not be installed (no sudo)."
        yellow "    The rest of the setup continues — install the missing packages later."
    fi
else
    yellow "  ~ not Arch Linux — skipping the pacman step, checking binaries only"
fi

###############################################################################
# 2. Node version check (again after a possible install)
###############################################################################
echo ""
echo "=== Node.js ≥ $NODE_MIN_MAJOR.$NODE_MIN_MINOR ==="

NODE_OK=0
NODE_INSTALLED=""
if command -v node &>/dev/null; then
    NODE_VER="$(node --version | sed 's/^v//')"
    NODE_MAJOR="${NODE_VER%%.*}"
    NODE_MINOR="${NODE_VER#*.}"
    NODE_MINOR="${NODE_MINOR%%.*}"
    if [ "$NODE_MAJOR" -lt "$NODE_MIN_MAJOR" ] || \
       { [ "$NODE_MAJOR" -eq "$NODE_MIN_MAJOR" ] && [ "$NODE_MINOR" -lt "$NODE_MIN_MINOR" ]; }; then
        red "  ✗ node v$NODE_VER — too old"
    else
        green "  ✓ node v$NODE_VER (≥ $NODE_MIN_MAJOR.$NODE_MIN_MINOR)"
        NODE_OK=1
        NODE_INSTALLED="$NODE_VER"
    fi
else
    red "  ✗ node not on PATH"
fi

# Fallback: if pacman had too old a version, try fnm
if [ "$NODE_OK" -eq 0 ]; then
    INSTALLED_FALLBACK=0
    # Try fnm
    if command -v fnm &>/dev/null; then
        echo "  → fnm install $NODE_MIN_MAJOR"
        fnm install "$NODE_MIN_MAJOR" 2>/dev/null || true
        if command -v node &>/dev/null; then
            green "  ✓ node via fnm"
            NODE_OK=1
            INSTALLED_FALLBACK=1
        fi
    fi
    # Try nvm (slower, but often present)
    if [ "$NODE_OK" -eq 0 ] && [ -d "${HOME}/.nvm" ]; then
        echo "  → using nvm for node $NODE_MIN_MAJOR"
        export NVM_DIR="${HOME}/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
        nvm install "$NODE_MIN_MAJOR" 2>/dev/null || true
        nvm use "$NODE_MIN_MAJOR" 2>/dev/null || true
        if command -v node &>/dev/null; then
            green "  ✓ node via nvm"
            NODE_OK=1
            INSTALLED_FALLBACK=1
        fi
    fi
    # Last resort: n (a simple Node version manager)
    if [ "$NODE_OK" -eq 0 ] && command -v n &>/dev/null; then
        echo "  → n $NODE_MIN_MAJOR"
        n "$NODE_MIN_MAJOR" 2>/dev/null || true
        if command -v node &>/dev/null; then
            green "  ✓ node via n"
            NODE_OK=1
            INSTALLED_FALLBACK=1
        fi
    fi
    if [ "$NODE_OK" -eq 0 ]; then
        red "  ✗ No way found to install Node ≥ $NODE_MIN_MAJOR.$NODE_MIN_MINOR."
        red "    Install by hand: https://nodejs.org or via fnm/nvm/n"
    fi
fi

###############################################################################
# 3. Install jarvis-server (if it is not on PATH yet)
###############################################################################
echo ""
echo "=== jarvis-server ==="

# `jarvis-server` is on PATH, but the `jarvis` CLI and the uv tool itself can be
# missing. A wiped ~/.local/bin after a crash made the old block print
# "wrapper already exists" for a file that did not exist (2026-11-25).
JARVIS_TOOL_INSTALLED=false
if command -v uv &>/dev/null && uv tool list 2>/dev/null | grep -q jarvis-mcp; then
    JARVIS_TOOL_INSTALLED=true
fi
if [ -x "$JARVIS_BIN" ] && [ -x "${HOME}/.local/bin/jarvis" ] && $JARVIS_TOOL_INSTALLED; then
    green "  ✓ jarvis-server ($JARVIS_BIN)"
else
    echo "  → installing jarvis-server via uv tool install --python $JARVIS_PYTHON jarvis-mcp"

    # First check that uv is available
    if ! command -v uv &>/dev/null; then
        red "  ✗ uv not found. Install uv: curl -LsSf https://astral.sh/uv/install.sh | sh"
        red "    or via: sudo pacman -S uv"
        exit 1
    fi

    # Python 3.13 needed — check that uv can find it
    if ! uv python find "$JARVIS_PYTHON" &>/dev/null; then
        echo "  → Python $JARVIS_PYTHON not found, installing via uv python install"
        uv python install "$JARVIS_PYTHON" 2>&1 || {
            red "  ✗ could not install Python $JARVIS_PYTHON via uv"
            red "    Install python3.13 by hand"
            exit 1
        }
    fi

    # Install jarvis-mcp
    uv tool install --python "$JARVIS_PYTHON" jarvis-mcp 2>&1 || {
        red "  ✗ uv tool install jarvis-mcp failed"
        exit 1
    }

    # Check that jarvis is on PATH now (uv tool install writes to ~/.local/bin)
    if ! command -v jarvis &>/dev/null || ! [ -x "$JARVIS_BIN" ]; then
        # uv tools live in ~/.local/bin, add it to PATH for the rest of this script
        export PATH="${HOME}/.local/bin:${PATH}"
    fi
    if [ -x "$JARVIS_BIN" ]; then
        green "  ✓ jarvis-server installed ($JARVIS_BIN)"
    else
        red "  ✗ jarvis-server still not found at $JARVIS_BIN after install"
        exit 1
    fi
fi

# Create a wrapper for jarvis-server (bwrap cannot follow symlinks)
# Find the real jarvis-server binary via uv tool list
JARVIS_REAL_PATH=""
if command -v uv &>/dev/null; then
    JARVIS_REAL_PATH="$(uv tool list 2>/dev/null | grep jarvis-mcp | head -1 | awk '{print $NF}' || true)"
fi
if [ -z "$JARVIS_REAL_PATH" ] || [ ! -f "$JARVIS_REAL_PATH" ]; then
    # Fallback: search with find
    JARVIS_REAL_PATH="$(find "${HOME}/.local/share/uv/tools" -name 'jarvis-server' -type f 2>/dev/null | head -1 || true)"
fi
if [ -z "$JARVIS_REAL_PATH" ]; then
    # Last attempt: use realpath on the symlink
    JARVIS_REAL_PATH="$(readlink -f "${HOME}/.local/bin/jarvis-server" 2>/dev/null || echo "")"
fi
if [ -z "$JARVIS_REAL_PATH" ]; then
    red "  ✗ could not find the real jarvis-server binary — the DSH profile needs the wrapper"
    exit 1
fi
if [ ! -f "${HOME}/.local/bin/jarvis-server-wrapper.sh" ]; then
    echo "  → creating the jarvis-server wrapper for ${JARVIS_REAL_PATH}"
    cat > "${HOME}/.local/bin/jarvis-server-wrapper.sh" << WRAPPEREOF
#!/usr/bin/env bash
# Wrapper for jarvis-server — resolves symlinks for bwrap.
exec ${JARVIS_REAL_PATH} "\$@"
WRAPPEREOF
    chmod +x "${HOME}/.local/bin/jarvis-server-wrapper.sh"
    green "  ✓ jarvis-server-wrapper.sh created (→ ${JARVIS_REAL_PATH})"
else
    green "  ✓ jarvis-server-wrapper.sh already exists"
fi

    # Now run the Zoekt/SCIP setup (builds the Zoekt and scip binaries)
    JARVIS_BIN_DIR="${HOME}/.jarvis/bin"
    mkdir -p "$JARVIS_BIN_DIR"

    # setup.sh ships inside the jarvis-mcp package — unfortunately uv tool install
    # does not always include it. Try to find it; if that fails, build Zoekt
    # and SCIP by hand.
    JARVIS_SETUP=""
    for candidate in \
        "$(uv tool list 2>/dev/null | grep jarvis-mcp | head -1 | awk '{print $NF}')/setup.sh" \
        "$(python3 -m jarvis_mcp.setup 2>/dev/null || true)" \
        "$(find "${HOME}/.local/share/uv" -name setup.sh -path '*/jarvis*' 2>/dev/null | head -1)"; do
        if [ -n "$candidate" ] && [ -f "$candidate" ]; then
            JARVIS_SETUP="$candidate"
            break
        fi
    done

    if [ -n "$JARVIS_SETUP" ]; then
        echo "  → setup.sh --only zoekt --only scip (builds Zoekt + SCIP, takes a while)"
        echo "    - setup.sh found: $JARVIS_SETUP"
        bash "$JARVIS_SETUP" --only zoekt --only scip 2>&1 || {
            red "  ✗ setup.sh --only zoekt --only scip failed"
            red "    (Check that the build dependencies (base-devel, go) are installed correctly)"
            exit 1
        }
        green "  ✓ Zoekt + SCIP build finished"
    else
        yellow "  ~ setup.sh not found — building Zoekt/SCIP by hand"
        # ---------- Zoekt (git-index + webserver) ----------
        if [ ! -x "${JARVIS_BIN_DIR}/zoekt-git-index" ] || [ ! -x "${JARVIS_BIN_DIR}/zoekt-webserver" ]; then
            echo "    → building Zoekt (go install github.com/zoekt/zoekt/...@33f1f18af292)"
            GOBIN="$JARVIS_BIN_DIR" go install \
              github.com/zoekt/zoekt/cmd/zoekt-git-index@33f1f18af292 \
              github.com/zoekt/zoekt/cmd/zoekt-webserver@33f1f18af292 2>&1 || {
                red "  ✗ Zoekt build failed"
                exit 1
            }
            green "  ✓ zoekt-git-index, zoekt-webserver built"
        else
            green "  ✓ zoekt binaries already present"
        fi
        # ---------- SCIP (Go) ----------
        if [ ! -x "${JARVIS_BIN_DIR}/scip" ]; then
            echo "    → building SCIP (git clone sourcegraph/scip)"
            SCIP_TMP="$(mktemp -d)"
            git clone --depth 1 https://github.com/sourcegraph/scip.git "$SCIP_TMP" 2>&1 || {
                red "  ✗ scip git clone failed"
                rm -rf "$SCIP_TMP"
                exit 1
            }
            GOWORK=off GOBIN="$JARVIS_BIN_DIR" go build -o "$JARVIS_BIN_DIR/scip" ./cmd/scip 2>&1 || {
                red "  ✗ scip build failed"
                rm -rf "$SCIP_TMP"
                exit 1
            }
            rm -rf "$SCIP_TMP"
            green "  ✓ scip built"
        else
            green "  ✓ scip binary already present"
        fi
        # ---------- scip-python (npm) ----------
        if [ ! -x "${JARVIS_BIN_DIR}/scip-python" ]; then
            echo "    → installing scip-python (npm)"
            npm install -g --prefix "$JARVIS_BIN_DIR" @sourcegraph/scip-python 2>&1 || {
                yellow "  ~ scip-python npm install failed (can be done by hand later)"
            }
            # npm --prefix writes to bin/node_modules/.bin, symlink it into bin/
            if [ -f "${JARVIS_BIN_DIR}/bin/scip-python" ] && [ ! -e "${JARVIS_BIN_DIR}/scip-python" ]; then
                ln -sf "${JARVIS_BIN_DIR}/bin/scip-python" "${JARVIS_BIN_DIR}/scip-python"
            fi
            if [ -x "${JARVIS_BIN_DIR}/scip-python" ]; then
                green "  ✓ scip-python installed"
            else
                yellow "  ~ scip-python not available"
            fi
        else
            green "  ✓ scip-python already present"
        fi
    fi

###############################################################################
# 4. DeepSeek Harness (only if the pinned version is not there yet)
###############################################################################
echo ""
echo "=== DeepSeek Harness ==="

if [ -x "$DSH_BIN" ] && "$DSH_BIN" --version 2>/dev/null | grep -q "0.2.2-rc.1"; then
    green "  ✓ dsh already installed at $DSH_BIN"
else
    echo "  → installing dsh: npm install -g --prefix \"$DSH_PREFIX\" $DSH_VERSION"
    mkdir -p "$DSH_PREFIX/bin"
    # In npm v11+ (Node 26) postinstall scripts are blocked by default.
    # Give explicit permission for the five packages that need postinstall.
    npm install -g --prefix "$DSH_PREFIX" \
      --allow-scripts='@deepseek-ai/dsh-subprocess-local,koffi,node-pty,@google/genai,protobufjs' \
      "$DSH_VERSION"
    if [ -x "$DSH_BIN" ]; then
        green "  ✓ dsh installed at $DSH_BIN"
    else
        # Try npm link if the binary is not in bin/
        DSH_ALT="$(find "$DSH_PREFIX/lib/node_modules/@deepseek-ai/dsh" -name 'dsh' -type f 2>/dev/null | head -1)"
        if [ -n "$DSH_ALT" ] && [ ! -x "$DSH_BIN" ]; then
            ln -sf "$DSH_ALT" "$DSH_BIN"
            green "  ✓ dsh linked to $DSH_BIN"
        else
            red "  ✗ dsh binary not found after install"
        fi
    fi
fi

###############################################################################
# 5. Create ~/.dsh/.env (never overwrite)
###############################################################################
echo ""
echo "=== Credentials placeholder ==="

mkdir -p "${HOME}/.dsh"

if [ -f "$DSH_ENV_FILE" ]; then
    yellow "  ~ already exists: $DSH_ENV_FILE (not overwritten)"
    if grep -q '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" 2>/dev/null; then
        EXISTING_KEY="$(grep '^DEEPSEEK_API_KEY=' "$DSH_ENV_FILE" | head -1 | cut -d= -f2)"
        if [ -n "$EXISTING_KEY" ]; then
            green "  ✓ DEEPSEEK_API_KEY is already filled in"
        else
            yellow "  ! DEEPSEEK_API_KEY= is empty — fill in the key"
        fi
    fi
else
    echo "DEEPSEEK_API_KEY=" > "$DSH_ENV_FILE"
    chmod 600 "$DSH_ENV_FILE"
    green "  ✓ $DSH_ENV_FILE created (chmod 600)"
fi

###############################################################################
# 6. DSH profile ~/.dsh/profiles/<name>/cordis.patch.yml
###############################################################################
echo ""
echo "=== DSH profile ==="

mkdir -p "$DSH_PROFILE_DIR"

# --profile cardine: one cage root at ~/Documents, workspace-write + never +
# tools on. Never danger-full-access: the cage stays the runner, and the profile
# mode adds the ro/rw mounts via CARDINE_BWRAP_PROFILE=cardine.
# --wide (ADR 0020): workspace-write + ask + file tools on, and the cage is
# opened by CARDINE_BWRAP_WIDE=1 in the DSH server env (the Zed entry below
# sets it). NOT `danger-full-access`: that mode bypasses the runner entirely,
# so the cage stops being a boundary. `workspace-write` keeps cardine-bwrap as
# the runner and the wide cage defines the surface — one cage, one switch.
if [ "$CARDINE_PROFILE" = 1 ]; then
    SANDBOX_MODE="workspace-write"
    APPROVAL_POLICY="never"
    TOOL_WRITE="true"
elif [ "$WIDE_PROFILE" = 1 ]; then
    SANDBOX_MODE="workspace-write"
    APPROVAL_POLICY="ask"
    TOOL_WRITE="true"
else
    SANDBOX_MODE="workspace-write"
    APPROVAL_POLICY="never"
    TOOL_WRITE="false"
fi


cat > "${DSH_PROFILE_DIR}/cordis.patch.yml" <<PATCHEOF
# Generated by install-lab.sh — profile ${PROFILE_NAME} for ${DISPLAY_NAME} — DeepSeek via DeepInfra (ADR 0008).
# Models/providers are NOT inlined; they come from the shared patch
# $HOME/.dsh/shared/models.patch.yml (applied via --patch on the server/CLI),
# so adding a model edits one file for every profile.
- id: tool-web
  disabled: true

- id: tool-todo
  disabled: true

- id: tool-goal
  disabled: true

# jarvis on the agent path (ADR 0006). Tools are named mcp__jarvis__<name>.
- insert:
    - id: mcp-jarvis
      name: '@deepseek-ai/dsh-mcp-client'
      config:
        serverName: jarvis
        transport: stdio
        # Wrapper instead of a symlink — bwrap cannot follow symlinks.
        command: ${HOME}/.local/bin/jarvis-server-wrapper.sh
        cwd: ${REPO_ROOT}
        env:
          PATH: ${HOME}/.jarvis/bin:${HOME}/.local/bin:/usr/bin:/bin
        failOnStartupError: true

# Workspace-allowlist (ADR 0007 + ADR 0017).
# The cage is the only write right. workspaceRoot is the fallback for a
# session without a cwd. The guard follows the cwd of the open session.
- id: sandbox-policy
  config:
    mode: ${SANDBOX_MODE}
    workspaceRoot: ${PROFILE_ROOT}

# Approval. In the default profile: never, the lab choice (ADR 0017), because
# no answerer exists there. In --wide it is ask: the cage holds the boundary, so
# a prompt is a signal, and never would make every denial final.
# (ApprovalPolicy is exactly ask|never — dsh-user-approval; there is no "auto".)
- id: approval
  config:
    policy: ${APPROVAL_POLICY}

# The file tools. dsh-tool-fs leaves write and edit out when false. In --wide
# the kernel (cardine-bwrap wide mode) is the write boundary, so the upstream
# tool stops narrowing: write/edit/applyPatch on.
- id: tool-fs
  config:
    read: true
    readImage: true
    write: ${TOOL_WRITE}
    edit: ${TOOL_WRITE}
    applyPatch: ${TOOL_WRITE}

# glob/grep stay on and go through the workspace guard.
- id: tool-fs-search
  disabled: false

# Shell under our bwrap. The network stays open (ADR 0017).
- id: sandbox
  config:
    runnerCommand:
      - ${REPO_ROOT}/packages/lab/cardine-bwrap
    runnerFailureSignatures:
      - 'bwrap: '

# make check at the end of a turn. The profile may belong to another repo (the
# bachelorproef); the gate always runs THIS lab, else it would run the other
# repo's make check on this repo.
- insert:
    - id: slice-check
      name: ${LAB_DIR}/cardine-slice-check/index.js
    # Read boundary for read/read_image/glob/grep (ADR 0016 + 0017).
    # The guard takes the session's cwd. The Zed server sets no workspace pin.
    - id: secrets-guard
      name: ${LAB_DIR}/cardine-secrets-guard/index.js
PATCHEOF

# secrets-guard's allowlist refuses everything outside the session cwd, which
# contradicts a ~/Documents root. The cardine profile drops it; the read
# boundary is the cage's masks instead. PATCHEOF is unquoted so ${LAB_DIR}
# already expanded — filtering on the generated file keeps the real path.
if [ "$PROFILE_NAME" = "cardine" ]; then
    sed -i '/cardine-secrets-guard/d' "${DSH_PROFILE_DIR}/cordis.patch.yml"
fi

green "  ✓ ${DSH_PROFILE_DIR}/cordis.patch.yml generated"


# A profile is one project: DSH resolves ${workspaceRoot} from this file, so each
# project needs its own. The display name is recorded so the next step can
# name the profile to restart.
printf '%s\n' "${DISPLAY_NAME}" >"${DSH_PROFILE_DIR}/.display-name"

###############################################################################
# 6b. Shared model/provider patch ~/.dsh/shared/models.patch.yml
###############################################################################
echo ""
echo "=== Shared DeepInfra model/provider patch ==="

# One source of truth for models across every profile. A profile no longer
# inlines llm-pi-ai; the agent applies this patch --patch on launch, so adding
# a model here updates every project at once. Idempotent: regenerated only when
# it does not match what we generate, so manual edits (new models) survive.
SHARED_DIR="${HOME}/.dsh/shared"
SHARED_MODELS="${SHARED_DIR}/models.patch.yml"
mkdir -p "$SHARED_DIR"

SHARED_MODELS_TMP="$(mktemp)"
cat > "$SHARED_MODELS_TMP" <<SHAREDEOF
# Generated by install-lab.sh — shared DeepInfra provider + models (ADR 0008).
# Edit the models list here: it applies to EVERY profile via --patch on the server.
- id: llm-pi-ai
  config:
    providers:
      deepinfra:
        baseURL: https://api.deepinfra.com/v1/openai
        api: openai-completions
        apiKeyEnv: DEEPSEEK_API_KEY
        models:
          - id: deepseek-ai/DeepSeek-V4.1-Flash-1017
            name: DeepSeek V4.1 Flash 1017 (DeepInfra)
          # Existing threads keep this id in modelSelection. Without this
          # row pi-ai refuses with UNKNOWN_MODEL as soon as such a thread resumes.
          - id: deepseek-ai/DeepSeek-V4-Flash
            name: DeepSeek V4 Flash (DeepInfra)
          - id: deepseek-ai/DeepSeek-V4-Flash-0731
            name: DeepSeek V4 Flash 0731 (DeepInfra)
          - id: deepseek-ai/DeepSeek-V3.2
            name: DeepSeek V3.2 (DeepInfra)
          # Backups for when V4.1 Flash is overloaded (own GPU pools).
          - id: deepseek-ai/DeepSeek-V4-Pro
            name: DeepSeek V4 Pro (DeepInfra)
          - id: deepseek-ai/DeepSeek-R1-0528
            name: DeepSeek R1 0528 (DeepInfra)

- id: acp
  config:
    provider: deepinfra
    model: deepseek-ai/DeepSeek-V4.1-Flash-1017

- id: agent-default-model
  config:
    provider: deepinfra
    model: deepseek-ai/DeepSeek-V4.1-Flash-1017
SHAREDEOF

# Re-write only when the current file differs, so the script never clobbers a
# manual edit (a deliberate new model would otherwise be overwritten on install).
if [ ! -f "$SHARED_MODELS" ]; then
    cp "$SHARED_MODELS_TMP" "$SHARED_MODELS"
    green "  ✓ $SHARED_MODELS created (models shared by every profile)"
else
    green "  ✓ $SHARED_MODELS exists (edits there apply to every profile via --patch)"
fi
rm -f "$SHARED_MODELS_TMP"

# The package.json beside the profile carries the lab as linked dependencies —
# that is how the slice-check and the secrets guard load. A fresh profile needs
# one; `pnpm install` in the profile dir links it (the cardine profile is linked
# that way). Without pnpm this cannot be done here; the status reports it.
if [ ! -f "${DSH_PROFILE_DIR}/package.json" ]; then
    cat >"${DSH_PROFILE_DIR}/package.json" <<PKGEOF
{
  "name": "dsh-profile-${PROFILE_NAME}",
  "private": true,
  "dependencies": {
    "cardine-slice-check": "link:${LAB_DIR}/cardine-slice-check",
    "cardine-secrets-guard": "link:${LAB_DIR}/cardine-secrets-guard"
  },
  "dsh": {
    "profile": {
      "bundles": [
        "@deepseek-ai/dsh-base",
        "@deepseek-ai/dsh-acp-app"
      ]
    }
  }
}
PKGEOF
    green "  ✓ ${DSH_PROFILE_DIR}/package.json"
    yellow "  ~ link it once: cd ${DSH_PROFILE_DIR} && pnpm install"
else
    green "  ✓ ${DSH_PROFILE_DIR}/package.json already exists"
fi

###############################################################################
# 7. Zed configuration ~/.config/zed/settings.json (JSONC-safe)
###############################################################################
echo ""
echo "=== Zed configuration ==="

mkdir -p "$(dirname "$ZED_SETTINGS")"

NODE_SCRIPT='
const fs = require("fs");
const filePath = process.argv[1];
const dshPath = process.env.HOME + "/.local/bin/dsh";

function stripJsonc(text) {
    let out = "";
    let inString = false;
    let escaped = false;
    for (let i = 0; i < text.length; i++) {
        const c = text[i];
        const next = text[i + 1];
        if (inString) {
            out += c;
            if (escaped) { escaped = false; }
            else if (c === "\\") { escaped = true; }
            else if (c === "\"") { inString = false; }
        } else if (c === "\"") {
            inString = true;
            out += c;
        } else if (c === "/" && next === "/") {
            while (i < text.length && text[i] !== "\n") i++;
            out += "\n";
        } else if (c === "/" && next === "*") {
            i += 2;
            while (i < text.length && !(text[i] === "*" && text[i + 1] === "/")) i++;
            i++;
        } else {
            out += c;
        }
    }
    return out.replace(/,\s*([}\]])/g, "$1");
}

let settings = {};
if (fs.existsSync(filePath)) {
    const raw = fs.readFileSync(filePath, "utf-8").trim();
    if (raw.length > 0) {
        try {
            settings = JSON.parse(stripJsonc(raw));
        } catch (e) {
            console.error("Error parsing " + filePath + ": " + e.message);
            console.error("Aborted to protect the existing Zed settings.");
            process.exit(1);
        }
    }
}

if (!settings.agent_servers || typeof settings.agent_servers !== "object") {
    settings.agent_servers = {};
}

// One server per project: the server name carries the profile, and the args use
// it. Without the suffix a second install would re-point the only server
// ("DeepSeek Harness") at its own profile, and the first project would load the
// other one.
const PROFILE = process.env.INSTALL_PROFILE;
const WIDE = process.env.INSTALL_WIDE === "1";
const CARDINE = PROFILE === "cardine";
// The wide and cardine setups are sibling servers, not replacements: same
// files, different env. cardine is the one default profile; a named side
// profile gets a parenthesized server name with the profile env.
const key = WIDE
    ? "DeepSeek Harness (full)"
    : CARDINE ? "DeepSeek Harness (cardine)"
    : "DeepSeek Harness (" + PROFILE + ")";
const existing = settings.agent_servers[key] || {};
const env = { ...(existing.env || {}) };
delete env.CARDINE_WORKSPACE;
env.PATH = process.env.HOME + "/.jarvis/bin:" + process.env.HOME + "/.local/bin:/usr/bin:/bin";
env.DSH_TELEMETRY_MODE = "OFF";
// The two halves of wide mode, set together on purpose: the profile lifts the
// upstream limits (sandbox.patch.yml) and this keeps the kernel boundary
// ($HOME rw, secrets ro). One without the other is the failure check-sandbox
// now looks for, so a reinstall can never leave a half-configured entry.
const patches = ["--patch", process.env.HOME + "/.dsh/shared/models.patch.yml"];
if (WIDE) {
    patches.push("--patch", process.env.HOME + "/.dsh/shared/sandbox.patch.yml");
    env.CARDINE_BWRAP_WIDE = "1";
    delete env.CARDINE_BWRAP_PROFILE;
} else {
    delete env.CARDINE_BWRAP_WIDE;
}
if (CARDINE) {
    env.CARDINE_BWRAP_PROFILE = "cardine";
    delete env.CARDINE_BWRAP_WIDE;
}

settings.agent_servers[key] = {
    ...existing,
    type: "custom",
    command: dshPath,
    args: ["--profile", PROFILE, ...patches],
    env: env
};

fs.writeFileSync(filePath, JSON.stringify(settings, null, 2) + "\n", "utf-8");
console.log("  ✓ agent server \"" + key + "\" configured in " + filePath);
'

INSTALL_PROFILE="$PROFILE_NAME" INSTALL_WIDE="$WIDE_PROFILE" node -e "$NODE_SCRIPT" "$ZED_SETTINGS"

###############################################################################
# 8. Makefile helpers - `make which-model/doctor/status/install` for the project
###############################################################################
echo ""
echo "=== Makefile helpers ==="

MAKEFILE_TARGET="${REPO_ROOT}/Makefile"
if [ -f "$MAKEFILE_TARGET" ]; then
    yellow "  ~ ${MAKEFILE_TARGET} exists - leaving it alone. To get 'make which-model' adopt ${LAB_DIR}/Makefile.lab as your Makefile."
else
    cp "${LAB_DIR}/Makefile.lab" "$MAKEFILE_TARGET"
    green "  ✓ created ${MAKEFILE_TARGET} from cardine-lab (try: make which-model, make doctor)"
fi

###############################################################################
# Done
###############################################################################
echo ""
echo "============================================================"
green "  install-lab — done!"
echo "============================================================"
echo ""
echo "One manual step left (if your key is still empty):"
echo ""
echo "  1. Open ~/.dsh/.env and fill in your DeepInfra API key:"
echo ""
echo "       DEEPSEEK_API_KEY=sk-..."
echo ""
echo "  2. In Zed, start a new thread 'DeepSeek Harness' in the Agent panel."
echo "     The server runs 'dsh --profile ${PROFILE_NAME}' (workspaceRoot: ${REPO_ROOT})."
echo "     One profile per project: DSH resolves the workspace from this profile."
echo ""
echo "  3. (Recommended) Install the LLM gateway daemon for automated reviews:"
echo ""
echo "       cp \"${LAB_DIR}/llm-gateway-daemon\" \"${DSH_PREFIX}/bin/\""
echo "       mkdir -p ~/.config/systemd/user"
echo "       cp \"${LAB_DIR}/llm-gateway-daemon.service\" ~/.config/systemd/user/"
echo "       systemctl --user daemon-reload"
echo "       systemctl --user enable --now llm-gateway-daemon"
echo "       systemctl --user status llm-gateway-daemon"
echo ""
echo "     The daemon reads ~/.dsh/.env at startup and exposes a Unix socket."
echo "     The agent in the cage can call it without ever seeing the API key."
echo ""
echo "  4. Optional: index this repo with:"
echo ""
echo "       cd ${REPO_ROOT}"
echo "       ~/.local/bin/jarvis index \"\$(pwd)\" --no-semantic"
echo ""
echo "     (Without --no-semantic jarvis tries to build a semantic index,"
echo "      which needs a multi-GB model weight downloaded.)"
echo ""
