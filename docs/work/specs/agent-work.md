# Spec — agent-work

> **Role:** the work loop for this repo. The rules are in `AGENTS.md`. This file is the design and the status.
> **Not here:** the token log ([tokenlogger.md](tokenlogger.md)), the turn trace (`tmp/agent-trace.jsonl`).

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/agent-work`
- **Status:** in progress (implemented on `docs/agent-work`, not merged)
- **Type:** docs
- **Area:** harness
- **Priority:** P2

## Goal

Lennaert states what he wants, or asks a question. If that is new work, it lands in a spec before any code changes. The spec stays the status. Finished work leaves as one branch, one or more commits, one PR, then the reviewer. A rejection comes back onto the same spec and the same PR. A merge deletes the remote branch.

## Labels and priority

Companies split three things that agents like to mix up.

| What | Used for | Not used for |
|------|----------|----------------|
| **Type** | what kind of change: `feat`, `fix`, `docs`, `refactor`, `chore` | how urgent it is |
| **Area** | where it sits: `harness`, `packages`, `kit`, `research`, `docs` | a second free-form tag cloud |
| **Priority** | what to do next | a score that looks measured and is not |

Type is the commit type this repo already uses. Area is the Category column already on the backlog. A new label vocabulary would be a second list of the same facts.

Priority is four words, the scale Linear and most small engineering teams actually keep (Urgent / High / Medium / Low), under names an agent can apply without inventing a number:

| Priority | Means | Example |
|----------|--------|---------|
| **P0** | the cage, the key, or `make check` on `main` is broken now | a turn that never closes |
| **P1** | blocks the current goal (the measurement, or the agent cannot finish the work in front of it) | token log required before the first run |
| **P2** | the next real piece of work | this spec |
| **P3** | real, not now | a kit template nobody is using this month |

P0 is an incident, not a place in the queue. It gets a spec too, and it jumps the queue. There is no P4.

RICE, ICE, and story points are not used. They need a reach and a confidence figure. An agent will fill those in and the number will look like a decision. MoSCoW (Must / Should / Could / Won't) is only for slices inside one spec, when a spec is too big and something has to be cut. It does not rank specs against each other.

Every spec carries Type, Area, and Priority in the header, and the backlog row keeps Area as Category. One fact, two views: the header is the spec, the row is the index.

## The loop

1. **Hear the request.** A question that only wants an explanation gets an answer and no spec. A typo, a dead link, or a one-line script fix stays the quick fix already in `AGENTS.md`: no spec. Anything else is work.
2. **Open or update a spec before editing code.** New outcome → new spec. Same outcome, changed plan → edit this spec. A second feature with its own outcome → a new spec, and this one links to it. Do not keep two specs that describe the same change.
3. **The spec is the status.** It says what is true now and what is left. Update it in the same turn as the change in plan or code. One line under **Changed** when the goal moves. Not a diary.
4. **Code only while the spec is open.** The branch name matches the type and the slug (`feat/…`, `fix/…`, `docs/…`).
5. **When the acceptance lines are done:** one branch per spec, commits on that branch, one PR. A spec becomes several branches only when a slice can merge on its own and the rest still makes sense. Unfinished branches are not included.
6. **The reviewer runs per PR.** Approved and the host gate green → the runner merges (`gh pr merge --squash --delete-branch`). Rejected → the runner writes the blocking findings onto the spec and the author continues on the same branch. The open PR updates when the branch is pushed. A new PR only if the previous one was already merged.
7. **After a merge the remote branch is gone.** The runner already passes `--delete-branch`. The local branch and the stale remote-tracking ref are removed in that same run (`git fetch --prune`, then `git branch -d` if git agrees the branch is merged). `git branch -D` stays forbidden without an explicit yes.

## How strict

| Step | Strictness | Exception |
|------|------------|-----------|
| Question with no change | No spec | — |
| Quick fix (typo, dead link, one-line script) | No spec | Already in `AGENTS.md`. A feature described as a typo is still a feature |
| New behavior, a fix, or more than one session | Spec first. No code before the file exists | — |
| Spec stays current | Same turn as the plan or the code changes | Do not rewrite the whole spec to record a passing thought |
| Idea changes | Edit this spec if the outcome is the same. New spec if the outcome is different. Point the old one at the new one | — |
| One spec, one branch, one PR | Default | Several PRs only for slices that merge alone |
| Several commits on that branch | Allowed. One commit per slice, not per file | — |
| Agent merges the PR | Forbidden | The runner merges, and only when the Decision block says `merge real` |
| Commit to `main` | Forbidden | — |
| Rejection | Findings land on the spec before the next edit. Same branch, same PR | The reviewer does not rewrite Goal or Scope |
| Full review transcript | Stays in `docs/work/reviews/` | The spec links the file. It does not absorb it |
| Remote branch after merge | Deleted by the runner | — |
| Local branch after merge | Deleted only with `git branch -d` when git says it is merged, then `git fetch --prune` | Never `-D` without an explicit yes. If `-d` refuses, stop and show the git error |

## Where a rejection is written

The review protocol is files: request, transcript, gate, decision, in `docs/work/reviews/`. The runner and the gate read that folder. Moving the transcript into the spec would break the runner, and the spec is deleted after the merge, so the findings would disappear with it.

On `REJECTED` the runner appends a short block to the spec and pushes that one commit to the open branch:

```markdown
### Review

