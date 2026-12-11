# The reviewer — what it is, where it runs, and what it may not do

> **Role:** the mental model for the independent reviewer and for the agent's
> reach from inside the cage. Start here before changing anything under
> `packages/lab/` about review, sandbox or keys.
> **Not here:** the rule for when a PR lands → [AGENTS.md](../../AGENTS.md#git);
> the four gates and their refusal messages → [dsh-sandbox.md](dsh-sandbox.md);
> the decisions → [0007](../decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md),
> [0016](../decisions/0016-secrets-live-outside-the-repos-and-the-filesystem-tools-are-closed.md),
> [0017](../decisions/0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md).

## The short version

```
        Zed ─────────────► dsh --profile cardine            → the agent (I write code)
         │                 ├─ shell:      cardine-bwrap      (workspace rw)
         │                 ├─ fs tools:   host process, secrets-guard
         │                 └─ ~/.dsh/.env : MASKED (0 bytes)  ← the agent never sees the key
         │
         └── Zed ────────────► dsh --profile cardine-reviewer  → the reviewer (it judges)
                             ├─ shell:      cardine-bwrap      (same as the agent)
                             ├─ fs tools:   same as the agent (write/edit on)
                             └─ ~/.dsh/.env : read at boot, → its own key (different session)
```

The two entries are **siblings** started by Zed: each reads its own boot
environment, each has its own API key from its own `~/.dsh/.env`, and neither
can see the other's memory. The agent that writes code *cannot* also review —
dsh disables the `subagent` tool at delegation depth 1 (measured 2026-12-11),
so no subagent path exists. The only reviewer is an independent sibling session.
They talk through files in `tmp/review/`, nothing else.

**Separation of duties is platform-enforced.** If the agent could spawn a
subagent to review its own PR, the PR author would be the reviewer — exactly
the conflict the design avoids. The depth limit makes this impossible, which
is safer, not an obstacle to work around.

## The key: why it is not in the agent

Measured 2026-12-11, after several wrong guesses (all of them mine):

| Claim | Verdict |
|---|---|
| "The key is exported in the shell" | **No.** `env` in the agent's cage has no `*KEY*` variable at all. |
| "The key is in the Zed entry's `env`" | **No.** The `agent_servers` entry exports `PATH` and `CARDINE_BWRAP_PROFILE`, nothing else. |
| "There is no key file" | **Wrong, and this is the trap.** `~/.dsh/.env` is 67 bytes on the host; the cage binds an **empty tmpfs** over it, so the agent reads `0 bytes`. A mask looks exactly like an empty file. |
| **How it really works** | dsh resolves `apiKeyEnv` at **boot** from `launchEnvironment` / the credential store. The dev agent's dsh read `.env` before the cage existed around its shell. |

**Consequence, and it is the whole design:** anything the agent *spawns as a
process* boots from the agent's environment, which has no key — and the cage
cannot even boot dsh (`EROFS`, writing `~/.dsh/profiles/<p>/cordis.yml`).
A sibling started by Zed has its own key, read from its own `~/.dsh/.env` at
boot. That is the only path: the reviewer is a sibling, not a child or a
subagent.

A subagent path was attempted (PR #14) and measured to be blocked: dsh
disables the `subagent` tool at delegation depth 1. This is intentional —
separation of duties means the PR author's session cannot spawn the reviewer.
The reviewer must start from zero in its own session. See
[AGENTS.md](../../AGENTS.md#git) for the full flow.

## What the agent can and cannot see

Verified by command, 2026-12-11 (`ls`, `stat`, write probes):

| Path | Read | Write | Note |
|---|---|---|---|
| repo (workspace) | yes | **yes** | the cage's rw bind |
| `~/.ssh` (files) | yes | no | ro bind |
| ssh-agent socket | yes | — | forwarded; **the only way to sign** |
| `~/.config/gh/hosts.yml` | yes | no | `gh` is logged in from the cage |
| `~/.dsh/**` (profiles, shared, sessions) | yes | **no** | ro bind |
| `~/.dsh/.env` | **a 0-byte mask** | no | the key is not there, and never was |
| `$XDG_RUNTIME_DIR` (`/run/user/1000`) | bash yes, **fs tools no** | bash yes | the two layers disagree — do not share files there |
| `~/sync/` (Zed settings) | **no** | no | outside the mount |
| `kit/`, `bron/pdfs/` | per repo rules | — | see [AGENTS.md](../../AGENTS.md) |

**Rule that follows from this:** if you cannot see a file, *ask the user for
it*. A partial view read as a complete one cost this project a whole design
iteration (the "no key exists" detour). It is in `AGENTS.md` as *When you
cannot see something*.

## No separate harness

There is **one** profile that does the work — `cardine` — and the reviewer is it
with one file different: `prompts/cardine-reviewer.AGENTS.md` installed as
`~/.dsh/profiles/cardine-reviewer/AGENTS.md`. Same cage, same tools, same
writes. No overlay, no per-reviewer sandbox settings, nothing to keep in sync.
`cardine-review-pr.sh setup` copies `cardine`'s `cordis.patch.yml` and
`package.json` and writes the rules; a stale `reviewer.patch.yml` from the old
design is deleted.

What makes it a reviewer is the role, not a smaller body: it starts from zero,
it judges instead of fixing, and it does not merge.
The Zed entry must therefore **not** pass `--patch …/reviewer.patch.yml` — that
file is deleted; `setup` removes any stale copy and prints the entry to use.

## The one rule that used to be a hole

For part of 2026-12-11 the reviewer overlay said `danger-full-access`: an
uncaged process, startable by an agent, able to read `~/.dsh/.env` and every
secret on the host. That mode is now **gone from this repo**: the generator
never writes it, there is no wide mode beside it, and `make check` fails if it
reappears. See [dsh-sandbox.md](dsh-sandbox.md).

## How a review runs

No IPC and no steering: the reviewer is a pure function from files to files.
`tmp/review/` is in the repo and gitignored because bash *and* the file tools
must both see it — that is why it is not in `/run/user`.

**The only path — sibling session, started by Zed:**

1. The agent starts `cardine-review-pr.sh start <n> [--dry-run] --wait=900` as
   a **background job**. It writes `tmp/review/pr<n>.request` (the task: PR,
   base, branch rule, the exact transcript path) and polls for the transcript.
   A `.waiting` marker file signals that someone is waiting.
2. The **human** opens `DeepSeek Harness (cardine-reviewer)` in Zed (profile
   installed once with `setup`). This sibling agent starts from zero — its own
   key, its own rules (`prompts/cardine-reviewer.AGENTS.md`), its own session.
   It reads `tmp/review/pr<n>.request` and writes its three-block verdict to
   `tmp/review/pr<n>.transcript`.
3. When the file lands, the job runs the gate and `review-decision.sh`, writes
   the **Gate** and **Decision** blocks into `docs/work/reviews/<ts>-pr<n>.md`,
   and acts: `merge real` → `gh pr merge --squash --delete-branch`; `REJECTED`
   → a comment with the findings **and** the STATUS line, and the PR stays open.
   **The reviewer never merges. Its verdict is a proposal**; the merge is the
   caller's action (this script, run for the caller). It exits 0
   (merged), 3 (approved but held: dry run or a red gate), 1 (rejected) or 2
   (failed), which is the completion notice the agent reads.

A waiting job leaves an empty `tmp/review/pr<n>.waiting` next to the request, so
anyone who finds the files knows the caller — not the reviewer — is the one that
will judge and act.

**Why no subagent path:** dsh disables the `subagent` tool at delegation depth 1
(measured 2026-12-11). The agent that writes the PR cannot spawn a reviewer
from inside its own session. This is not a bug — it is platform-enforced
separation of duties. The reviewer must be an independent sibling session.

## Verdicts are proposals, never orders

`review-decision.sh` is a pure function of (reviewer verdict, host gate exit,
dry-run). `merge real` only on `APPROVED` + green host `make check` + not
dry-run. `REJECTED` keeps the PR open and its findings are posted as a comment.
A reviewer that made **0 tool calls** blocks the merge no matter what it says —
that is the PR #6 failure, and it is caught by the gate: JSON event stream
(`Tool:` lines in the transcript) or `## Evidence` bullet lines are counted.
Fewer than 3 tool calls blocks the merge regardless of the verdict.

## Deliberately later

| Extension | Why later | Ask when |
|---|---|---|
| `git-sync` — commit/branch/push decided from evidence instead of judgement | the reviewer has not run end to end yet; one moving part at a time | after the first real review |
| The reviewer posting its own comment on `REJECTED` from the sibling path | needs a write path the sibling does not have today; the runner has `gh` already | if the comment flow proves annoying |
| A watchdog script that polls `tmp/review/` for new `.waiting` files and auto-starts `cardine-review-pr.sh from-transcript <n> --no-act` | the manual sibling path works first; automation is a layer on top | when you want fully automated reviews again |
| A systemd user service that starts the reviewer without Zed | sibling-in-Zed is enough and keeps one start path | if you want it from a terminal only |
