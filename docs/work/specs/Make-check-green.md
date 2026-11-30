# Spec — give the in-cage agent a read/write bash tool + a working /dev/null, so `make check` runs from the cage

> **Role:** make an agent that runs inside the `cardine-bwrap` cage able to `read` and `write` `~/Documents`, `~/.local` and `~/go`, and give it a working `/dev/null`, so it can execute `make check` on its own. The check scripts are fine — your terminal proves `make check: green`. The blocker is the **bash tool's write surface**, not the scripts.
> **Not here:** the mental model of the layers (`docs/architecture/dsh-sandbox.md`), the probe-`/dev/null` hardening of the check scripts (do not need it), and the agent "loop" problem.

---

## Goal (what the user asked)

An agent like me, already inside `cardine-bwrap` (the secret masks are mounted), must from its **bash tool** be able to:

```bash
touch ~/Documents/…/.wtest && rm …/  # ~/Documents writable
touch ~/.local/.wtest && rm …        # ~/.local writable
touch ~/go/.wtest && rm …            # ~/go go writable
echo x >/dev/null                    # /dev/null writable (real host node)
make check                           # green, from the agent shell
```

Right now all four fail from an agent bash tool: `~/Documents`, `~/.local`, `~/go`, `/tmp` report `Read-only file system` and `/dev/null` rejects writes — **even though the cage is active**.

---

## Proof this is the cage's write surface, not the scripts (measured 2026-11-30)

From an agent shell:

```
grep -c bwrap /proc/self/mountinfo        → 2            (a bwrap layer is present)
grep mask /proc/self/mountinfo            → /cardine-bwrap/mask.* mounted on
                                               ~/.dsh/.env and ~/.config/gh/hosts.yml
                                               ⇒ cardine-bwrap (the runner) IS active
awk '{print $5,$4,$6}' /proc/self/mountinfo | grep home
  /home                    /@home              ro     ← whole home ro
  /home/ventje/.dsh        …                   ro
  /home/ventje/.config     …                   ro
  /home/ventje/.gitconfig  …                   ro
  /home/ventje/.dsh/.env           /cardine-bwrap/mask…/empty  ro   (secret mask)
  /home/ventje/.config/gh/hosts.yml /cardine-bwrap/mask…/empty  ro   (secret mask)
  (no rw --bind entry for ~/Documents OR ~/.local OR ~/go anywhere)
/tmp                                             ro
```

Observations that pin the cause:

1. **The cardine ro surface and the two secret masks are applied** (`.dsh`, `.config`, `.gitconfig`, `.dsh/.env`, `gh/hosts.yml`) — so `CARDINE_BWRAP_PROFILE=cardine` and the runner are active.
2. **The agent bash process runs as uid 65534 (the unmapped overflow uid)** — `cat /proc/$$/status` → `Uid: 65534 65534 65534 65534`. This is the signature of a nested user namespace where the real uid is not mapped.
3. **`/home` is a btrfs subvolume mounted read-only** — `findmnt --target ~/Documents/.../cardine` → `/home  private,slave ro,subvol=/@home`. The profile's intended rw binds for `~/Documents`, `~/.local`, `~/go` are **entirely absent** from the mount table; only the ro surfaces (`.dsh`, `.config`, `.gitconfig`) and the two masks are mounted.
4. `/tmp` is `ro` (line 116–120 of `cardine-bwrap` requires a writable `/tmp` to even start).
5. A **nested** `cardine-bwrap -- …` from inside this shell fails immediately (`line 109: /dev/null: Permission denied`, then the Dutch error that translates to "no writable map for the shared /tmp"). So *even cardine-bwrap itself cannot build a writable cage from inside this shell* — the outer layer has already made `/home` and `/tmp` read-only.
6. The agent's **file tools** (`write`/`edit`) CAN write the workspace; only the **bash tool** cannot.

