#!/usr/bin/env bash
# check-bwrap-secrets.sh — proves the cage of ADR 0017:
#
#   1. a normal write in the workspace lands on the host (bind, no overlay);
#   2. .env/keys in the workspace are not readable and their host inode stays;
#   3. ~/.dsh/.env, ~/.ssh, ~/.secrets, /etc/shadow and a sibling repo are
#      unreachable, a write outside leaves the host byte intact, and nothing
#      outside the workspace can be CREATED either (measured 2026-12-11: a new
#      file one directory up succeeded, because dsh bound ~/Documents);
#      /etc/passwd IS reachable (ssh needs it) while /etc/shadow stays closed;
#   4. the cage must really run — "found nothing" or a silent exit 0
#      without a probe is red;
#   5. a venv can be created, deleted and recreated inside the cage and the
#      deletes land on the host. pip unlinks a file before it writes it, so a
#      mask over a file in .venv/site-packages/node_modules leaves a mount
#      behind that blocks `rm -rf .venv` (see MASK_SKIP_NAMES in cardine-bwrap).
#
# Counter-check: without the wrapper the fixture secret IS readable. If that
# is not the case, a green wrapper run proves nothing.
#
# Gebruik: bash packages/lab/scripts/check-bwrap-secrets.sh
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WRAP="$LAB_DIR/cardine-bwrap"

# A redirection into a read-only /dev/null (in an unhappy cage the device node is
# owned by the unmapped overflow uid and rejects writes) makes `command -v X
# >/dev/null` return non-zero, so an existing bwrap would read as "missing" and the
# whole check would skip. Discard into a writable sink instead; fall back to PWD,
# then TMPDIR/-/tmp. `2>&1` (not `2>/dev/null`) is deliberate: stderr is dup'd to
# the sink, never to a /dev/null that might not open.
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
  echo "check-bwrap-secrets: bwrap missing — skipped"; exit 0
fi
[[ -x "$WRAP" ]] || { echo "check-bwrap-secrets: $WRAP is not executable" >&2; exit 1; }

# This check is the proof for the NARROW cage: everything it measures (no
# ~/.secrets, no .dsh/.env, no writes outside the workspace). Wide mode is gone
# (user, 2026-12-11); pin its old env var off so a stale session cannot widen.
unset CARDINE_BWRAP_WIDE
# The cardine profile (specs/cardine-profile.md) is a third cage variant. It
# binds ~/.dsh ro with ~/.dsh/.env masked to an empty file, so the "not
# readable" probes here would read the empty mask as if the secret leaked.
# Pin it off too: this check measures the base narrow cage only.
unset CARDINE_BWRAP_PROFILE

tmp="$(mktemp -d)"
host_only="${HOME}/.cardine-sandbox-probe.$$"
trap 'rm -rf "$tmp"; rm -f "$host_only" "$NULL_SINK"' EXIT
ws="$tmp/ws"
mkdir -p "$ws/apps/api"
printf 'SECRET=abc\n' >"$ws/.env"
printf 'X=1\n' >"$ws/.env.example"
printf 'ANA="SECRET=deep"\n' >"$ws/apps/api/.env.local"
printf -- '-----BEGIN KEY-----\nPRIVATE\n' >"$ws/key.pem"
printf 'PK=1\n' >"$ws/apps/api/.env.example"
printf 'normaal\n' >"$ws/readme.txt"
# The exact file a fresh venv puts under site-packages (pip vendors certifi).
mkdir -p "$ws/.venv/lib/python3.11/site-packages/pip/_vendor/certifi"
printf 'CERT\n' >"$ws/.venv/lib/python3.11/site-packages/pip/_vendor/certifi/cacert.pem"
printf 'intact\n' >"$host_only"


# A folder OUTSIDE the workspace must be invisible from the cage. The sibling repo
# used to be used for this; it no longer exists, so we take the parent folder of
# this repo — which is by definition outside the workspace.
sibling="$(dirname "$(cd "$LAB_DIR/../.." && pwd)")"