- **PR:** #24
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/<file>.md
- **Blocking:** <the findings, a few lines>
```

The original agent reads that block, fixes the code, updates **Status** and what is left, and pushes. The PR is the same one.

On `APPROVED` and a merge, the runner does not edit the spec. Deleting the spec after merge stays the rule in the template: the code is the truth, the transcript in `docs/work/reviews/` is the record of the review.

## What this changes in the rules

`AGENTS.md` no longer asks "Do you want me to commit?" when the work already has an open spec the user asked for. The agent commits, pushes, and opens the PR. The hard bans stay: not on `main`, no self-merge, no force-push, no `git branch -D`.

The public explanation is [docs/how-to/work.md](../../how-to/work.md). The enforceable checklist is [AGENTS.md](../../../AGENTS.md).

## Out of scope

- A tracker, a board, or a second backlog. The backlog stays the index.
- RICE, story points, or free-form labels.
- Moving `docs/work/reviews/` into the specs.
- The reviewer rewriting the spec beyond the Review block.
- Doing the slices below in this same change.

## Slices

1. **Header.** On this branch. Type, Area, and Priority are on `docs/work/specs/_template.md` and on the kit template a new project copies. Old specs were not retrofitted.
2. **The rule.** On this branch. The loop is in `AGENTS.md`. The explanation for a reader outside the repo is [docs/how-to/work.md](../../how-to/work.md).
3. **Rejection block.** On this branch, in `cardine-review-pr.sh`. On `REJECTED` the runner writes one Review block on each spec in the PR diff and pushes that commit. A later rejection replaces that block. `write_log` is not run in a subshell, so the path it sets is the path the block stores.
4. **Branch cleanup.** On this branch, in the same script. After a merge it prunes remote-tracking refs and runs `git branch -d` when this checkout is not on that branch and git agrees it is merged. Those ref updates are the cleanup. They do not change HEAD and they do not switch the checkout. A refusal is printed. `-D` is not used.

## Acceptance

- [x] A new spec from the template has Type, Area, and Priority, and the backlog row uses the same Area
- [x] An agent that is about to change behavior and has no spec stops and writes one (`AGENTS.md`)
- [x] A quick fix still does not grow a spec (`AGENTS.md`)
- [x] A rejected PR gains a Review block on the spec and no second PR (`append_review_block` and `review_record_rel`, covered by `--self-test`)
- [x] A merged PR has no remote branch left (`--delete-branch`). The local branch is deleted only when this checkout is not on it and `git branch -d` agrees; otherwise the refusal is printed. The self-test does not delete a branch.
- [x] `make check` green

## Changed

- 2026-12-13: opened. Describes the loop and how strict each step is.
- 2026-12-13: slices 1–4 installed. The public page is `docs/how-to/work.md`.
- 2026-12-13: PR #25 rejected. The review record must be a `docs/work/reviews/` path. Cleanup no longer switches the caller's branch. The header names this branch.
- 2026-12-13: `docs/work/reviews/` stays. It is the full run (transcript, gate, decision). The spec only points at it, and the spec is deleted after the merge. Opening a PR updates `docs/work/logs/YYYY-MM-DD.md`. The Review block stores the repo-relative path of that review file.
- 2026-12-13: `write_log` no longer runs in a subshell, so the path it sets is the one the Review block stores. A later rejection replaces the previous Review block. Prune and `git branch -d` update refs on purpose. They do not change HEAD.
- 2026-12-13: a fenced example is not the Review block. Earlier rejection text is not part of this spec. The review files of those runs are not in this diff.


## Review

- **PR:** #25
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-13T11-12-12Z-pr25.md
- **Blocking:**

## Findings

- `packages/lab/cardine-review-pr.sh` — `append_review_block` truncates the spec at the first `## Review` heading outside a fence, but the spec template and `docs/work/specs/agent-work.md` place `## Review` content *before* later sections (`## Slices`, `## Acceptance`, `## Changed`). The self-test only proves `## Slices` survives when it sits *above* the fenced example and no real `## Review` block exists yet; on a second rejection the truncation deletes everything after the first `## Review`, including `## Acceptance` and `## Changed`. The self-test's "did not replace" check passes only because the replacement block is appended at the end, so the ordering guarantee is not actually tested. read only

