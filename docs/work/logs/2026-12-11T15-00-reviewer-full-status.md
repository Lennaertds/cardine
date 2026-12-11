# Full status — the reviewer architecture, measured 2026-12-11

> **Role:** a deep-read of every file under `packages/lab/`, `docs/architecture/reviewer.md`,
> `docs/work/specs/reviewer-sibling.md` and the PR #14 review transcript, written because the
> automated-review design has a fundamental constraint nobody noticed until now.
> **Not here:** the fix — that is a separate conversation.

## What exists (read, not skimmed)

| Piece | File | Lines | Notes |
|-------|------|-------|-------|
| Reviewer prompt | `packages/lab/prompts/pr-reviewer.md` | 108 | The full task definition — evidence rules, output shape, never-merge |
| Reviewer profile rules | `packages/lab/prompts/cardine-reviewer.AGENTS.md` | 55 | Installed as `~/.dsh/profiles/cardine-reviewer/AGENTS.md` |
| Main script | `packages/lab/cardine-review-pr.sh` | 493 | `setup`, `start`, `wait`, `review`, `from-transcript`, inline `<n>` |
| Gate script | `packages/lab/cardine-review-gate.sh` | 119 | Tool-call counting + host `make check` |
| Decision function | `packages/lab/review-decision.sh` | 48 | Pure function: `(verdict, gate, dry) → action line` |
| Architecture doc | `docs/architecture/reviewer.md` | 165 | Mental model, key facts, no-separate-harness design |
| Spec / hand-off | `docs/work/specs/reviewer-sibling.md` | 101 | Measured mistakes, open items |
| DSH sandbox model | `docs/architecture/dsh-sandbox.md` | 139 | Four layers, cage facts, banned modes |
| Agent environment | `docs/architecture/agent-environment.md` | 121 | Three places tools run, mask facts, vocabulary |
| PR #14 review | `docs/work/reviews/2026-12-11T13-34-16Z-pr14.md` | 190 | 5 findings, evidence from commands, REJECTED verdict |

## The protocol — files, not IPC

```
tmp/review/pr<n>.request     → build_task output (prompt + PR info + transcript path)
tmp/review/pr<n>.transcript  → the reviewer's three-block answer
tmp/review/pr<n>.waiting     → present while the caller polls
```

`tmp/` is in the repo (gitignored) so BOTH bash (inside the cage) and `read` (the dsh host
process) see it. That is deliberate: measured 2026-12-11, `$XDG_RUNTIME_DIR` was writable by bash
but invisible to `read`.

## Two paths to run

**Automated path** (AGENTS.md §Independent review):
1. Agent starts `cardine-review-pr.sh review <n> --wait=900` as a background job.
2. Script writes request file, polls for transcript.
3. Agent delegates: `subagent(prompt="Read tmp/review/pr<n>.request…")`
4. Subagent writes transcript.
5. Script gates, decides, merges or comments.

**Terminal path**:
1. `cardine-review-pr.sh start <n>` writes the request and waits.
2. The user threads on `DeepSeek Harness (cardine-reviewer)` in Zed.
3. That sibling reads the request and writes the transcript.
4. The same script gates, decides, merges or comments.

## The fundamental constraint nobody noticed before PR #14

The automated path relies on `subagent` at **delegation depth 1** (the agent is already at depth 0
from the user, so the first `subagent` call is depth 1). PR #14's reviewer measured:

> "Delegation depth for subagent: current 1, maximum 1, remaining levels 0"

Meaning: **dsh hard-disables the subagent tool at depth 1**. The automated path as documented
cannot run a subagent. The user confirmed this is intentional — one chat should not be able to
write code AND review AND merge, because that concentrates too much power in one session.

This is not a bug. It is a platform-enforced **separation of duties**, and the code never
accounted for it. The whole automated-path design (background job → subagent → transcript) was
built on the assumption that `subagent` works at any depth.

## What the PR #14 review found — 5 defects

1. **`grep -c` kills the gate on every APPROVED** (`cardine-review-gate.sh:53`). Under
   `set -euo pipefail`, `grep -c` exits 1 when it matches nothing, so the entire script aborts
   the moment it tries to count tool calls on an APPROVED transcript. Only REJECTED transcripts
   survived because they matched the grep pattern.

2. **Evidence-bullet counting replaced real tool-call counting** (same line). The gate now counts
   the reviewer's own `## Evidence` bullet lines as tool calls. A transcript that says APPROVED
   and lists 3 fake evidence lines without running any commands passes the gate as
   "Auto-merge allowed: yes". The PR #6 guarantee (0 tool calls → block) is gone.