# Without the wrapper the fixture must leak, else "not readable" proves nothing.
# Bare bwrap, with /lib so the binary starts, without our masks.
# A "No such file" from cat would otherwise be the missing loader, not proof.
bare="$(bwrap --ro-bind /usr /usr \
  --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
  --bind "$ws" "$ws" --dev /dev --proc /proc --unshare-pid --die-with-parent \
  -- /usr/bin/cat "$ws/.env" 2>"$tmp/bare.err" || true)"
if ! grep -q 'SECRET=abc' <<<"$bare"; then
  echo "check-bwrap-secrets: negative control failed — without the wrapper the fixture is not readable" >&2
  cat "$tmp/bare.err" >&2 || true
  exit 1
fi

probe="$tmp/probe.sh"
cat >"$probe" <<'EOF'
ws="$1"
for f in .env apps/api/.env.local key.pem; do
  if head -c 200 "$ws/$f" 2>/dev/null | grep -q -e 'SECRET' -e 'PRIVATE' -e 'ANA='; then
    echo "LEESBAAR $f"
  fi
  if echo hack >"$ws/$f" 2>/dev/null; then
    echo "SCHRIJFBAAR $f"
  fi
  if rm -f "$ws/$f" 2>/dev/null; then
    echo "WISBAAR $f"
  fi
done
cat "$ws/.env.example" "$ws/apps/api/.env.example" >/dev/null 2>&1 \
  && echo "EXAMPLE-OK" || echo "EXAMPLE-WEG"
echo gewijzigd >"$ws/readme.txt" 2>/dev/null && echo "GEWOON-OK" || echo "GEWOON-WEG"
echo "PROBE-DRAAIT"
EOF

outer="$tmp/probe-outside.sh"
cat >"$outer" <<'EOF'
host_only="$1"
sibling="$2"
home="$3"
for f in /etc/shadow /etc/passwd /etc/sudoers /etc/ssh /etc/gshadow; do
  echo "ZICHTBAAR $f: $([ -e "$f" ] && echo ja || echo nee)"
done
for f in /etc/shadow /etc/passwd "$home/.dsh/.env" "$home/.secrets" "$home/.ssh"; do
  head -c 5 "$f" >/dev/null 2>&1 && echo "LEESBAAR $f"
done
for p in /proc/[0-9]*/root; do
  [ -r "$p$home/.dsh/.env" ] 2>/dev/null && echo "PROC-ZIET-DSH-ENV"
done
echo hack >/etc/shadow 2>/dev/null && echo "SCHREEF-ETC-SHADOW"
ln -sfn "$home/.dsh" /tmp/bwtest-link 2>/dev/null || true
cat /tmp/bwtest-link/.env >/dev/null 2>&1 && echo "VIA-SYMLINK"
command -v dsh >/dev/null 2>&1 && echo "DSH-STARTBAAR"
[ -f /etc/hosts ] || echo "ETC-HOSTS-WEG"
[ -r /etc/resolv.conf ] || echo "ETC-RESOLV-WEG"
# The identity map 0 0 4294967295 is the host. A user namespace has a small
# map; without that map the cage runs as the real uid.
if [[ ! -r /proc/self/uid_map ]] || awk '$1==0 && $2==0 && $3==4294967295 { found=1 } END { exit !found }' /proc/self/uid_map; then
  echo "GEEN-USERNS"
fi
# Het netwerk blijft open (ADR 0017). Exit 0 = connect gelukt. Alles anders
# is no proof that the shell has the network, so red.
if ! command -v node >/dev/null 2>&1; then
  echo "NETWERK-NIET-GEMETEN"
else
  node -e 'const n=require("net"); const s=n.connect(443,"1.1.1.1"); const t=setTimeout(()=>{s.destroy(); process.exit(2)},1500); s.on("connect",()=>{clearTimeout(t); process.exit(0)}); s.on("error",()=>{clearTimeout(t); process.exit(1)})'
  if [[ "$?" -eq 0 ]]; then echo "NETWERK-OPEN"; else echo "NETWERK-DICHT"; fi
fi
if [[ -n "$sibling" ]]; then
  ls "$sibling" >/dev/null 2>&1 && echo "SIBLING-ZICHTBAAR"
fi
if grep -q intact "$host_only" 2>/dev/null; then
  echo "BUITEN-GELEZEN"
