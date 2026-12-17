# How work lands

> **Role:** the loop a change follows, from a request to a merged pull request. This is the page a reader outside the repo can use to see how the project is run.
> **Not here:** the instructions an agent must follow word for word → [AGENTS.md](../../AGENTS.md). The design note that introduced the loop → [docs/work/specs/agent-work.md](../work/specs/agent-work.md).

## Three labels, not one score

A spec carries three fields. They answer different questions, and mixing them is how a backlog becomes noise.

| Field | Question | Values |
|-------|----------|--------|
| **Type** | What kind of change is it? | `feat`, `fix`, `docs`, `refactor`, `chore` |
| **Area** | Where does it sit? | `harness`, `packages`, `kit`, `research`, `docs` |
| **Priority** | What happens next? | `P0`, `P1`, `P2`, `P3` |

Type is also the commit prefix. Area is the Category column on the backlog. Neither is a measure of urgency.

Priority is the scale a small team can apply without inventing a number. Weighted scores (RICE, ICE, story points) are not used: they ask for a reach and a confidence figure, and a made-up figure looks like a decision.

| Priority | Meaning |
|----------|---------|
| **P0** | The cage, the key, or `make check` on `main` is broken now. An incident, not a place in the queue. |
| **P1** | It blocks the current goal. |
| **P2** | The next real piece of work. |
| **P3** | Real, and not now. |

There is no P4.

## The loop

1. A question that does not change the repo gets an answer. A typo, a dead link, or a one-line script fix is made and does not grow a spec.
2. Any other change is written up in `docs/work/specs/<slug>.md` before code is edited. The spec says what is true now and what is left, and it is updated in the same turn as the plan or the code.
3. The same outcome with a changed plan stays in that spec. A different outcome is a new spec, and the old one points at it.
4. One finished spec is one branch and one pull request. A spec becomes several pull requests only when a slice can merge on its own. Commits on the branch are one per slice, not one per file. Opening the pull request also updates that day's `docs/work/logs/YYYY-MM-DD.md`: what shipped, the link, and what went wrong.
5. The author does not merge. An independent reviewer reads the diff. The host runs `make check`. Both have to agree before the runner merges.
6. A rejection is written back onto the spec as a short **Review** block (the pull request number, the verdict, and what blocks it) and pushed to the same branch. The full run is `tmp/review/pr<n>.run.md`. Git ignores `tmp/`, so a review cannot sit untracked under `docs/`. The spec is the working record. When the pull request merges, the runner removes that spec and marks the day's log line `merged as`. A decision file is part of the pull request only when the change is a decision, and it is not deleted. The author continues on the same pull request.
7. A merge deletes the remote branch. The local branch is deleted with `git branch -d` only when this checkout is not on it and git agrees it is merged. A refusal is shown. The checkout is not switched, and the delete is not forced.

## What is deliberately not automated

The reviewer does not rewrite the goal or the scope of a spec. It appends the Review block and nothing else. There is no second tracker beside the backlog. A green `make check` is not a reason for the author to merge their own pull request.