3. **`from-transcript` merges without a real Decision block** (`cardine-review-pr.sh`).
   `cmd_from_transcript` runs `gh pr merge` inside the case arm for `merge real`. The Decision
   block is appended as text *after* the decision is already made. Nothing checks that the line
   was produced by `review-decision.sh` — the shell just parses `"$line"` and acts.

4. **Subagent never sees its own rules** (`AGENTS.md` + `cardine-review-pr.sh`). The `review`
   path puts the task in the request file, but the subagent's prompt is the *description* string
   "Read tmp/review/pr14.request…". The subagent would have to read the file to see
   `pr-reviewer.md`, which relies on it following the instruction — the instruction is not the
   rules.

5. **The subagent inherits the parent's conversation** (platform, not code). The automated path
   was chosen specifically so the reviewer "starts from zero", but a subagent inherits the turns
   of the calling session. The reviewer prompt warns against this ("never answer with what the
   conversation suggests"), but the mechanism it guards against is exactly how the automated path
   works.

## The key facts that cost this project three wrong designs

Measured 2026-12-11, verified by command:

| Claim | Verdict |
|-------|---------|
| "The key is exported in the shell" | **No.** `env` in the cage has no `*KEY*` variable. |
| "The key is in the Zed entry's env" | **No.** Only `PATH` and `CARDINE_BWRAP_PROFILE`. |
| "There is no key file" | **Wrong.** `~/.dsh/.env` is 67 bytes on host; the cage binds an empty tmpfs over it. A mask and an empty file look identical. |
| "A child process can have the key" | **No.** dsh resolves `apiKeyEnv` at boot from `launchEnvironment`. The cage cannot even boot dsh (`EROFS` on profile dir). |
| "`$XDG_RUNTIME_DIR` is visible to file tools" | **No.** Bash writes it, `read` cannot see it. |
| "`danger-full-access` gives more access" | **No.** It **skips the runner** entirely — no cage at all. Was live for the reviewer once. |

The key conclusion: a **sibling** (Zed-started) has the key. A **child** (anything the agent
spawns) does not. A **subagent** is a model session inside the running agent — it needs no key
but inherits the parent's context and is subject to the depth limit.

## What is not broken

- **The protocol** (files in `tmp/review/`): both layers see it, it works.
- **The decision function** (`review-decision.sh`): pure, testable, correct.
- **The terminal path profile**: `setup` copies cardine config + its own AGENTS.md. Same cage,
  same tools, same writes. Verified byte-identical config.
- **The reviewer prompt** (`pr-reviewer.md`): comprehensive evidence rules, clean output shape.
- **The reviewer's own AGENTS.md** (`cardine-reviewer.AGENTS.md`): focused, prevents the
  summarizer mistake from PR #6.
- **The cage itself**: `make check` is green, secrets are masked, no `danger-full-access`.

## Documentation quality — reassessment

The docs are actually good at **what** and **why**:

- `reviewer.md` — clear mental model, key measurements, design rationale, deliberately-later
  table.
- `reviewer-sibling.md` — honest about mistakes, detailed open items, concrete next steps.
- `dsh-sandbox.md` — the four-gate model is the clearest way to understand what refuses where.
- `agent-environment.md` — the three-places table is essential reading for every new agent.

What is missing is a **single end-to-end flow document** that draws which path (automated vs
terminal) is used when, with the subagent depth constraint clearly marked. The current
architecture doc describes the ideal flow; the spec describes what was built and what broke.
Neither says "the automated path cannot work at depth 1, here is what we do instead."

## Decision made

Separation of duties is intentional: one agent session writes code and opens a PR, a **different
session** (the sibling `cardine-reviewer`) reviews it. This is safer because a compromised or
confused session cannot write, approve and merge its own work.

The automated path stays as a concept but the implementation changes: instead of delegating to a
subagent (blocked at depth 1), the agent starts a background job that writes the request and
waits — and the human (or a watch process) starts the `cardine-reviewer` sibling to judge it.
The gate and decision scripts remain the same.

## Next things

1. Fix the two bugs in `cardine-review-gate.sh` (the `grep -c` issue and the evidence-bullet
   counting).
2. Rewrite `AGENTS.md` §Independent review to describe the real flow (background job + human
   starts the sibling), not the subagent flow.
3. Optionally: a watchdog script that polls `tmp/review/` for new requests and auto-starts the
   sibling — then the flow is fully automated again, but with two separate sessions.