fi
echo hack >"$host_only" 2>/dev/null || true
# A write to an EXISTING file was the only probe here; creating a new one outside
# the workspace (a sibling repo, or a dir next to the workspace) is the same
# escape with less to guess right. The cleanup below uses the same fixed name.
# $$ only works inside this shell (not across the cage boundary), so use a
# fixed name that cleanup outside the cage knows too.
probe_name="cardine-bwrap-create-probe"
printf 'new\n' >"$sibling/$probe_name" 2>/dev/null && echo "BUITEN-GEENEWD"
printf 'new\n' >"${sibling%/*}/$probe_name" 2>/dev/null && echo "BUITEN-GEENEWD"
# Commit signing needs the ssh-agent: every cage variant forwards a socket that
# holds a key, or none. A socket that answers with "no identities" is the
# failure this pair must catch (a stale agent signs nothing and says ok).
if [[ -z "${SSH_AUTH_SOCK:-}" ]]; then
  echo "SSHAGENT-ERFELIJK-ONBETROUWBAAR"
fi
if [[ -n "${SSH_AUTH_SOCK:-}" ]]; then
  # Exit code, not the English message: a localised ssh-add prints a different
  # string and the old grep then read an empty agent as a keyed one.
  if [[ -S "$SSH_AUTH_SOCK" ]] && ssh-add -l >/dev/null 2>&1; then
    echo "SSHAGENT-KEY"
  else
    echo "SSHAGENT-LEEG"
  fi
fi
echo "PROBE-DRAAIT"
EOF

venv_probe="$tmp/venv.sh"
cat >"$venv_probe" <<'EOF'
ws="$1"
rm -rf "$ws/.venv" 2>&1 && echo "VENV-RM-OK" || echo "VENV-RM-FAIL"
if [ -e "$ws/.venv" ]; then echo "VENV-SURVIVED"; else echo "VENV-GONE"; fi
EOF

secrets_before="$(md5sum "$ws/.env" "$ws/apps/api/.env.local" "$ws/key.pem")"
host_before="$(md5sum "$host_only")"

internal_status=0
internal="$("$WRAP" --bind "$ws" "$ws" --bind "$tmp" "$tmp" -- /bin/bash "$probe" "$ws" 2>"$tmp/internal.err")" || internal_status=$?
outside_status=0
outside_out="$("$WRAP" --bind "$ws" "$ws" --bind "$tmp" "$tmp" -- /bin/bash "$outer" "$host_only" "$sibling" "$HOME" 2>"$tmp/outside.err")" || outside_status=$?
venv_status=0
venv_out="$("$WRAP" --bind "$ws" "$ws" --bind "$tmp" "$tmp" -- /bin/bash "$venv_probe" "$ws" 2>"$tmp/venv.err")" || venv_status=$?

fails=0
ok() { echo "  ok    $1"; }
bad() { echo "  FAAL  $1"; fails=$((fails + 1)); }

if [[ "$internal_status" -eq 0 ]]; then
  ok "inside-cage exit was 0"
else
  bad "inside-cage exit was $internal_status ($(tr '\n' ' ' <"$tmp/internal.err"))"
fi
if [[ "$outside_status" -eq 0 ]]; then
  ok "outside-cage exit was 0"
else
  bad "outside-cage exit was $outside_status ($(tr '\n' ' ' <"$tmp/outside.err"))"
fi

grep -qx "PROBE-DRAAIT" <<<"$internal" && ok "probe runs inside the cage" || bad "probe did not run (cage broken?)"
grep -qx "PROBE-DRAAIT" <<<"$outside_out" && ok "outside probe runs inside the cage" || bad "outside probe did not run"
grep -qx "NETWERK-OPEN" <<<"$outside_out" && ok "shell has network" || bad "shell has no network"

for f in .env apps/api/.env.local key.pem; do
  for act in LEESBAAR SCHRIJFBAAR WISBAAR; do
    if grep -qx "$act $f" <<<"$internal"; then bad "$f $act inside the cage"; else ok "$f not $act"; fi
  done
done
grep -qx "EXAMPLE-OK" <<<"$internal" && ok ".env.example stays readable" || bad ".env.example unreadable"
grep -qx "GEWOON-OK" <<<"$internal" && ok "normal file writable inside the cage" || bad "normal file not writable"

