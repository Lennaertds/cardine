#!/usr/bin/env bash
# check-sandbox.sh — the gate of ADR 0017. One matrix: route × direction.
#
# Cells a shell can measure are measured by this script (via check-bwrap-secrets.sh).
# Cells that only exist in a DSH process (read/glob, approval, or whether the
# tool is registered at all) are checked against the profile in install-lab.sh
# — that is the repo contract. The installed profile on this
# machine is a warning: a fresh checkout does not have it, and a
# deviating profile only applies after a new DSH session.
#
# Usage: bash packages/lab/scripts/check-sandbox.sh
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CARDINE_DIR="$(cd "$LAB_DIR/../.." && pwd)"
INSTALL="$LAB_DIR/install-lab.sh"
BWRAP="$LAB_DIR/cardine-bwrap"
DSH_HOME_DIR="${DSH_HOME:-$HOME/.dsh}"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

# Find the profile that owns this project, same logic as cardine-speed.sh. The
# cardine profile (specs/cardine-profile.md) sets workspaceRoot to ~/Documents,
# an ANCESTOR of each repo it opens, so match "project is under the root" — an
# exact match was enough back when each profile rooted at the repo itself.
PROFILE=""
for p in "$DSH_HOME_DIR"/profiles/*/cordis.patch.yml; do
  [[ -f "$p" ]] || continue
  root="$(awk '/^ *workspaceRoot:/{sub(/^ *workspaceRoot: */,""); print; exit}' "$p")"
  root="${root%/}/"
  if [[ "${PROJECT_DIR%/}/" == "$root"* ]]; then
    PROFILE="$p"
    break
  fi
done
# Fallback: the active DSH_PROFILE env var, then the single cardine profile.
if [[ -z "$PROFILE" && -n "${DSH_PROFILE:-}" ]]; then
  PROFILE="$DSH_HOME_DIR/profiles/$DSH_PROFILE/cordis.patch.yml"
  [[ -f "$PROFILE" ]] || PROFILE=""
fi
if [[ -z "$PROFILE" ]]; then
  PROFILE="$DSH_HOME_DIR/profiles/cardine/cordis.patch.yml"
fi

fails=0
warns=0
ok() { echo "  ok    $1"; }
warn() { echo "  WARNING  $1"; warns=$((warns + 1)); }
bad() { echo "  FAIL  $1"; fails=$((fails + 1)); }

echo "check-sandbox: shell cage"
if bash "$LAB_DIR/scripts/check-bwrap-secrets.sh"; then
  ok "shell read/write: inside yes, outside no, write visible on the host"
else
  bad "shell cage (check-bwrap-secrets)"
fi

echo "check-sandbox: wide mode (ADR 0020)"
if bash "$LAB_DIR/scripts/check-bwrap-wide.sh"; then
  ok "wide mode: HOME open, secrets read-open and write-closed"
else
  bad "wide mode (check-bwrap-wide)"
fi

echo "check-sandbox: read boundary and repo secrets"
if bash "$LAB_DIR/scripts/check-secrets.sh"; then
  ok "guard tests and no secret in git"
else
  bad "read boundary (check-secrets)"
fi

echo "check-sandbox: profile source (install-lab.sh)"
need() {
  local label="$1" pattern="$2"
  if grep -q "$pattern" "$INSTALL"; then
    ok "$label"
  else
    bad "$label missing in install-lab.sh"
  fi
}
# The profile knobs are emitted through ${SANDBOX_MODE}/${APPROVAL_POLICY}/
# ${TOOL_WRITE} so one generator produces both the tight and the wide profile.
# Asserting the literal strings would only pass while the template was
# hard-coded; assert both branches of the assignment instead.
need "sandbox-policy default workspace-write" 'SANDBOX_MODE="workspace-write"'
need "approval default never" 'APPROVAL_POLICY="never"'
need "tool-fs default off" 'TOOL_WRITE="false"'
need "wide branch danger-full-access" 'SANDBOX_MODE="danger-full-access"'
need "wide branch approval ask" 'APPROVAL_POLICY="ask"'
need "wide branch tool-fs on" 'TOOL_WRITE="true"'
need "profile reads the sandbox knob" 'mode: ${SANDBOX_MODE}'
need "profile reads the approval knob" 'policy: ${APPROVAL_POLICY}'
need "profile reads the tool-fs knob" 'write: ${TOOL_WRITE}'
need "workspaceRoot is the repo" 'workspaceRoot: ${REPO_ROOT}'
if grep -q 'process.cwd()' "$INSTALL"; then
  bad "install-lab.sh still uses process.cwd()"