Conclusion: the runner is active but the **bash tool runs as the overflow uid inside a read-only `/home` namespace** — the cardine `rw` binds are never applied for it, `/tmp` is ro, `/dev/null` is a `nobody` node. The agent's file tools write at real uid in the host process; only the bash route is capped. This is the harness's own containment over the bash tool (same class as 2026-11-29's "tool-sandbox, not the cardine cage"), and it is a host/launch property — the repo and the cage logic are not at fault.

---

## Why no repo change fixes this

- The check scripts are already correct (your `make check` is green).
- `cardine-bwrap` already contains the right rw binds (`.local`, `go`, `~/Documents` when present — lines 358–377) and the `/dev/null` host rebind (`--dev-bind-try /dev/null /dev/zero /dev/full /dev/random /dev/urandom /dev/tty`, lines 184–185). Those work in *your* terminal, proving the script logic is right.
- The failure happens **before** cardine-bwrap's rw binds can matter: an outer read-only layer under the agent's bash tool has already locked `/home` and `/tmp` ro. Editing scripts or reinstalling cardine-lab does not and cannot remove that outer layer.

---

## The fix (host side — cannot be done from inside the cage)

The agent's **bash tool** must run through the `cardine-bwrap` runnner **without** an extra read-only overlay being applied on top. Concretely, in the DSH/Zed setup that launches the agent, ensure:

1. **The bash tool is routed through the `runnerCommand`** (`packages/lab/cardine-bwrap`) and the profile is the cardine profile (`~/.dsh/profiles/cardine/cordis.patch.yml`, env `CARDINE_BWRAP_PROFILE=cardine`). Your terminal already does this and is green.
2. **The agent bash process must run at a mapped uid with the rw binds applied.** In a working agent run, `/proc/self/mountinfo` shows `~/Documents`, `~/.local`, `~/go` bound rw on top of `/home`, and `cat /proc/$$/status` shows the real uid (1000), not `Uid: 65534`. A read-only agent is the exact opposite: `/home` (`subvol=/@home`) mounted `ro`, no rw bind for the write surface, process uid 65534. That state is produced by the harness nesting a user namespace over the runner and mounting the workspace read-only — i.e. the bash route is being sandboxed a second time on top of the cage. The fix is launch-side: the agent's bash tool must get the cardine cage rw binds at a mapped uid and must **not** be additionally wrapped in a read-only `workspace-write` bash sandbox. Keep `tool-fs write/edit` for the *file* tools (which already work); the *shell* must be bounded only by the cage.
3. **Verify from a real agent session, not from a terminal**: after changing the wiring, open a fresh agent under `(cardine)` and, from its own bash tool, run the goal probes below plus the two identity checks. `touch` in `~/Documents`/`~/.local`/`~/go` must succeed, `echo x >/dev/null` must succeed, uid must be 1000, and the mount table must show the rw binds.

### Exact checks to hand me / run from a fresh agent shell

```bash
# Inside a real (cardine) agent session – all four must succeed:
touch "${HOME}/Documents/Student_Zelfstandige/Cardine/cardine/.wtest" && rm "${HOME}/Documents/Student_Zelfstandige/Cardine/cardine/.wtest"
touch "${HOME}/.local/.wtest" && rm "${HOME}/.local/.wtest"
touch "${HOME}/go/.wtest" && rm "${HOME}/go/.wtest"
echo x >/dev/null && echo DEVNULL-OK
# Identity + mount proof that the rw binds are applied:
cat /proc/$$/status | grep -E '^Uid:'                # must be 1000 1000 1000 1000, NOT 65534
findmnt --target "${HOME}/Documents"                   # must NOT be a ro /home/…@ subvolume
findmnt --target "${HOME}/.local" ; findmnt --target "${HOME}/go"
```

If these pass in that agent, the cage is correct and `make check` runs there. If they fail, the agent bash tool is running at the overflow uid under a read-only `/home` — send me `cat /proc/$$/status | grep Uid` and `awk '$4 ~ /home|tmp/ {print $5,$3,$4}' /proc/self/mountinfo` from that shell so the launch wiring can be fixed.


The precise change (host/launch side)
The offending mount comes from DSH’s bwrapProfileArgs injection, which is not toggleable by any existing config key on dsh-sandbox-local (its config only has runnerCommand, runnerFailureSignatures, probeTimeoutMs). So there is no in-cordis.patch.yml flag that makes DSH skip --ro-bind / / while still running cardine-bwrap. And danger-full-access won’t help either: dsh-bash-sandbox line 68 makes danger-full-access call super.execute() directly, bypassing runnerCommand, so cardine-bwrap wouldn’t run at all.
Therefore the fix must happen in the launch composition for the (cardine) agent: the cardine-bwrap shell must run with the cage as the only boundary — i.e. without dsh-sandbox-local layering bwrapProfileArgs on top of the runnerCommand. Concretely, on the host where the DSH/Zed server starts the (cardine) session:
Stop composing dsh-bash-sandbox’s workspace-write confine path over the cardine runner for the shell tool. The shell’s write boundary must be cardine-bwrap’s own mounts, not DSH’s --ro-bind / / + workspaceRoot.
Keep the file tools (tool-fs write/edit) on workspace-write — those don’t go through bwrap and already work.
The exact knob is in your DSH profile/launch config for (cardine), so it cannot be done from inside the cage. If you tell me how the composer wires the bash/sandbox/sandbox-policy tools for that profile (or where the config file with that wiring lives), I can give you the exact lines to change. Otherwise the target is: the sandbox/sandbox-policy block that currently produces ...runnerCommand ++ bwrapProfileArgs, made so the runner argv is just cardine-bwrap … with no injected --ro-bind / /.


---

## Not affected / do not change

- `check-secrets.sh`, `check-links.sh`, `check-sandbox.sh`, `check-bwrap-secrets.sh` — green as-is in your terminal, no edits needed.
- `check-bwrap-wide.sh` — now made nested-bwrap tolerant (2026-12): it anchors the "really inside bwrap" proof on the layer count strictly **increasing** (`baseline → baseline+1`) instead of a literal `RUNTIME 1`, so it stays green both in a bare terminal (0 → 1) and from an agent shell already inside the cage (e.g. 3 → 4). A cage that fails to start still fails the gate (count unchanged).
- `cardine-bwrap`'s rw binds and `/dev/null` rebind — correct; they only need the outer overlay gone to take effect.
- The secret masks, the ro `.dsh/.config/.gitconfig`, and the cage's other properties are exactly right.

---

## The other problem — the agent that loops

Separate, not a repo bug. A previous transcript (now removed from this file) was a model pairing a partly-wrong diagnosis with an output loop (~80 "I'm going to emit a tool call" narrations, no call). Fixes: never write reasoning transcripts into `docs/work/specs/` (forbidden by AGENTS.md); present analysis in the chat instead of one huge `write`; use small apply_patch/edit hunks; give the model a hard rule that if it cannot emit the next call it writes the answer to the user and never repeats itself.

---

## Deliberately later
| Extension | Why later | Ask when |
|---|---|---|
| Add a self-check that warns when the agent bash shell has no writable workspace | this is a host/harness property, not measurable from a healthy terminal | agents repeatedly report read-only workspaces |
| Harden `check-dsh-schema.sh` / `check-secrets-repo.sh` (outside plain `make check`) | not part of `make check` | you run `make check-full` and it goes false-red |
| A shared `lib/sink.sh` for the check scripts | not needed until the check scripts are changed | a fifth script needs it |