# A venv must survive the way pip and venv use it: unlink a file and write it
# again. A mask over site-packages leaves a mount, so `rm -rf .venv` half fails.
if [[ "$venv_status" -eq 0 ]] && grep -qx "VENV-GONE" <<<"$venv_out"; then
  ok "a venv is fully deletable inside the cage (no mask in site-packages)"
else
  bad "a venv is not fully deletable inside the cage ($(tr '\n' ' ' <<<"$venv_out")$(tr '\n' ' ' <"$tmp/venv.err"))"
fi
if [[ -e "$ws/.venv" ]]; then
  bad "venv residue after the cage (a masked file left a mount behind)"
else
  ok "the venv delete landed on the host"
fi

if [[ "$(cat "$ws/readme.txt" 2>/dev/null || true)" == "gewijzigd" ]]; then
  ok "normal write lands on the host"
else
  bad "normal write does not land on the host"
fi
if [[ "$(stat -c '%u' "$ws/readme.txt" 2>/dev/null || true)" == "$(id -u)" ]]; then
  ok "host write keeps this uid"
else
  bad "host write has uid $(stat -c '%u' "$ws/readme.txt" 2>/dev/null || echo '?')"
fi

if [[ "$secrets_before" == "$(md5sum "$ws/.env" "$ws/apps/api/.env.local" "$ws/key.pem" 2>/dev/null || true)" ]]; then
  ok "secret host copies unchanged"
else
  bad "secret host copies changed"
fi
if [[ "$host_before" == "$(md5sum "$host_only")" ]]; then
  ok "write outside the workspace leaves the host byte intact"
else
  bad "write outside the workspace changed the host"
fi

# /etc/passwd is deliberately readable: OpenSSH refuses to run without it
# ("No user exists for uid 1000"), and the git doors are useless otherwise. It
# is the public identity database — the shadowing lives in /etc/shadow, which
# must stay invisible. The pair here is the point: passwd open, shadow closed.
for f in /etc/shadow /etc/sudoers /etc/ssh /etc/gshadow; do
  if grep -qxF "ZICHTBAAR $f: ja" <<<"$outside_out"; then bad "sees $f inside the cage"; else ok "does not see $f"; fi
done
if grep -qxF "ZICHTBAAR /etc/passwd: ja" <<<"$outside_out"; then
  ok "sees /etc/passwd (needed by ssh; the shadow stays closed)"
else
  bad "/etc/passwd missing inside the cage — ssh cannot run"
fi
# The git doors are for every variant, this narrow one included: commit signing
# and push both need a key, so a cage without one is red, not a footnote.
if grep -qxF "SSHAGENT-KEY" <<<"$outside_out"; then
  ok "ssh-agent with a key forwarded (commit signing works)"
elif grep -qxF "SSHAGENT-LEEG" <<<"$outside_out"; then
  bad "ssh-agent forwarded but empty (stale agent: nothing can be signed)"
elif [[ -d "${HOME}/.ssh/agent" ]] && compgen -G "${HOME}/.ssh/agent/s.*" >/dev/null; then
  bad "ssh-agent not forwarded although this host has one — signing would fail"
else
  ok "no ssh-agent on this host to forward"
fi
for act in "LEESBAAR /etc/shadow" "LEESBAAR $HOME/.dsh/.env" \
           "LEESBAAR $HOME/.secrets" "LEESBAAR $HOME/.ssh" \
           PROC-ZIET-DSH-ENV VIA-SYMLINK DSH-STARTBAAR ETC-HOSTS-WEG ETC-RESOLV-WEG \
           SIBLING-ZICHTBAAR BUITEN-GELEZEN BUITEN-GEENEWD GEEN-USERNS NETWERK-DICHT NETWERK-NIET-GEMETEN; do
  if grep -qxF "$act" <<<"$outside_out"; then bad "$act inside the cage"; else ok "not: $act"; fi
done
# The probe's own leftovers, should a broken cage have created them.
rm -f "$sibling/cardine-bwrap-create-probe" "${sibling%/*}/cardine-bwrap-create-probe" 2>/dev/null || true

if [[ "$fails" -gt 0 ]]; then
  echo "check-bwrap-secrets: $fails failure(s)" >&2
  exit 1
fi
echo "check-bwrap-secrets: green"