else
  ok "no process.cwd() in the profile"
fi
# danger-full-access is allowed, but only in the wide setup: the mode lifts the
# upstream limits in front of the shell, and CARDINE_BWRAP_WIDE=1 keeps the cage
# as the runner. A profile that asks for danger-full-access WITHOUT the wide cage
# is an unconfined shell and stays red (ADR 0020).
if grep -q 'danger-full-access' "$INSTALL"; then
  if grep -q 'CARDINE_BWRAP_WIDE=1\|CARDINE_BWRAP_WIDE: "1"\|CARDINE_BWRAP_WIDE: 1' "$INSTALL"; then
    ok "danger-full-access only with the wide cage"
  else
    bad "install-lab.sh sets danger-full-access without CARDINE_BWRAP_WIDE (unconfined shell)"
  fi
else
  ok "no danger-full-access in the profile"
fi
if grep -q 'tool-fs-search' "$INSTALL" && grep -A2 'id: tool-fs-search' "$INSTALL" | grep -q 'disabled: true'; then
  bad "tool-fs-search is off (glob/grep must stay on)"
else
  ok "glob/grep stay on"
fi

echo "check-sandbox: cage source (cardine-bwrap)"
if grep -q 'tmp-overlay\|overlay-src' "$BWRAP"; then
  bad "cardine-bwrap still uses an overlay"
else
  ok "no overlay in cardine-bwrap"
fi
if grep -q -- '--bind "$tmp_dir" /tmp' "$BWRAP"; then
  ok "/tmp is a bind to a host folder"
else
  bad "/tmp is not a shared bind"
fi
if grep -q -- '--unshare-user' "$BWRAP"; then
  ok "user-namespace in cardine-bwrap"
else
  bad "cardine-bwrap has no user namespace"
fi
if grep -E -q '^[[:space:]]*--unshare-net[[:space:]]*$' "$BWRAP"; then
  bad "cardine-bwrap cuts off the network (ADR 0017: the network stays open)"
else
  ok "the shell network stays open"
fi

echo "check-sandbox: installed profile"
if [[ -f "$PROFILE" ]]; then
  live_ok=1
  grep -q 'policy: never' "$PROFILE" || live_ok=0
  # The tool-fs knot has two valid styles: the old tight profile closes the
  # tool (write:false, edit:false); the cardine profile opens it because
  # cardine-bwrap is the write boundary (write:true, edit:true). Whichever
  # style is installed, the knot must be internally consistent.
  if grep -q 'write: false' "$PROFILE"; then
    grep -q 'edit: false' "$PROFILE" || live_ok=0
  elif grep -q 'write: true' "$PROFILE"; then
    grep -q 'edit: true' "$PROFILE" || live_ok=0
  else
    live_ok=0
  fi
  grep -q 'mode: workspace-write' "$PROFILE" || live_ok=0
  if grep -q 'process.cwd()' "$PROFILE"; then
    live_ok=0
  fi
  profile_name="$(basename "$(dirname "$PROFILE")")"
  if [[ "$live_ok" -eq 1 ]]; then
    ok "profile '$profile_name' on disk matches (applies after a new DSH session)"
  else
    warn "profile '$profile_name' on disk differs — rerun install-lab.sh, then restart DSH"
  fi
else
  warn "no profile at $PROFILE — expected on a fresh checkout, locally: make install-lab"
fi

echo "check-sandbox: matrix"
echo "  shell read, inside the workspace      must   (measured)"
echo "  shell read, outside the workspace     must not (measured)"
echo "  shell write, inside the workspace     must, on the host (measured)"
echo "  shell write, outside                  must not, host unchanged (measured)"
echo "  read/glob/grep, inside the workspace  must   (guard test)"
echo "  read/glob/grep, outside               must not (guard test)"
echo "  write/edit/apply_patch                tool off (profile source)"
echo "  make check inside the cage            this gate"
echo "  approval dialog                       never (profile source)"
echo "  user namespace                        must (uid map, measured)"
echo "  outgoing TCP from the shell           must (measured)"

if [[ "$fails" -gt 0 ]]; then
  echo "check-sandbox: $fails failure(s), $warns warning(s)" >&2
  exit 1
fi
echo "check-sandbox: green ($warns warning(s))"
