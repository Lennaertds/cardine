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
         ├── the automated path (a normal agent call, no process spawned):
         │   cardine-review-pr.sh review <n>      background job: request + wait + judge + merge
         │        └── subagent(prompt: "Read tmp/review/pr<n>.request …") — a model session
         │            of this agent, its task is the request, its answer is the transcript
         │
         └── the terminal path (host only; needs a writable ~/.dsh to boot dsh):
             dsh --profile cardine-reviewer       → the reviewer (it judges)
                           ├─ shell:      cardine-bwrap      (same as the agent)
                           ├─ fs tools:   same as the agent (write/edit on)
                           └─ ~/.dsh/.env : read at boot, but ~/.dsh is ro + masked in its cage
```

The terminal path is two **siblings** started by Zed: each reads its own boot
environment and neither can see the other's memory. The automated path has no
second process at all: the reviewer is a subagent of the agent that asks. In all
three, **nobody ever holds the API key as a value it can print**, and they talk
through files in `tmp/review/`, nothing else.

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
A **subagent** is different: it is a model session inside the running agent, not
a process, so it needs no key. That is the automated path. A sibling started by
Zed is the terminal path, where the host has the key.

What a subagent does **not** have is its own rules. dsh starts it as this
session's profile with a prompt; there is no installed `AGENTS.md` for it and
nothing about the reviewer boot is automatic. Its role comes from the task it is
handed, which is `tmp/review/pr<n>.request` — and that file is `prompts/
pr-reviewer.md` plus the PR (the same text the terminal path gets) — and from
the instruction to write its answer to the transcript. A subagent started
without that file is a second author, not a reviewer; that is why the prompt is
the file, not the chat.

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
never writes it, wide mode uses `workspace-write` + `CARDINE_BWRAP_WIDE=1`, and
`make check` fails if it reappears. See [dsh-sandbox.md](dsh-sandbox.md).

## How a review runs

No IPC and no steering: the reviewer is a pure function from files to files.
`tmp/review/` is in the repo and gitignored because bash *and* the file tools
must both see it — that is why it is not in `/run/user`.

**The automated path — what an agent does, with no human step:**

1. The agent starts `cardine-review-pr.sh review <n> [--dry-run]` as a
   **background job**. It writes `tmp/review/pr<n>.request` (the task: PR,
   base, branch rule, the exact transcript path) and polls for the answer
   (`--wait=<secs>`, default 900). On start the transcript is empty, and its
   one command finds the task: *hand the request file to a reviewer subagent,
   which writes its whole answer to the transcript*.
2. The agent delegates with `subagent(prompt: "Read tmp/review/pr<n>.request and
   do exactly what it says. Write your entire answer to
   tmp/review/pr<n>.transcript.")`. The subagent is a separate agent in its own
   context. Its input is the request file — `prompts/pr-reviewer.md` plus the
   PR number, base and transcript path; that text is the reviewer's rulebook,
   exactly as for the terminal path. It reads the diff, checks evidence, and
   writes the file. The task carries no author's framing; what the subagent
   inherits of the conversation it must not use as evidence.
3. When the file lands, the job runs the gate and `review-decision.sh`, writes
   the **Gate** and **Decision** blocks into `docs/work/reviews/<ts>-pr<n>.md`,
   and acts: `merge real` → `gh pr merge --squash --delete-branch`; `REJECTED`
   → a comment with the findings **and** the STATUS line, and the PR stays open.
   **The reviewer never merges. Its verdict is a proposal**; the merge is the
   caller's action (this script, run for the caller). It exits 0
   (merged), 3 (approved but held: dry run or a red gate), 1 (rejected) or 2
   (failed), which is the completion notice the agent reads.

**The terminal path — when no PR-thread is open or you want a second pair of
eyes:** `cardine-review-pr.sh start <n> [--dry-run]` (request + `wait <n>`, then
judge) in Zed's `DeepSeek Harness (cardine-reviewer)` agent, which reads the
request file itself. `cardine-review-pr.sh <n>` boots dsh inline; that needs a
writable `~/.dsh`, so it is for the host terminal only — the cage gets `EROFS`.

A waiting job leaves an empty `tmp/review/pr<n>.waiting` next to the request, so
anyone who finds the files knows the caller — not the reviewer — is the one that
will judge and act.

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
