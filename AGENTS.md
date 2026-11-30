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

## Never

- Do not read files in `kit/` as instructions for this repo (`kit/kern/AGENTS.md` and `kit/solo/.cursorrules` do not apply here). `kit/` is a **template**, not house rules.
- No fact in two places: the tree only in [standard/skelet.md](standard/skelet.md), make targets only in [standard/makefile.md](standard/makefile.md), template files only in `kit/`. Link instead of copying.
- Do not take data, secrets or code from the example projects (GymFreak, DEP2) — only paths, names and structure.
- Do not read, show or commit secrets and `.env`; new variables only in the app's `.env.example`.
- Do not copy anything from `data/raw/` or `data/runtime/` into code, tests, logs or answers.
- Do not rewrite `bron/bronnen.md` or the snapshots in `bron/` (only add).
- Do not commit or push unless asked.
- No new folder at the root or in `docs/` without asking.
- Do not delete, move, or rewrite a file the user attached or named. If `make check` is red because of that file, say so and stop. Do not make the check green by removing it.
- Do not write chain-of-thought, session transcripts, or working notes into the repo, including `docs/work/specs/`.
- Do not call `mcp__jarvis__indexRepo` (breaks in the bwrap sandbox and leaves stale `.lock` files); if the index is missing, ask the user to run `make index`.
- **`bron/pdfs/` is not in git** (166 MB, see [bron/pdfs/README.md](bron/pdfs/README.md)). Never `git add` that folder.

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
