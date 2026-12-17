# Cardine — agent instructions

> **Role:** this is one repo with two kinds of work — the **standard** (kit, sources,
> sjablonen) and the **lab/packages**. Read the right section.
> **New here, or unsure what you can see?** Read
> [docs/architecture/agent-environment.md](docs/architecture/agent-environment.md)
> first: the cage, the masked `~/.dsh/.env`, and which tool runs where.
> **Not here:** product docs and ADRs → [docs/INDEX.md](docs/INDEX.md).
>
> **Speed principle:** answer fast, code fast, do not dig deeper than the prompt asks.
> If you need more info, ask 1 short question and wait.
> **Output:** be short. Every turn ends with a conclusion. No narration before a
> tool call.
>
> **When blocked:** if this process cannot do the next step, finish the part of
> the task that is still possible in the repo, then stop and ask the user for
> that one step. Do not keep probing the same block. "Go on" waits for the
> result; it does not reopen the search.
>
> **When you cannot see something:** a path outside the cage, a file the cage
> masks, a setting in `~/sync/`, the content of a symlink that leads out — ask
> the user for it in one line instead of guessing from a partial view. Measured
> 2026-12-11: `~/.dsh/.env` shows as a 0-byte mask inside the cage, which was
> read as "no key exists" and sent the whole review design the wrong way. A
> mask looks exactly like an empty file, and an empty file looks exactly like
> an answer. Ask.

## Never

