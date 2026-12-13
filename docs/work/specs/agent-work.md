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
3. **Rejection block.** On this branch, in `cardine-review-pr.sh`. On `REJECTED` the runner writes one Review block, between markers, on each spec in the PR diff and pushes that commit. A later rejection replaces that marked span only. `## Acceptance` and `## Changed` after it stay. A heading inside a code fence is not the block. `write_log` is not run in a subshell, so the path it sets is the path the block stores.
4. **Branch cleanup.** On this branch, in the same script. `gh pr merge --delete-branch` removes the branch on GitHub. The remote-tracking ref in this clone still points at the same commit until prune. `git branch -d` runs first and accepts that as merged. Prune runs after. It does not switch the checkout. A refusal is printed. `-D` is not used. The self-test builds that situation in a temporary repository and checks that `-d` succeeds.

## Acceptance

- [x] A new spec from the template has Type, Area, and Priority, and the backlog row uses the same Area
- [x] An agent that is about to change behavior and has no spec stops and writes one (`AGENTS.md`)
- [x] A quick fix still does not grow a spec (`AGENTS.md`)
- [x] A rejected PR gains a Review block on the spec and no second PR (`append_review_block` and `review_record_rel`, covered by `--self-test`)
- [x] A merged PR has no remote branch left (`--delete-branch`). The local branch is deleted only when this checkout is not on it and `git branch -d` agrees; otherwise the refusal is printed. The self-test deletes a branch only inside a temporary repository.
- [x] `make check` green

## Changed

- 2026-12-13: opened. Describes the loop and how strict each step is.
- 2026-12-13: slices 1–4 installed. The public page is `docs/how-to/work.md`.
- 2026-12-13: PR #25 rejected. The review record must be a `docs/work/reviews/` path. Cleanup no longer switches the caller's branch. The header names this branch.
- 2026-12-13: `docs/work/reviews/` stays. It is the full run (transcript, gate, decision). The spec only points at it, and the spec is deleted after the merge. Opening a PR updates `docs/work/logs/YYYY-MM-DD.md`. The Review block stores the repo-relative path of that review file.
- 2026-12-13: `write_log` no longer runs in a subshell, so the path it sets is the one the Review block stores. A later rejection replaces the previous Review block. Prune and `git branch -d` update refs on purpose. They do not change HEAD.
- 2026-12-13: a fenced example is not the Review block. Earlier rejection text is not part of this spec. The review files of those runs are not in this diff.
- 2026-12-13: the Review block is a marked span, so replacing it does not delete `## Acceptance` or `## Changed`. `git branch -d` runs before `git fetch --prune`, while the upstream ref still exists.





<!-- cardine-review-start -->
## Review

- **PR:** #25
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-13T11-23-15Z-pr25.md
- **Blocking:**

## Findings

- `packages/lab/cardine-review-pr.sh` — `note_rejection_on_pr` calls `git worktree add --detach "$wt" "origin/${branch}"` and then `git -C "$wt" push origin "HEAD:refs/heads/${branch}"`. The worktree is created detached, so the push is a non-fast-forward only if the remote moved; but more concretely, `git worktree remove --force "$wt"` runs after a push that may have failed, and the `changed=0` path leaves the worktree in place only if `git worktree remove` fails — that is handled. The real defect: `append_review_block` writes `$file.keep` inside the worktree and `mv`s it, but if `awk` fails the function returns 1 and the caller does `|| true`, so a spec that could not be rewritten is silently skipped while `changed` may still be set by a later spec. Read only.

- `packages/lab/cardine-review-pr.sh` — `cleanup_merged_branch` runs `git branch -d "$branch"` before `git fetch --prune origin`. The comment claims `-d` accepts the branch because the upstream ref still matches, but `git branch -d` checks merge status against the upstream's *tracked* commit, and after `gh pr merge --squash --delete-branch` the local remote-tracking ref still points at the pre-squash commit, which is not an ancestor of `main`. The self-test reproduces exactly this by deleting the bare ref and relying on the stale tracking ref — that is the case `-d` accepts, but it is not the squash case the comment describes. Read only.

- `packages/lab/cardine-review-pr.sh` — `run_review` now calls `write_log` without a subshell, so `REVIEW_LOG` and `REVIEW_LOG_REL` are set in the caller. But `write_log` is also invoked from other paths (the `cmd_auto`/`from-transcript` flow at the second `hold*` branch uses `$log_path` and `${REVIEW_LOG_REL:-$log_path}`), and `REVIEW_LOG_REL` is only assigned inside `write_log`. If that second path runs without `write_log` having set it in the same shell, the fallback is `$log_path`, which is not validated by `review_record_rel` and will be refused — the Review block is then silently not written. Read only.

- `packages/lab/cardine-review-pr.sh` — `note_rejection_on_pr` selects specs with `gh pr diff "$pr" --name-only | grep -E '^docs/work/specs/.+\.md$'`. A spec added in the PR appears in the diff, but a spec that was only *modified* also appears; both are fine. However a spec whose path contains a newline or a leading `./` from `gh` output would be skipped by the anchored regex without a message. Read only.

- `docs/work/specs/agent-work.md` — the `## Changed` section ends with three blank lines and the file has trailing whitespace-only lines after the last entry; not a defect by itself, but the spec claims "`make check` green" in Acceptance while the diff adds a new `--self-test` invocation to `check-review-auto.sh` whose green state is asserted, not shown. Read only.

- `docs/work/logs/2026-12-13.md` — the `## Done` bullet ends and `## Went wrong` begins on the next line with no blank line between the bullet and the heading, so the heading is parsed as part of the list item in strict Markdown. Read only.
<!-- cardine-review-end -->
