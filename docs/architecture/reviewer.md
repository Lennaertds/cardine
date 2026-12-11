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
         └────────────────► dsh --profile cardine-reviewer   → the reviewer (it judges)
                           ├─ shell:      cardine-bwrap      (same as the agent)
                           ├─ fs tools:   read only (write/edit/applyPatch off)
                           └─ ~/.dsh/.env : read at boot, but ~/.dsh is ro + masked in its cage
```

Both are **siblings**: Zed starts each one, each reads its own boot environment,
neither can see the other's memory, and **neither ever holds the API key as a
value it can print**. They talk through files in `tmp/review/`, nothing else.

## The key: why it is not in the agent

Measured 2026-12-11, after several wrong guesses (all of them mine):

| Claim | Verdict |
|---|---|
| "The key is exported in the shell" | **No.** `env` in the agent's cage has no `*KEY*` variable at all. |
| "The key is in the Zed entry's `env`" | **No.** The `agent_servers` entry exports `PATH` and `CARDINE_BWRAP_PROFILE`, nothing else. |
| "There is no key file" | **Wrong, and this is the trap.** `~/.dsh/.env` is 67 bytes on the host; the cage binds an **empty tmpfs** over it, so the agent reads `0 bytes`. A mask looks exactly like an empty file. |
| **How it really works** | dsh resolves `apiKeyEnv` at **boot** from `launchEnvironment` / the credential store. The dev agent's dsh read `.env` before the cage existed around its shell. |

**Consequence, and it is the whole design:** anything the agent *spawns* boots
from the agent's environment, which has no key. A child can never be the
reviewer. A sibling started by Zed can, because Zed's start is the thing that
has the file.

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

## The reviewer must stay in the cage

**Non-negotiable.** For part of 2026-12-11 the reviewer overlay was
`danger-full-access`: an uncaged process, spawnable by an agent, able to read
`~/.dsh/.env` and every secret on the host. The user's reaction was correct and
final. Reason it survived that long: it was written when the cage could not run
`gh` or `make`, and nobody re-checked the reason after PR #7 fixed the cage.

The reviewer is **not** a smaller body: the user's rule is that it is a normal
agent, same tools and same writes. What is removed is only the one thing that
is never acceptable — leaving the cage
(`packages/lab/prompts/pr-reviewer-profile.patch.yml`):

| Setting | Value | Why |
|---|---|---|
| `sandbox.runnerCommand` | `cardine-bwrap` | same cage as the agent |
| `CARDINE_BWRAP_PROFILE` | `cardine` | the same surface the dev agent has |
| `tool-fs` write/edit/applyPatch | `true` | same tools as the dev agent |

Two guards, so this cannot regress silently:
`cardine-review-pr.sh` refuses to run if the installed overlay says
`danger-full-access` or names no cage (`check_reviewer_cage`).
`make sandbox-check` proves the dev cage still writes and still has its socket.

## How a review runs (the sibling protocol)

No IPC and no steering: the reviewer is a pure function from files to files.

1. **Start and wait, one command:** `cardine-review-pr.sh start <n> [--dry-run]`
   → writes `tmp/review/pr<n>.request` (gitignored; readable by bash *and* the
   read tool — that is why it is in the repo and not in `/run/user`), then
   polls for the answer (`cardine-review-pr.sh wait <n>` alone re-waits;
   `CARDINE_REVIEW_TIMEOUT` seconds, default 900).
2. In Zed, the `DeepSeek Harness (cardine-reviewer)` agent reads that file,
   reviews the PR, and writes its whole answer to `tmp/review/pr<n>.transcript`.
3. When the file appears, `start` runs the gate and writes a **Gate** and a
   **Decision** block into `docs/work/reviews/<ts>-pr<n>.md`. It judges; it
   does not merge. (`from-transcript <n>` is the same step on its own.)

`cardine-review-pr.sh <n>` (no verb) is the one-shot path for a shell that can
write `~/.dsh` (your terminal). It cannot run from the agent's cage: the dsh
boot writes `cordis.yml` into the profile dir.

## Verdicts are proposals, never orders

`review-decision.sh` is a pure function of (reviewer verdict, host gate exit,
dry-run). `merge real` only on `APPROVED` + green host `make check` + not
dry-run. `REJECTED` keeps the PR open and its findings are posted as a comment.
A reviewer that made **0 tool calls** blocks the merge no matter what it says —
that is the PR #6 failure, and it is now caught automatically (tested with a
stub transcript: `make check` green, merge still blocked).

## Deliberately later

| Extension | Why later | Ask when |
|---|---|---|
| `git-sync` — commit/branch/push decided from evidence instead of judgement | the reviewer has not run end to end yet; one moving part at a time | after the first real review |
| The reviewer posting its own comment on `REJECTED` from the sibling path | needs a write path the sibling does not have today; the runner has `gh` already | if the comment flow proves annoying |
| A systemd user service that starts the reviewer without Zed | sibling-in-Zed is enough and keeps one start path | if you want it from a terminal only |