- Do not read files in `kit/` as instructions for this repo (`kit/kern/AGENTS.md` and `kit/solo/.cursorrules` do not apply here). `kit/` is a **template**, not house rules.
- No fact in two places: the tree only in [standard/skelet.md](standard/skelet.md), make targets only in [standard/makefile.md](standard/makefile.md), template files only in `kit/`. Link instead of copying.
- Do not take data, secrets or code from the example projects (GymFreak, DEP2) — only paths, names and structure.
- Do not read, show or commit secrets and `.env`; new variables only in the app's `.env.example`.
- Do not copy anything from `data/raw/` or `data/runtime/` into code, tests, logs or answers.
- Do not rewrite `bron/bronnen.md` or the snapshots in `bron/` (only add).
- Git writes (commit, push, branch cleanup) follow [Work](#work) and [Git](#git). A rejected permission lasts for the rest of the chat.
- No new folder at the root or in `docs/` without asking.
- Do not delete, move, or rewrite a file the user attached or named. If `make check` is red because of that file, say so and stop. Do not make the check green by removing it.
- Do not write chain-of-thought, session transcripts, or working notes into the repo, including `docs/work/specs/`.
- Do not call `mcp__jarvis__indexRepo` (breaks in the bwrap sandbox and leaves stale `.lock` files); if the index is missing, ask the user to run `make index`.
- **`bron/pdfs/` is not in git** (166 MB, see [bron/pdfs/README.md](bron/pdfs/README.md)). Never `git add` that folder.
- **Dirty files (untracked or unstaged changes) that don't belong to the current work must be cleaned up or committed on their own branch and PR.** Before starting any task, run `git status`. For every untracked file or unstaged change, decide: (a) it belongs to real work → commit it (on its own branch if unrelated to this task); (b) it is a temp/log file, including a review run under `tmp/review/`, → leave it or delete it. Do not commit it. Never leave stale dirty files behind — they cause noise in diffs, confuse reviewers, and risk being committed accidentally. The workflow under [Git](#git) handles this: step 2 deletes merged branches, and step 4 stages only task files — but the agent must also check whether existing dirty files predate this task and handle them before editing.

## Work

A question that does not change the repo gets an answer and no spec. A typo, a dead link, or a one-line script fix is the quick fix: no spec. Any other change starts in `docs/work/specs/<slug>.md` before code is edited. The header carries Type (`feat`, `fix`, `docs`, `refactor`, `chore`), Area (`harness`, `packages`, `kit`, `research`, `docs`), and Priority (P0–P3). What those mean: [docs/how-to/work.md](docs/how-to/work.md).

- Same outcome, changed plan: edit the open spec. A different outcome: a new spec, and the old one points at it.
- Update the spec in the same turn as the plan or the code. Status, and what is left. One line under **Changed** when the goal moves.
- One spec, one branch, one PR. Several PRs only when a slice can merge on its own. Several commits on the branch are fine: one per slice, not per file.
- The agent does not merge. The reviewer does. A rejection is a **Review** block on the spec (the verdict and what blocks it) and more commits on the same PR. The full run stays in `tmp/review/`, which git ignores, so it cannot sit untracked under `docs/`. The spec is the working record: status and what changed. It is removed when the pull request merges, and that same step marks the day's log line merged. A decision file is written in the pull request only when the change is a decision, and it stays.
- Opening a PR updates today's `docs/work/logs/YYYY-MM-DD.md` (create it from `_template.md` if it is missing): what landed, the PR link, and what went wrong. One day, one file. Say `open as` until the merge; the runner changes that to `merged as`.

## Git

Default: the agent **reads** git (`status`, `log`, `diff`, `fetch`, `branch`) and **pulls**.

**Permission:**

- An open spec for work the user already asked for: commit, branch, push, open the PR, and run the reviewer. Do not ask "Do you want me to commit?"
- Anything else, ask once at the start of the chat:

> Do you want me to commit?

- **Yes** → for the rest of that chat: commit, branch, push, and delete local branches already merged into another branch, per the workflow below. No second ask per commit.
- **No / no answer yet** → pull only. Do not commit, push or create branches; report the diff and the intended commit message instead.
- A rejection holds for the rest of the chat. Do not ask again, and do not look for a way around it.
- The permission never widens past this repo (`origin` = `git@github.com:Lennaertds/cardine.git`). Another repository = another ask.
- **Cannot ask?** (no approval prompt, or the answerer is unavailable): treat it as **No**.

**Workflow (only with permission — before editing any file):**

1. `git status && git fetch origin && git checkout main && git pull --ff-only origin main`
2. Look before a new branch. `git branch -vv` and `git branch -a`. If a branch already holds this work, check it out and continue there. Then delete local branches already merged into another branch. Skip `main`, `master`, and the branch you will continue on. A branch counts as merged when `git merge-base --is-ancestor <branch> <other>` is true for `main`, `master`, or another local branch that has commits this one does not (`git rev-list --count <branch>..<other>` greater than 0). Its own upstream does not count. `git branch -d <branch>`, then `git fetch --prune`.
3. Only when no existing branch fits: `git checkout -b <type>/<short-kebab-description>` — type is `feat`, `fix`, `refactor`, `docs` or `chore`.
4. Stage only the files of the task (`git add <paths>`), never `git add -A` while untracked logs or temp files exist. Never `git add` `bron/pdfs/`, `.env*` or `data/raw/`.
5. `git commit -m "<type>(<scope>): <imperative summary>"`. Run `make finish` (or `make check`) first; red stays red and is reported, not hidden.
6. `git push -u origin HEAD`. Open a PR with `gh pr create --base main --title "<type>(<scope>): <title>" --body "## Summary…\n## Verification…"`. In the same commit, or a follow-up on the same branch before the reviewer runs, update `docs/work/logs/YYYY-MM-DD.md` with that PR. If `gh` is missing or unauthenticated, give the PR compare URL and the summary instead.
7. Cleanup after a merge: `git checkout main && git pull --ff-only origin main && git branch -d <old-branch>` and `git fetch --prune`. Same merged-branch delete as step 2 for any other local branch already contained in another branch.

**Hard prohibitions — no permission turns these off:**

- **NEVER** commit directly to `main` or `master`, and never `git push origin main`. The one exception is the reviewer runner, after a decision of `merge real`: it may push one commit that only deletes the specs from that pull request and marks that pull request's log line `merged as`.
- **NEVER** `git push --force` / `-f` on a shared branch. `--force-with-lease` only on your own unmerged feature branch after a rebase.
- **NEVER** `git branch -D` (unmerged) without an explicit yes from the user.
- **Never merge your own PR.** The only merge path is a reviewer run below whose Decision block says `merge real`; any other merge — including one you make by hand because "the gate looks green" — is a human's.

**Independent review — the only way a PR lands:**

Two paths, same protocol (`tmp/review/pr<n>.request` → `pr<n>.transcript` → gate → decide → act):

| Path | Command | What produces the transcript | Key location |
|------|---------|-----------------------------|--------------|
| **Automated** | `cardine-review-pr.sh auto <n>` | `llm-gateway-daemon` on the host, called via Unix socket | Host daemon, never enters cage |
| **Manual** | `cardine-review-pr.sh start <n>` | A human opens `cardine-reviewer` sibling in Zed | Sibling's own dsh boot |

### Automated path — `cardine-review-pr.sh auto <n>`

1. After `gh pr create`, run `cardine-review-pr.sh auto <n> [--dry-run]`.
2. The script writes `tmp/review/pr<n>.request` once, reads the PR diff (`gh pr diff`), builds the prompt (the diff is in it; `make check` is not), and sends it to the LLM gateway socket (`$CARDINE_LLM_SOCKET`). The daemon on the host reads `~/.dsh/.env`, calls the DeepInfra API, and returns the model's verdict — the key never enters the cage.
3. The gate (`cardine-review-gate.sh --mode auto`) validates the transcript structure and runs `make check` on the host.
4. `review-decision.sh` decides: `APPROVED` + host gate green + not `--dry-run` → the runner merges (`gh pr merge --squash --delete-branch`); `REJECTED` → the runner posts the findings as a PR comment.
5. Read the exit code (0 merged, 3 approved-but-held, 1 rejected, 2 failed). On `REJECTED`: fix, push, re-run. **Max 2 rounds**, then ask the user.
6. Cleanup: `git checkout main && git pull --ff-only origin main && git branch -d <old-branch> && git fetch --prune`. Also delete any other local branch already merged into another branch, as in workflow step 2.

### Manual path — `cardine-review-pr.sh start <n>`

For when the daemon is not running or a human review is wanted.

1. Start `cardine-review-pr.sh start <n> --wait=900` as a background job. This writes the request file and polls for the transcript.
2. The human opens `DeepSeek Harness (cardine-reviewer)` in Zed (profile installed once with `setup`). The reviewer reads the request and writes the three-block verdict to the transcript.
3–6. Same gate, decision, merge, cleanup as the automated path.

### Common to both paths

- Every run writes its transcript to `tmp/review/pr<n>.run.md` (gitignored). `cardine-review-gate.sh` appends a **Gate** block (tool-call count or auto-mode validation, `make check` on the host), and the runner appends a **Decision** block with the action it took. The spec gets the short rejection, not this file.
- The host gate (`make check`) runs independently of the reviewer and always blocks a merge when red. Read the Decision block, not the STATUS line.
- Prefer `--dry-run` while a PR is still being discussed.

**Mechanism — nobody sees the key.** The key lives in `~/.dsh/.env` (600). dsh reads it at boot; the cage masks that file. The LLM gateway daemon reads it on the host and exposes a socket — the key never enters the cage. A sibling started by Zed reads the key at its own boot. A subagent is a model session inside the running agent — it needs no key but inherits the parent's context and is depth-limited.

- **No separate harness.** The reviewer is the `cardine` profile with one file swapped: `setup` copies its config into `cardine-reviewer` and installs `prompts/cardine-reviewer.AGENTS.md` there.
- **Files are the protocol, not IPC.** Request → transcript → gate → decide → act. The folder is in the repo (`tmp/review/`), not `$XDG_RUNTIME_DIR`: measured 2026-12-11, bash could write the runtime dir but the agent's `read` tool could not see it.
- **No sandbox mode escapes the cage here.** `danger-full-access` is banned repo-wide (generator, checks, docs). Full model: [reviewer.md](docs/architecture/reviewer.md).

**Mechanism (signing and push):** every cage variant of `cardine-bwrap` mounts `~/.ssh` and `~/.gitconfig` read-only and forwards the newest host `ssh-agent` socket that holds a key (a socket without a key is never inherited). The key is passphrase-protected and cannot be decrypted in the cage, so **the agent is required for commit signing as well as push/pull**: `commit.gpgsign=true` + SSH signing means every commit fails without it. The cage prints which agent it forwarded (`cardine-cage: ssh-agent …`); if signing fails, that line is the first thing to read. The prefix is not `bwrap:`: dsh treats that substring as a dead runner and would hide the command's own error. `gh` is logged in; the cage mounts `~/.config/gh/hosts.yml` read-only, so `gh pr create`/`gh api` work but `gh auth login` cannot from the cage. The URL rewrite `url.git@github.com:.insteadOf https://github.com/` is deliberate — leave an `https://` remote alone, git already routes it over SSH.

## Commands — standard

| Goal | Command |
|------|---------|
| Load context (AGENTS.md + rules + backlog in 1 call) | `make context s=<slug>` |
| Check everything (required when `kit/` changes) | `make check` |
| Check + log in one call | `make finish m="what was done"` |
| Dead links only (fast; enough for pure doc changes) | `make links` |
| Read three-place files in one go (`standard` + `sjablonen` + `kit`) | `make trio s=<topic>` |
| Fetch the next free `§` and `P` number | `make next-ids` |
| Assemble and test the kit in `tmp/test-kit/` | `make test-kit` |
| Create a project / put down or remove the bootstrap | `make new DIR=<dir> ARGS="…"` · `make bootstrap[-remove] DIR=<project>` |
| Tag a kit version for cardine-structure | `make tag-kit TAG=v0.1.0` (see [standard/versioning.md](standard/versioning.md)) |

## Commands — lab

| Goal | Command |
|------|---------|
| Read the start context in one go | `make context [s=<slug>]` |
| Finish in one call (`make check` + daily log) | `make finish m="<reason> · <files> · <test> · <rest> · <item>"` |
| Check everything / extended | `make check` · `make check-full` |
| **Full diagnostic** (models, speed, sandbox, tests) | `make doctor` · `cardine-lab doctor` |
| Start locally / work item / ADR | `make dev` · `make spec s=<slug>` · `make adr t="<decision as a sentence>"` |
| Environment status | `make env-status` |

All commands (incl. opt-in `security-scan*`, `obs-*`, `perf-*`, `deps-audit`, `polyglot-check`, `radar-*`, `digest-*`): `make help`.

## Working — speed focus

**Start with** `make context s=<slug>`: shows this AGENTS.md + rules + backlog in one call. Never separate reads. Without `s=` only context + work. Then go straight to the target file.

**Straight to the target file** — no browsing. Open `<folder>/INDEX.md` only if the exact file is unknown: `standard/` (rules), `kit/` (files, map: `kit/README.md`), `sjablonen/` (fill-in guides), `new-project/`, `existing-project/`, `measurement/`, `bron/` (knowledge), `packages/` (lab and structure), `docs/`.

**Do exactly what the prompt says** — no more, no less. If the prompt says "add X to file Y", do that and stop. Do not ask "should I also Z?" unless X breaks without Z. Do not research the architecture, read related docs, or explore unless the prompt explicitly says "investigate" or "design".

**Conclude every turn.** State the cause once. End with what changed, what is blocked, and one next step. The same block a second time is the stop, not a new search.

**Three-place rule** applies only when the prompt specifically asks for kit work: a change to the standard touches `standard/<topic>.md`, the `kit/` file and `sjablonen/<topic>.md`. Start with `make trio s=<topic>` and update them together.

**Shape:** tabs in `Makefile`/`*.mk`. Every doc starts with `# Title`, `> **Role:**` and `> **Not here:**`. **Language: English** — docs, comments, CLI help and error messages ([ADR 0018](docs/decisions/0018-english-is-the-only-project-language.md)); `bron/` stays Dutch.
Principles as `P1`–`P28`, sources as `§n`.

**P28 — mandatory:** a deliberately incomplete delivery in `kit/` or `standard/` gets a section `## Deliberately later` in the affected architecture doc (table: extension · why later · ask when).

### Kind of task — fast decision guide

| Kind | Signals | Do | Don't |
|------|---------|----|-------|
| **Sources** | video, article, `§` | `make next-ids`; record in `bron/bronnen.md` | Don't touch kit without explicit yes |
| **Ideas** | "maybe", brainstorm | 1 short question; record in `bron/inbox.md` | No edits |
| **Kit** | "in the kit", bootstrap | `make trio s=<topic>` | Everything in 3 places then done |
| **Quick fix** | typo, broken link, small script | Fix it, `make check`, done | No context load, no research |
| **Lab** | `packages/`, install, sandbox | `packages/lab/` or `packages/structure/` | `make check` |
| **Diagnostic** | "check X", "why slow", "doctor" | `packages/lab/cardine-speed.sh` | Straight to results |

- **Unclear?** Ask 1 focused question, then wait. Do not guess and do not make big edits.

## Finishing

1. **Bundle in 1 call:** `make finish` (with `m=`) — check + log in one call.
2. Updated `INDEX.md` (or `kit/README.md`) touched by the change.
3. For a new principle or source: an ID via `make next-ids` recorded in `bron/principes.md` or `bron/bronnen-index.md`.
4. Kit slice with deliberate omissions: `## Deliberately later` updated (P28).
5. **If it's a lab diagnostic fix** (speed, sandbox, doctor, model check): no daily log needed, just report the result.