- `packages/lab/cardine-review-pr.sh` — `note_rejection_on_pr` runs `git worktree add --detach "$wt" "origin/${branch}"` and then `git -C "$wt" commit` / `git -C "$wt" push origin "HEAD:refs/heads/${branch}"`. A detached HEAD commit is pushed to the branch, but the local branch ref is never updated, and `git worktree remove --force` discards the commit locally. That is fine for the remote, but the function returns 0 even when the push failed (only `say`), so the caller cannot tell a rejection was not recorded. read only

- `packages/lab/cardine-review-pr.sh` — `cleanup_merged_branch` is called from `run_review` after `gh pr merge ... --delete-branch`, but `head_branch` is captured with `pr_head "$pr"` *before* the merge. After `--delete-branch` the remote ref is gone; `git fetch --prune origin` then removes the remote-tracking ref, and `git branch -d "$branch"` will refuse because the local branch is no longer "merged into its upstream" (upstream is gone). The stated behavior ("deleted when git agrees it is merged") therefore rarely fires; the branch is left behind with a printed refusal. read only

- `packages/lab/cardine-review-pr.sh` — `cmd_self_test` calls `review_record_rel "$REPO_ROOT/docs/work/reviews/..."` and asserts the result, but `REPO_ROOT` is not shown as set in the diff for the self-test path; if `REPO_ROOT` is empty the test compares against `/docs/work/reviews/...` and the assertion `[[ "$rel" == "docs/work/reviews/..." ]]` fails. The diff does not show `REPO_ROOT` being initialized before `cmd_self_test` runs. read only

- `docs/work/specs/agent-work.md` — the spec's `## Review` block example is inside a fenced code block, but the spec also states "a fenced example is not the Review block" while `append_review_block`'s awk toggles `fence` on any line starting with ` ``` `. A spec that uses `~~~` fences or indented fences would be truncated at a `## Review` inside them. The self-test only covers backtick fences. read only

- `docs/work/logs/2026-12-13.md` — the log claims "#26's trace could write back a line that started mid-record, and it redacted only the first assignment on a line. Both are fixed on that branch." but PR #26 is not in this diff; the log records work that is not part of this PR as if it landed. read only

- `AGENTS.md` — the new rule says "An open spec for work the user already asked for: commit, branch, push, open the PR, and run the reviewer. Do not ask 'Do you want me to commit?'" but the same section still says "Anything else, ask once at the start of the chat" and the hard prohibitions below are unchanged; the diff does not show the hard-prohibition list being reconciled with the new auto-commit permission, so an agent reading only the prohibitions can still refuse to commit. read only

- `packages/lab/cardine-review-pr.sh` — `note_rejection_on_pr` greps `gh pr diff "$pr" --name-only` for `^docs/work/specs/.+\.md$`, but `gh pr diff --name-only` output paths are repo-relative without a leading `./`; the regex is fine, however the function then does `[[ -f "$wt/$spec" ]]` and silently `continue`s on a missing file, so a spec added in the PR but not present at `origin/${branch}` (e.g. renamed) is skipped without a message. read only
