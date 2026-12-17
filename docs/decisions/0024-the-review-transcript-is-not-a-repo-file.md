# 0024 — The review transcript is not a repo file

- **Status:** accepted
- **Date:** 2026-12-17
- **Touches:** `packages/lab/cardine-review-pr.sh`, [AGENTS.md](../../AGENTS.md), [work.md](../how-to/work.md)

## Summary

In the context of a review run written into `docs/work/reviews/`, faced with those files staying untracked after every merge, we chose to keep the full run in `tmp/review/` and the working record in the spec over committing every transcript, in order to stop the leftovers, and we accept that a transcript disappears with `tmp/`.

## Context

`write_log` created `docs/work/reviews/<stamp>-pr<n>.md` in the working tree and did not commit it. After each merge one more untracked file was left. Putting the whole transcript in the spec is worse: the spec is removed when the work is finished, and a later review treated an old transcript inside the spec as a defect.

## Decision

We write the transcript, the gate and the decision to `tmp/review/pr<n>.run.md`. Git ignores `tmp/`. The spec holds the status and, on rejection, the short blocking text. When the pull request merges, the runner removes that spec and marks the day's log line `merged as`. A decision file is written in the pull request only when the change is a decision, and it stays. Older files already in `docs/work/reviews/` stay; new runs do not add to that folder.

## Alternatives

| Option | Why not |
|--------|---------|
| Commit every transcript | That is how the folder filled up, and the file written during the merge itself is always too late for that commit |
| Put the full run in the spec | The spec is deleted when the work lands, and the old text was read as a new defect |
| Keep the folder and gitignore new files | The script would still be aiming at a tracked directory |

## Consequences

- **Easier:** `git status` does not grow a review file after a run.
- **Harder or risky:** the full wording of a run is only in `tmp/` until it is cleaned. The lasting record is the log line, the pull request, and a decision file when there is one.
- **To do:** the runner's push to `main` after `merge real` may only delete that pull request's specs and mark its log line.
