# Cardine — agent instructions

> **Role:** this is one repo with two kinds of work — the **standard** (kit, sources,
> sjablonen) and the **lab/packages**. Read the right section.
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
- Git writes (commit, push, branch cleanup) only after the user's "Do you want me to commit?" permission — see [Git](#git). A rejected permission lasts for the rest of the chat.
- No new folder at the root or in `docs/` without asking.
- Do not delete, move, or rewrite a file the user attached or named. If `make check` is red because of that file, say so and stop. Do not make the check green by removing it.
- Do not write chain-of-thought, session transcripts, or working notes into the repo, including `docs/work/specs/`.
- Do not call `mcp__jarvis__indexRepo` (breaks in the bwrap sandbox and leaves stale `.lock` files); if the index is missing, ask the user to run `make index`.
- **`bron/pdfs/` is not in git** (166 MB, see [bron/pdfs/README.md](bron/pdfs/README.md)). Never `git add` that folder.

## Git

Default: the agent **reads** git (`status`, `log`, `diff`, `fetch`) and **pulls**. Everything that writes history needs permission.

**Permission — ask once, at the start of the chat:**

> Do you want me to commit?

- **Yes** → for the rest of that chat: commit, branch, push and clean up your own merged branches per the workflow below. No second ask per commit.
- **No / no answer yet** → pull only. Do not commit, push or create branches; report the diff and the intended commit message instead.
- A rejection holds for the rest of the chat. Do not ask again, and do not look for a way around it.
- The permission never widens past this repo (`origin` = `git@github.com:Lennaertds/cardine.git`). Another repository = another ask.
- **Cannot ask?** (no approval prompt, or the answerer is unavailable): treat it as **No**.

**Workflow (only with permission — before editing any file):**

1. `git status && git fetch origin && git checkout main && git pull --ff-only origin main`
2. `git checkout -b <type>/<short-kebab-description>` — type is `feat`, `fix`, `refactor`, `docs` or `chore`.
3. Stage only the files of the task (`git add <paths>`), never `git add -A` while untracked logs or temp files exist. Never `git add` `bron/pdfs/`, `.env*` or `data/raw/`.
4. `git commit -m "<type>(<scope>): <imperative summary>"`. Run `make finish` (or `make check`) first; red stays red and is reported, not hidden.
5. `git push -u origin HEAD`. Open a PR with `gh pr create --base main --title "<type>(<scope>): <title>" --body "## Summary…\n## Verification…"`; if `gh` is missing or unauthenticated, give the PR compare URL and the summary instead.
6. Cleanup after a merge: `git checkout main && git pull --ff-only origin main && git branch -d <old-branch>` and `git fetch --prune`.

**Hard prohibitions — no permission turns these off:**

- **NEVER** commit directly to `main` or `master`, and never `git push origin main`.
- **NEVER** `git push --force` / `-f` on a shared branch. `--force-with-lease` only on your own unmerged feature branch after a rebase.
- **NEVER** `git branch -D` (unmerged) without an explicit yes from the user.
- **Never merge your own PR.** The only merge path is a reviewer run below whose Decision block says `merge real`; any other merge — including one you make by hand because "the gate looks green" — is a human's.

**Independent review — the only way a PR lands:**

1. After `gh pr create`, hand the PR number to the reviewer and nothing else. From your terminal (setup once: `… setup`): `cardine-review-pr.sh <n>`. The agent cannot start it from the cage; it uses the sibling (below): `cardine-review-pr.sh request <n>`, then the Zed reviewer answers, then `cardine-review-pr.sh from-transcript <n>`.
2. The reviewer starts from zero: **another process**, no chat history, no summary from the author, and its **own instructions** — `~/.dsh/profiles/cardine-reviewer/AGENTS.md` (installed from `packages/lab/prompts/cardine-reviewer.AGENTS.md` by `setup`), so it never reads this file as its role. It reads `gh pr diff` against the PR's own base and must show evidence: every finding is `<path>:<line> — claim — command + exit code`, and any gate claim is a real `make check` transcript, else `gate: not run`. It answers `STATUS: APPROVED | …` or `STATUS: REJECTED | …` — **it never merges.**
3. The runner decides, not the reviewer (`review-decision.sh`, a pure function): `APPROVED` + host gate green + not `--dry-run` → **the runner merges** (`gh pr merge --squash --delete-branch`); `REJECTED` → the runner posts the findings as a PR comment and the PR stays open. On `REJECTED`: read it, fix on the same branch, push, and run the reviewer again. **Max 2 rounds**; then stop and ask the user.
4. Cleanup after a merge: `git checkout main && git pull --ff-only origin main && git branch -d <old-branch>` and `git fetch --prune`.
5. The reviewer uses the same GitHub account, so "approve" is never a formal GitHub review — it is the merge itself (or a comment). The branch ruleset must not require an approval from another account, or the reviewer cannot merge.

Prefer `--dry-run` while a PR is still being discussed: it never merges and answers `APPROVED`/`REJECTED`. Every run writes its transcript to `docs/work/reviews/<timestamp>-pr<n>.md`; `cardine-review-gate.sh` appends a **Gate** block (tool-call count, `make check` on the host), and the runner appends a **Decision** block with the action it took. An `APPROVED` with 0 tool calls is a fiction and blocks the merge (measured on PR #6), so the host gate — not the reviewer's word — is what lets a merge through. Read the Decision block, not the STATUS line, to know what happened.

**Mechanism — the reviewer is a sibling, and nobody sees the key.** The key lives in `~/.dsh/.env` (600). dsh reads it **at boot**; the cage masks that file with an empty read-only tmpfs, so neither the agent nor any process it spawns ever sees the value. That is the point, and it is why a *child* of the agent can never be a reviewer — it would boot keyless.

- **Zed starts the sibling:** the `DeepSeek Harness (cardine-reviewer)` entry in `agent_servers` runs `dsh --profile cardine-reviewer` (uncaged: `danger-full-access`, no runner; read-only by profile — `write/edit/applyPatch: false`). It boots like the agent's own server and reads `.env` itself.
- **Files are the protocol, not IPC.** `cardine-review-pr.sh request <n>` writes `tmp/review/pr<n>.request` (gitignored); the sibling does what it says and writes `tmp/review/pr<n>.transcript`; `cardine-review-pr.sh from-transcript <n>` runs the gate and the decision. The agent can write and read that folder from the cage; the sibling on the host can too.
- **`review <n>`** is the one-shot path for a shell that *can* write `~/.dsh` (your terminal): it starts the reviewer inline. It cannot run from inside the cage — the dsh boot writes `cordis.yml` into the profile dir.
- The repo is `tmp/review`, not `$XDG_RUNTIME_DIR`: measured 2026-12-11, bash could write the runtime dir but the agent's `read` tool could not see it.

**Mechanism (signing and push):** every cage variant of `cardine-bwrap` mounts `~/.ssh` and `~/.gitconfig` read-only and forwards the newest host `ssh-agent` socket that holds a key (a socket without a key is never inherited). The key is passphrase-protected and cannot be decrypted in the cage, so **the agent is required for commit signing as well as push/pull**: `commit.gpgsign=true` + SSH signing means every commit fails without it. The cage prints which agent it forwarded (`cardine-bwrap: ssh-agent …`); if signing fails, that line is the first thing to read. `gh` is logged in; the cage mounts `~/.config/gh/hosts.yml` read-only, so `gh pr create`/`gh api` work but `gh auth login` cannot from the cage. The URL rewrite `url.git@github.com:.insteadOf https://github.com/` is deliberate — leave an `https://` remote alone, git already routes it over SSH.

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
