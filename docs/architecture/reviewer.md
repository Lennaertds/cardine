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
┌────────────────────────────────────────────────────────────┐
│  Host                                                       │
│  ~/.dsh/.env ──► llm-gateway-daemon (systemd user service) │
│                   │ reads key at startup, never exposes it  │
│                   │ listens on ~/.dsh/run/llm-gateway.sock  │
│                   └── accepts prompts, returns text          │
│                                                            │
│         Zed ───► dsh --profile cardine    → the agent      │
│          │      ├─ shell: cardine-bwrap (rw workspace)      │
│          │      ├─ fs tools: host process, secrets-guard    │
│          │      ├─ ~/.dsh/.env: MASKED (0 bytes)           │
│          │      └─ llm-gateway.sock: --ro-bind (capability)│
│          │                                                  │
│          └── Zed ─► dsh --profile cardine-reviewer → sibling│
│                     ├─ same cage, same tools                │
│                     └─ reads its own ~/.dsh/.env at boot    │
└────────────────────────────────────────────────────────────┘
```

The agent never sees the API key. Two paths get a review done:

| Path | How the transcript is written | Key location |
|------|------------------------------|--------------|
| **Automated** (LLM gateway) | `cardine-review-pr.sh auto <n>` → calls `llm-gateway-daemon` via Unix socket | Host daemon, never enters cage |
| **Manual** (sibling) | `cardine-review-pr.sh start <n>` → human opens `cardine-reviewer` in Zed | Sibling's own dsh boot |

The first live automated reviews merged [#15](https://github.com/Lennaertds/cardine/pull/15) and [#16](https://github.com/Lennaertds/cardine/pull/16).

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
never writes it, and `make check` fails if it reappears. Wide mode is
removed ([0021](../decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)).
See [dsh-sandbox.md](dsh-sandbox.md).

## How a review runs

No IPC and no steering: the reviewer is a pure function from files to files.
`tmp/review/` is in the repo because bash *and* the read tool must both see it.

Two paths, same protocol: request → transcript → gate → decide → act.

### Path A: Automated (LLM gateway) — `cardine-review-pr.sh auto <n>`

Requires the LLM gateway daemon to be running on the host. Install it once,
outside the cage: `bash packages/lab/llm-gateway-daemon --install`, then
`systemctl --user enable --now llm-gateway-daemon`. The agent calls the model
via a Unix socket — the key stays in the daemon, never enters the cage.

The daemon accepts a prompt only when it contains `PR number:`, `Base branch:`
and `## PR diff`. It refuses known secret shapes, and it allows at most 8
successful calls per hour. The socket is mode `0600`. In auto mode a clean
`REJECTED` exits 0 from the gate; a broken transcript or a red `make check`
still exits 1.

1. The agent runs `cardine-review-pr.sh auto <n> [--dry-run]`.
2. The script reads the PR diff (`gh pr diff <n>`) and writes
   `tmp/review/pr<n>.request` once. That file is the prompt. `make check` is
   not in it.
3. It sends the prompt to `$CARDINE_LLM_SOCKET` via `curl --unix-socket`.
4. The daemon calls the DeepInfra API with urllib and the key, and returns the
   model response. The key stays on the host.
5. The script writes the response to `tmp/review/pr<n>.transcript`.
6. The gate runs with `--mode auto` — validates transcript structure instead of
   counting tool calls. Host `make check` still runs.
7. `review-decision.sh` decides. On `merge real`: `gh pr merge
   --squash --delete-branch`. On `REJECTED`: post findings as a comment.
8. Cleanup: `git checkout main`, pull, branch -d, fetch --prune.

### Path B: Manual (sibling) — `cardine-review-pr.sh start <n>`

The original path, for when the daemon is not running or a human review is wanted.

1. `cardine-review-pr.sh start <n> [--dry-run]` writes the request file and
   polls for the transcript (`CARDINE_REVIEW_TIMEOUT` seconds, default 900).
2. The human opens `DeepSeek Harness (cardine-reviewer)` in Zed. The sibling
   reads `tmp/review/pr<n>.request` and writes its verdict to
   `tmp/review/pr<n>.transcript`.
3. When the file lands, `start` runs the gate (`cardine-review-gate.sh` with
   tool-call counting) and `review-decision.sh`, writes **Gate** and **Decision**
   blocks into `tmp/review/pr<n>.run.md` (not committed), and acts.
4–8. Same gate, decision, merge, cleanup as path A.

### Common to both paths

- Exit codes: 0 merged, 3 approved but held (dry run or red gate), 1 rejected,
  2 failed.
- Verdicts are proposals, never orders — see below.
- `cardine-review-pr.sh <n>` (no verb) is the one-shot path for a shell that can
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
| `git-sync` — commit/branch/push decided from evidence instead of judgement | review now merges on its own; deciding a commit from evidence is a separate rule | when the per-chat commit question should go |
| The reviewer posting its own comment on `REJECTED` from the sibling path | needs a write path the sibling does not have today; the runner has `gh` already | if the comment flow proves annoying |
| A systemd user service that starts the reviewer without Zed | sibling-in-Zed is enough and keeps one start path | if you want it from a terminal only |
| Several gateway instances, one per model | one model is enough for reviews; the sibling path covers the rest | if the agent must call different models from inside the cage |
| A token on the gateway socket | the socket is mode `0600` and owned by the user | if the socket is shared across users |
| Gateway metrics | `journalctl` covers crashes | after the first month of automated reviews |
| Streaming responses | the agent writes the transcript after the full response | if the API adds streaming-only models |
