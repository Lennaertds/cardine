# Review logs

> **Role:** one file per reviewer run, written by `packages/lab/cardine-review-pr.sh`.
> **Not here:** the rule for when a PR lands → [AGENTS.md](../../../AGENTS.md#git).

Each run appends `YYYY-MM-DDTHH-MM-SSZ-pr<N>.md` with the exact task, the full
transcript, the extracted `STATUS:` line and the exit code. The file is not a
summary written by the reviewer; it is what the reviewer printed, so a verdict
can be re-read after the fact and a false one can be spotted later.

The log is written by the host run (the reviewer runs on the host — inside the
cage it cannot write its profile, nor run `gh`/`make`). Commit the file with
the PR it belongs to when the PR changes, and keep the folder flat: one file
per run, no subfolders.

Each log ends with a **Gate** block (host, deterministic) and a **Decision**
block: the reviewer proposes, `review-decision.sh` decides, and the runner does
the `gh pr merge` itself — or posts the findings as a PR comment. The file
starts with `# Review of PR #<N>`; `check-language.sh` skips such files (they
quote whatever the reviewer ran) wherever they sit, and nothing else.

| File | What it proves |
|---|---|
| `*-pr<N>.md` | what the reviewer saw and answered for PR `N` at that time, and what the host did with it |
