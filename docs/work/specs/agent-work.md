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
## Review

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

## Review

- **PR:** #25
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-13T10-56-49Z-pr25.md
- **Blocking:**

## Findings

1. `packages/lab/cardine-review-pr.sh` — `note_rejection_on_pr` is called with `"$log_path"` as the transcript argument in the `cmd_auto` path (line ~`note_rejection_on_pr "$pr" "$log_path" "$body"`), but in `run_review` it is called with `"$log_path"` too. The function's third parameter is named `transcript` and is written into the spec as `- **Transcript:** %s`. `$log_path` is the review log, not the transcript file under `docs/work/reviews/`. The spec's own protocol (and the `append_review_block` self-test) expects a transcript path like `docs/work/reviews/x.md`. Writing the log path into the spec records the wrong file, and the dedupe `grep -qF -- "$transcript"` then keys on the log path. Read only.

2. `packages/lab/cardine-review-pr.sh` — in `note_rejection_on_pr`, `rel="${transcript_path#"$REPO_ROOT"/}"` strips the repo root, but the caller passes `$log_path`, which is not guaranteed to live under `$REPO_ROOT` (it is a temp/log path). When the prefix does not match, `rel` stays an absolute path and is written into the spec as the Transcript. Read only.

3. `packages/lab/cardine-review-pr.sh` — `cleanup_merged_branch` runs `git checkout main` and `git pull --ff-only origin main` in the caller's checkout when the current branch equals the merged branch. This mutates the user's working tree (switches branch, pulls) as a side effect of a review run, which the surrounding code otherwise avoids (the rejection path deliberately uses a worktree "so the caller's checkout is not switched"). Read only.

4. `packages/lab/cardine-review-pr.sh` — `cmd_self_test` calls `append_review_block` and greps the file, but never exercises `note_rejection_on_pr` or `cleanup_merged_branch`, while the spec's Acceptance claims "`append_review_block`, covered by `--self-test`" and "`cleanup_merged_branch`" as covered. The self-test does not cover the branch-cleanup function it is cited for. Read only.

5. `docs/work/specs/agent-work.md` — the header says `- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/agent-work` when this is implemented`, but the same file's Slices section says slices 1–4 are "Done" and Status is `in progress`. The branch is described as future ("when this is implemented") while the work is claimed installed. Read only.

6. `docs/work/specs/agent-work.md` — Acceptance marks `[x] A merged PR has no remote branch left (--delete-branch), and the local branch is gone or the git refusal is visible (cleanup_merged_branch)`, but `cleanup_merged_branch` is only invoked on the merge path and its `git checkout main` / `git pull` side effects are untested; the acceptance line asserts behavior the diff does not demonstrate. Read only.

## Review

- **PR:** #25
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-13T10-58-33Z-pr25.md
- **Blocking:**

## Findings

1. `packages/lab/cardine-review-pr.sh` — in `run_review`, the rejection path calls `note_rejection_on_pr "$pr" "$log_path" "$body"`, but `note_rejection_on_pr` passes its second argument to `review_record_rel`, which requires the path to be under `$REPO_ROOT` and match `docs/work/reviews/*-pr*.md`. `$log_path` is the review log, not the transcript under `docs/work/reviews/`. `review_record_rel` will return non-zero, so the Review block is never written on the `run_review` path. Read only.

2. `packages/lab/cardine-review-pr.sh` — in `cmd_auto`, the rejection path also calls `note_rejection_on_pr "$pr" "$log_path" "$body"` with the same wrong argument. The transcript file is `$transcript` in that scope, not `$log_path`. Same failure as above: `review_record_rel` rejects the log path and the Review block is skipped. Read only.

3. `packages/lab/cardine-review-pr.sh` — `cleanup_merged_branch` runs `git fetch --prune origin` and `git branch -d` in the caller's checkout. The spec's Slices section claims "It does not switch the caller's branch", which is true, but the function still mutates the caller's local refs (prunes remote-tracking refs, deletes a local branch) as a side effect of a review run. The rejection path deliberately uses a worktree "so the caller's checkout is not switched"; the merge path does not. Read only.

4. `docs/work/specs/agent-work.md` — the Acceptance line `[x] A rejected PR gains a Review block on the spec and no second PR (append_review_block and review_record_rel, covered by --self-test)` is marked done, but the two call sites in `cardine-review-pr.sh` pass `$log_path` to `note_rejection_on_pr`, which `review_record_rel` rejects. The acceptance asserts behavior the diff does not deliver. Read only.

5. `docs/work/specs/agent-work.md` — the header says `- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/agent-work``, but the Slices section says slices 1–4 are "Done" and Status is `in progress`. The branch is described as the branch this spec lives on while the work is claimed installed; the header and the Slices disagree on whether the branch is future or current. Read only.

## Review

- **PR:** #25
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-13T11-05-05Z-pr25.md
- **Blocking:**

## Findings

1. `packages/lab/cardine-review-pr.sh` — in `run_review`, the rejection path calls `note_rejection_on_pr "$pr" "${REVIEW_LOG_REL:-$log_path}" "$body"`. `REVIEW_LOG_REL` is set by `write_log`, but `run_review` is a separate function; if `write_log` has not run in the same shell before this call, `REVIEW_LOG_REL` is unset and the fallback `$log_path` is passed. `review_record_rel` then refuses it (not under `docs/work/reviews/*-pr*.md`), so the Review block is silently skipped. The comment "log_path is write_log's review record" is only true on the `cmd_auto` path. Read only.

2. `packages/lab/cardine-review-pr.sh` — `cleanup_merged_branch` is called from `run_review` and `cmd_auto` after a successful merge, and it runs `git fetch --prune origin` and `git branch -d` in the caller's checkout. The spec's Slices section claims "It does not switch the caller's branch", which is true, but the function still mutates the caller's local refs (prunes remote-tracking refs, deletes a local branch) as a side effect of a review run. The rejection path deliberately uses a worktree "so the caller's checkout is not switched"; the merge path does not. Read only.

3. `docs/work/specs/agent-work.md` — the Acceptance line `[x] A rejected PR gains a Review block on the spec and no second PR (append_review_block and review_record_rel, covered by --self-test)` is marked done, but `cmd_self_test` only exercises `append_review_block` and `review_record_rel` in isolation; it never calls `note_rejection_on_pr`, and the `run_review` call site passes a value that `review_record_rel` can reject (see finding 1). The acceptance asserts behavior the diff does not demonstrate. Read only.

4. `docs/work/specs/agent-work.md` — the header says `- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/agent-work``, but the Slices section says slices 1–4 are "Done" and Status is `in progress`. The branch is described as the branch this spec lives on while the work is claimed installed; the header and the Slices disagree on whether the branch is future or current. Read only.

5. `docs/work/specs/agent-work.md` — the file contains two `## Review` blocks (one for the 10-56-49Z run, one for the 10-58-33Z run), each with its own `## Findings` section. `append_review_block` dedupes on the transcript path, so a third rejection would append a third block; the spec is meant to carry one current Review block that points at the review file, not a growing stack of past reviews. Read only.
