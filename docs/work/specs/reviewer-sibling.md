# Spec — the reviewer: one agent, started by Zed, judged by a script

> **Role:** the hand-off document for whoever continues this work: what exists,
> what was measured, what went wrong, and the exact next step.
> **Not here:** the mechanism → [reviewer.md](../../architecture/reviewer.md);
> the environment (cage, masks, key) → [agent-environment.md](../../architecture/agent-environment.md);
> the rules → [AGENTS.md](../../../AGENTS.md#git).

- **Status:** built, `make check` green; **the sibling path works, the subagent path is dead**
- **Last update:** 2026-12-11
- **PR:** #14 (`fix/reviewer-automated-path`) reviewed and rejected — the two real bugs in
  `cardine-review-gate.sh` are now fixed; the `grep -c` finding was incorrect (all lines have
  `|| true`).

## Goal

An agent opens a PR; a **second agent that starts from zero** reviews it; if it
approves **and** the host gate agrees, the PR merges. The second agent is a
Zed sibling (`DeepSeek Harness (cardine-reviewer)`), not a subagent.

Non-negotiable:

1. The reviewer **cannot see the API key**, ever.
2. The reviewer runs **in the cage**, as a normal agent: same tools, same writes.
3. The reviewer **never merges**; `review-decision.sh` decides, the caller merges.
4. No cage escape, no host process started by the agent, no key forwarding.
5. **Separation of duties:** the agent that writes the code may not also review.
   The `subagent` tool is disabled at delegation depth 1, so the reviewer must
   be an independent sibling session.

## Architecture in five lines

```
Zed ──► dsh --profile cardine                (the agent: writes code, opens PR)
Zed ──► dsh --profile cardine-reviewer       (the reviewer: a sibling, starts from zero)
        = cardine's config + its own AGENTS.md
        = same cardine-bwrap cage, same tools, same writes
cardine-review-pr.sh start <n>  writes tmp/review/pr<n>.request, polls for .transcript
reviewer sibling                reads the request, writes the answer file
cardine-review-pr.sh from-transcript <n>
    → gate (tool calls + host make check)
    → review-decision.sh (pure function)
    → merge or comment
```

Everything else is in [reviewer.md](../../architecture/reviewer.md).

## What exists

| Piece | File | State |
|---|---|---|
| Reviewer profile = **a copy of `cardine`** + its own `AGENTS.md` (no overlay) | `setup` in `packages/lab/cardine-review-pr.sh` | done; verified byte-identical config |
| `start <n>` = request + wait + decide | same file | done; tested with a stub |
| `wait <n>` (resumable), `from-transcript <n>`, `<n>` (inline) | same file | done |
| Decision table (pure function) | `packages/lab/review-decision.sh` | done |
| Gate: tool-call count + host `make check` | `packages/lab/cardine-review-gate.sh` | done |
| Reviewer's rules | `packages/lab/prompts/cardine-reviewer.AGENTS.md` | done |
| Reviewer task text | `packages/lab/prompts/pr-reviewer.md` | done |
| `danger-full-access` banned | `install-lab.sh`, `check-sandbox.sh` | done |
| Zed entry `DeepSeek Harness (cardine-reviewer)` | `~/sync/dotfiles/zed_settings.json` | user side — **remove the `--patch …/reviewer.patch.yml` line**, that file is deleted |

Deleted in #12: `prompts/pr-reviewer-profile.patch.yml` (the overlay),
`cardine-bwrap.bak*`, the `CARDINE_BWRAP_NO_AGENT` knob.

## Measured (2026-12-11) — and the mistakes, kept on purpose

- `~/.dsh/.env` is **67 B on the host, 0 B in the cage**: a tmpfs mask, not an
  empty file. Reading the mask as "no key exists" cost three wrong designs.
- The key is resolved by dsh **at boot** from its launch environment — it is in
  **no** `env` block in Zed settings and in **no** shell variable. Hence a child
  can never be the reviewer: **sibling, not child**.
- `$XDG_RUNTIME_DIR` is writable by `bash` but invisible to the `read` tool →
  the hand-off lives in `tmp/review/` (gitignored).
- `CARDINE_BWRAP_READONLY` silently did nothing at first: the real workspace
  bind is the hard-coded `~/Documents` bind, and dsh mounts with `--bind-try`.
  Fixed in all three places before it was trusted.
- `danger-full-access` **skips the runner**; it was live here for the reviewer.
  That is the reason the mode is now banned repo-wide and not merely unused.
- A `git reset --soft` after an aborted merge wiped uncommitted work; it was
  recovered from `git fsck --lost-found` blobs. If you recover files this way,
  **diff them against the branch** — one restored blob was an older version.

## Open items, in order

1. **First real run — the whole test (sibling path).**
   ```
   bash packages/lab/cardine-review-pr.sh setup     # deletes the stale overlay
   pkill -f bin/dsh                                  # Zed re-reads settings
   bash packages/lab/cardine-review-pr.sh start <n> --dry-run
   ```
   Then in Zed, thread on `DeepSeek Harness (cardine-reviewer)`: read
   `tmp/review/pr<n>.request`, answer into `tmp/review/pr<n>.transcript`. The
   waiting command reports the decision. Expect a real verdict or a **named**
   failure.
2. **Does `gh` / `make check` work inside the reviewer's cage?** The old overlay
   left the cage for exactly this reason. If it fails, fix the cage surface
   (network and the gh hosts file are mounted) — **never** leave the cage.
   Write the failure down first.
3. **Merge the `fix/reviewer-automated-path` branch.** PR #14 was rejected for
   two bugs in `cardine-review-gate.sh`:
   - **Fixed now:** evidence-bullet counting replaced real `Tool:` line counting.
     The gate now checks JSON events first, then `Tool:` lines, then evidence
     bullets as a last resort.
   - **Was incorrect:** the `grep -c` under `set -e` finding — all grep lines
     already had `|| true`. The finding was wrong.
   
   Re-open PR #14 or create a new PR with the fixed gate.
4. **`git-sync`** (deferred): commit/branch/push decided from evidence — green
   `make check`, one logical change, no secrets — instead of judgement.
5. **Reviewer posting its own `REJECTED` comment**: the sibling path only
   judges today; the inline `<n>` path has `gh`. Add it if the flow annoys you.
6. **Watchdog script** (optional): a simple `inotifywait` loop on `tmp/review/`
   that auto-runs `cardine-review-pr.sh from-transcript <n> --no-act` when a
   `.waiting` file has a matching `.transcript`, so the human does not need to
   do step 2. The gate and decision still run on the host.

## Do not

- Do not reintroduce `danger-full-access` (`make check` fails on purpose).
- Do not forward `DEEPSEEK_API_KEY` to any process.
- Do not pass secrets through the agent to make the reviewer work.
- Do not put hand-off files in `$XDG_RUNTIME_DIR`.
- Do not let the reviewer merge: its answer is a *proposal*.
