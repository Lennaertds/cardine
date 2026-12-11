# Spec — the reviewer as a sibling, in its own cage

> **Role:** the hand-off document for whoever continues this work. State,
> decisions, open items and the exact next step.
> **Not here:** the mechanism explanation → [reviewer.md](../../architecture/reviewer.md);
> the rules → [AGENTS.md](../../../AGENTS.md#git); the ADRs → [docs/decisions](../../decisions/).

- **Status:** in progress — built and tested in the cage; the first real sibling run has not happened
- **Date:** 2026-12-11
- **Branch:** `fix/reviewer-in-the-cage` (from `main` @ `034b336`)

## Goal

An agent opens a PR; a **second agent that starts from zero** reviews it and
decides; if it approves and the host gate agrees, the PR merges. The user
never touches the terminal.

Constraints, all non-negotiable:

1. The reviewer **cannot see the API key**, ever.
2. The reviewer runs **in the cage**, as a normal agent (same tools, same writes).
3. The reviewer **never merges**; a deterministic script decides.
4. No cage escape and no host process started by the agent.

## What was built

| Piece | File | State |
|---|---|---|
| Reviewer overlay: in the cage, normal agent (writes on) | `packages/lab/prompts/pr-reviewer-profile.patch.yml` | done |
| Cage knobs `READONLY` / `NO_AGENT` | `packages/lab/cardine-bwrap` | exist, but the reviewer does **not** use them (user: reviewer = normal agent) |
| Cage guard (`check_reviewer_cage`) | `packages/lab/cardine-review-pr.sh` | done, tested against the old overlay |
| `start` (request + wait + judge), `wait`, `from-transcript` | `packages/lab/cardine-review-pr.sh` | done, tested with a stub |
| One-shot `review <n>` | same | unchanged |
| Decision table | `packages/lab/review-decision.sh` | done |
| Gate (tool calls + host `make check`) | `packages/lab/cardine-review-gate.sh` | done |
| Reviewer's own rules | `packages/lab/prompts/cardine-reviewer.AGENTS.md` | done |
| Zed entry (user side) | `~/sync/dotfiles/zed_settings.json` | **done by the user** |

## Measured in this iteration (and the mistakes, kept on purpose)

- `~/.dsh/.env` is 67 B on the host and a **0-byte mask** in the cage. Reading
  the mask as "no key" sent the design down three wrong paths.
- The key is resolved by dsh **at boot**; nothing the agent spawns inherits it.
  Hence: sibling, not child.
- `$XDG_RUNTIME_DIR` is writable by bash but invisible to the fs tools → the
  hand-off folder is `tmp/review/` in the repo (gitignored).
- `CARDINE_BWRAP_READONLY` first had **no effect**: the real workspace bind is
  the hard-coded `~/Documents` bind in cardine profile mode, and dsh mounts
  with `--bind-try`, not `--bind`. Fixed in all three places; now measured as
  `Read-only file system`, with the agent still writing.
- The guard catches the previous overlay state, which was live on disk.

## Open items, in order

1. **First real run.** Run `cardine-review-pr.sh start <n> --dry-run` (it
   writes the request and waits). Restart Zed, start a thread on
   `DeepSeek Harness (cardine-reviewer)`, point it at
   `tmp/review/pr<n>.request`, let it write `tmp/review/pr<n>.transcript`.
   The waiting command then reports the decision. Expect either a real
   verdict or a clean failure naming the missing piece. **This is the whole
   test.** `setup` must be re-run after this branch merges — the overlay on
   disk is still the uncaged one until then.
2. **The reviewer may still not run `gh`/`make` inside the cage.** The overlay
   reason for `danger-full-access` was exactly this. If it reproduces, the fix
   is a cage surface for the reviewer (network + the `gh` hosts file are already
   there), **not** an uncaged reviewer. Write the failure down before changing
   anything.
3. **`git-sync`** (deferred): commit/branch/push decided from evidence —
   green `make check`, one logical change, no secrets — instead of judgement.
   Only after (1).
4. **Reviewer profile install** must be refreshed on your side after this
   branch merges: `bash packages/lab/cardine-review-pr.sh setup`.

## Do not

- Do not give the reviewer `danger-full-access`, for any reason.
- Do not forward `DEEPSEEK_API_KEY` to any process.
- Do not pass secrets through the agent to make the reviewer work.
- Do not put the hand-off files in `$XDG_RUNTIME_DIR`.
