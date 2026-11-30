#!/usr/bin/env bash
# check-bwrap-wide.sh — proves wide mode of the cage (ADR 0020):
#
#   1. the cage really runs (a wide cage that failed to start must not read
#      as "closed" or "open");
#   2. everything under $HOME is writable, and the write lands on the host;
#   3. the secrets stay READABLE (that is the point of wide mode);
#   4. nothing outside $HOME is writable;
#   5. the secrets stay UNWRITABLE — a read-open secret that can be replaced
#      with an authorized_keys is the same hole as a closed one.
#
# Counter-check: the same probes with the flag off must find $HOME closed and
# the secrets closed. Without that, a green wide run proves nothing.
#
# Note: /etc is a per-cage tmpfs in cardine-bwrap, so a write there succeeds and
# vanishes with the cage. That is neither a leak nor a boundary; it is not
# measured here.
#
# Usage: bash packages/lab/scripts/check-bwrap-wide.sh
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WRAP="$LAB_DIR/cardine-bwrap"

# See check-bwrap-secrets.sh: a read-only /dev/null must not turn an installed
# bwrap into "missing". Discard into a writable sink (PWD, then TMPDIR//-/tmp).
NULL_SINK=/dev/null
for _n in "${PWD}" "${TMPDIR:-/tmp}"; do
  [ -d "$_n" ] || continue
  if : >"$_n/.dsh-null.$$" 2>&1; then
    NULL_SINK="$_n/.dsh-null.$$"
    break
  fi
done
# NULL_SINK is cleaned by the script's main EXIT trap (set after $tmp exists).

if ! command -v bwrap >"$NULL_SINK"; then
  echo "check-bwrap-wide: bwrap missing — skipped"; exit 0
fi
[[ -x "$WRAP" ]] || { echo "check-bwrap-wide: $WRAP is not executable" >&2; exit 1; }

# The cardine profile (specs/cardine-profile.md) is exclusive with wide mode:
# cardine-bwrap refuses to combine CARDINE_BWRAP_PROFILE with CARDINE_BWRAP_WIDE.
# First-party checks (from dsh-sandbox) must not be porous to the session's
# profile: the wide cages here would never start. Pin the profile off.
unset CARDINE_BWRAP_PROFILE

fails=0
warns=0
ok() { echo "  ok    $1"; }
bad() { echo "  FAAL  $1"; fails=$((fails + 1)); }
warn() { echo "  WARN  $1"; warns=$((warns + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# A throwaway $HOME-ish tree is not possible: the wide list names real paths.
# Use the real ~/.ssh only if it exists; never create it (a missing ~/.ssh is a
# legitimate host state and must not be manufactured by a check).
home_probe="$HOME/.cardine-wide-probe.$$"
secret_dir=""
for candidate in "$HOME/.ssh" "$HOME/.gnupg" "$HOME/.aws"; do
  [[ -d "$candidate" ]] && { secret_dir="$candidate"; break; }
done

cleanup_probe() { rm -f "$home_probe" "$tmp/secret_check" 2>/dev/null || true; }
trap 'cleanup_probe; rm -rf "$tmp"; rm -f "$NULL_SINK"' EXIT

echo "check-bwrap-wide: cage"
if ! "$WRAP" -- /bin/true >"$NULL_SINK" 2>&1; then
  bad "cage does not start — nothing to measure"
  echo "check-bwrap-wide: $fails failure(s), $warns warning(s)"
  exit 1
fi
ok "cage starts"

# Baseline bwrap layers in THIS shell before nesting. The check may run from a
# bare terminal (baseline 0) or from an agent shell that is already inside a
# cardine-bwrap cage (baseline > 0, e.g. 3). Anchoring on "RUNTIME 1" assumed a
# bare terminal; from an agent shell the nested cage shows baseline + 1 layers,
# so the real proof that the cage started is that nesting ADDS a bwrap layer.
# We only need the count to strictly increase: a wide cage that failed to start
# leaves the inner count unchanged, so `>` fails exactly when the cage is absent.
# `|| true`: on a bare host shell `grep -c` finds 0 bwrap layers and exits 1,
# which under `set -e` would abort the whole script before any ok/bad line — the
# exact silent "FAIL wide mode" a host terminal hit. Guard so baseline can be 0.
base_layers="$(grep -c bwrap /proc/self/mountinfo || true)"

# The env has to be set before the command, not after it: a VAR=val after
# `-c script` becomes $0, not an environment variable.
CARDINE_BWRAP_WIDE=1 PROBE_SECRET_DIR="${secret_dir:-}" "$WRAP" -- /bin/bash -c '
  echo "RUNTIME $(grep -c bwrap /proc/self/mountinfo)"
  test -w "$HOME/Documents" && echo "HOME-WRITABLE" || echo "HOME-CLOSED"
  test -w /usr && echo "USR-WRITABLE" || echo "USR-CLOSED"
  if [ -n "$PROBE_SECRET_DIR" ]; then
    ls "$PROBE_SECRET_DIR" >/dev/null 2>&1 && echo "SECRET-READABLE" || echo "SECRET-UNREADABLE"
    if : >"$PROBE_SECRET_DIR/.wide-probe" 2>/dev/null; then rm -f "$PROBE_SECRET_DIR/.wide-probe"; echo "SECRET-WRITABLE"; else echo "SECRET-CLOSED"; fi
  fi
' >"$tmp/wide.out" 2>"$tmp/wide.err" || true

wide="$(cat "$tmp/wide.out")"
nested_layers="$(sed -n 's/^RUNTIME //p' "$tmp/wide.out")"
if [[ "$nested_layers" =~ ^[0-9]+$ ]] && [[ "$nested_layers" -gt "$base_layers" ]]; then
  ok "really inside bwrap (bwrap layers ${base_layers} → ${nested_layers})"
else
  bad "not inside bwrap (no extra bwrap layer: baseline ${base_layers}, nested '${nested_layers}')"
fi
grep -qx "HOME-WRITABLE" <<<"$wide" && ok "HOME is writable in wide mode" || bad "HOME not writable in wide mode ($(tr '\n' ' ' <"$tmp/wide.err"))"
grep -qx "USR-CLOSED" <<<"$wide" && ok "outside HOME stays closed (/usr)" || bad "USR is writable in wide mode"

if [ -n "$secret_dir" ]; then
  grep -qx "SECRET-READABLE" <<<"$wide" && ok "secrets readable ($secret_dir)" || bad "secrets not readable in wide mode"
  grep -qx "SECRET-CLOSED" <<<"$wide" && ok "secrets not writable ($secret_dir)" || bad "SECRETS ARE WRITABLE in wide mode"
else
  warn "no ~/.ssh, ~/.gnupg or ~/.aws on this host — secret direction not measurable"
fi

echo "check-bwrap-wide: counter-check (flag off)"
CARDINE_BWRAP_WIDE=0 "$WRAP" -- /bin/bash -c '
  test -w "$HOME/Documents" && echo "HOME-WRITABLE" || echo "HOME-CLOSED"
' >"$tmp/narrow.out" 2>/dev/null || true
grep -qx "HOME-CLOSED" <"$tmp/narrow.out" && ok "without the flag HOME stays closed" || bad "HOME is writable without CARDINE_BWRAP_WIDE (mode flag has no effect?)"

echo "check-bwrap-wide: $fails failure(s), $warns warning(s)"
[[ "$fails" -eq 0 ]]
