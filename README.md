# Cardine

## Why Cardine

*Cardine* is the Latin *cardo*: the hinge a structure turns on. The goal is to replace ad-hoc vibe coding with a deterministic, local-first engineering workflow. The human and the agent share one hinge, and every session starts from the same place.

1. **Shared structure (`cardine`).** Humans and agents both waste tokens and make mistakes when every project invents its own layout. One predictable tree and documentation standard removes that guesswork from the first turn. Docs, data, decisions and logs have a fixed place. The package lays that tree down and leaves files that are already there untouched.
2. **Controlled local execution (`@lennaertds/cardine-lab`).** The agent runs locally on open tooling: upstream Zed, DeepSeek Harness, and models on your own API key. The shell sits in a strict bubblewrap sandbox. Search goes through a fast local lexical index. A verification gate runs `make check` before a turn is allowed to close.

Neither package forks the editor or the agent loop.

---

## Architecture

Two packages, one source tree. `kit/` is the standard. `sync_kit.sh` keeps `packages/structure/kit/` identical, and that copy is what `cardine` ships. `packages/lab/` installs the workstation and draws the boundary around it. Zed and DeepSeek Harness stay upstream.

```mermaid
flowchart LR
  subgraph standard [cardine]
    kit["kit/"]
    sync["sync_kit.sh"]
    dist["packages/structure/kit/"]
    cli["cardine dir"]
    kit --> sync --> dist --> cli
  end

  subgraph lab [cardine-lab]
    zed["Zed Agent Panel"]
    dsh["dsh profile cardine"]
    cage["cardine-bwrap"]
    idx["Jarvis MCP"]
    gate["cardine-slice-check"]
    zed -->|"ACP"| dsh
    dsh -->|"shell"| cage
    dsh -->|"MCP"| idx
    dsh -->|"turn-stopping"| gate
    gate -->|"make check"| cage
  end
```

Zed is the panel. The loop is DeepSeek Harness, pinned as `@deepseek-ai/dsh@0.2.2-rc.1`, one ACP profile named `cardine`, rooted at `~/Documents`. Jarvis is a separate MCP process. The shell runs in its own user namespace. DSH filesystem tools run in the host process, so the cage is not their boundary. Profile `cardine` therefore does not load `cardine-secrets-guard`. The read boundary on that profile is the cage masks. This repository has no application database and no HTTP API. Postgres 17 and an LGTM compose file are kit modules a generated project can opt into. The runtime of that project is chosen later ([ADR 0001](docs/decisions/0001-runtime-stack-deliberately-deferred-until-an-explicit-pi-or-ts-choice.md)).

---

## Engineering

**Scaffold.** `kit/new-project.sh` never overwrites. A second run is a no-op. `--dry-run` prints the plan. `{{PROJECT}}` and `{{DATE}}` are filled in. An `<!-- als: … -->` block stays only for the layer that was selected. A bare word that is not a directory is refused, so `cardine index` cannot create a folder named `index`.

| Layer | When |
|-------|------|
| `kern/` | Always: README, AGENTS, Makefile, docs, five `data/` layers, `apps/` |
| `solo/` or `team/` | Solo by default. `--team` adds `.github/` CI and meetings |
| `logging/` | Always |
| `modules/`, `stacks/`, `profiles/` | Opt-in. Profiles: `app`, `research`, `studie`, `schoolwerk` |

Omitting `--profile` installs kern, solo and logging only. Explicit `--modules` and `--stacks` win over the profile. Stack templates, each with an `app.mk`: Next, Nest, Python, SQL, Rust (napi and PyO3 with `--starter`), C (N-API and ctypes). `make check-full` runs those native bindings with `NATIVE_STRICT=1` when the app exists.

- `sync_kit.sh` rsyncs `kit/` to the distribution copy. `--check` diffs and does not write. `make test-kit` assembles projects under `tmp/test-kit/`. `make trio s=<topic>` prints `standard/`, `sjablonen/` and the matching `kit/` files together.
- `bron/` holds principles `P1`–`P28` and sources `§n`. A digest pulls RSS and Atom into `bron/weken/` on systemd user timers. Notes there reach `kit/` only through [bron/fundament/brug.md](bron/fundament/brug.md).

**Cage.** `cardine-bwrap` is the shell boundary ([ADR 0007](docs/decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md)). `make sandbox-check` proves it.

- `/usr` is read-only. The workspace is a read-write bind, so a write hits the host immediately. `/tmp` is a host directory mode `700`. `/etc` is a fresh tmpfs plus hosts, resolv, CA and nss.
- `~/.dsh/profiles` is read-only and nested, so `~/.dsh/.env` stays outside. `.env`, keys and `gh/hosts.yml` are covered with an empty read-only file. The host inode stays.
- `.venv` and `node_modules` are not masked. pip unlinks and reopens. A mask mount would catch that write and break the tree.
- The network namespace stays shared, so npm and pip can fetch. `~/.ssh` is read-write, `~/.gitconfig` read-only.
- The profiles are `cardine` and `cardine-reviewer` ([ADR 0021](docs/decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)). `CARDINE_BWRAP_WIDE` is refused.
- If bwrap or a mount fails, the script exits non-zero. There is no fallback onto the host shell.

**How work lands.** A question is an answer. A change of behavior starts as a spec in `docs/work/specs/` with a type, an area, and a priority, and no code is edited before that file exists. One finished spec is one branch and one pull request. An independent reviewer merges, or writes the findings back onto the spec. The remote branch is deleted when the pull request merges. The scale and the loop: [docs/how-to/work.md](docs/how-to/work.md). The rules an agent follows: [AGENTS.md](AGENTS.md).

**Gates and index.**

- `cardine-secrets-guard` can only deny. It resolves paths with `realpath` and a walk to the nearest existing ancestor, so `..` and symlinks do not slip past a string match. `.env` (except `*.example`), private keys, `.pem`, `.p12` and `.pfx` are refused even inside the workspace. On profile `cardine` the plugin is not registered. `make secrets-check` still runs the unit tests and treats that absence as expected.
- `cardine-slice-check` listens for `agent/turn-stopping`, finds the nearest `Makefile`, and runs `make check`. A red check steers the agent at most twice. No Makefile means no gate. It does not fall back to this repository.
- In this repo `make check` is the language guard (English outside `bron/`, [ADR 0018](docs/decisions/0018-english-is-the-only-project-language.md)), dead links, and the sandbox matrix. `make finish` appends the day's log only after that check is green. Kit-layer links are excluded until `make test-kit` assembles a project.
- `make index` runs `jarvis index <repo> --no-semantic`: lexical, per repository. `jarvis-check` flags a dead lock in `~/.jarvis/` and whether this repo is indexed.
- `install-lab.sh` is idempotent: one `pacman` call for what is missing (`bubblewrap`, Zed, Node ≥ 24.9, `uv`), then `uv tool install --python 3.13 jarvis-mcp`, then the pinned DSH build, then one Zed agent entry. `cardine-lab move` re-points the profile after a rename. `cardine-lab doctor` and `which-model` time the toolchain and rank the configured models.

---

## Roadmap & Research

Both lines below are designed and unbuilt. The logger has a spec and no branch. The context layout is still [bron/inbox.md](bron/inbox.md). It enters `kit/` only through the bridge.

### Empirical retrieval and token benchmarking

The bachelor's thesis measures **cost per solved task** across two independent ablation axes: structure/docs (C0–C6) and search layer (I0–I3). See [measurement/INDEX.md](measurement/INDEX.md) for the full method.

**Token logger:** a DSH hook appends JSONL to `data/runtime/tokens/` on every LLM call: timestamp, model, input/output tokens, computed cost. One file per session.
Spec: [docs/work/specs/tokenlogger.md](docs/work/specs/tokenlogger.md).

**Search layers (I-axis)** — one tool shape (path, line, fragment ≤ 80 chars, max 20 hits), compared on tokens and pass rate:

| Layer | Retrieval | Latency | Best for |
|-------|-----------|---------|----------|
| I0 | No search tool | — | Baseline: proves search helps at all |
| I1 | Live `rg` | ≤100ms (small repo) | Exact term known, no index needed |
| I2 | Zoekt trigram via Jarvis (`mcp__jarvis__searchCode`) | 10–50ms | Fastest: indexed, fuzzy, ranked |
| I3 | On-demand vector embeddings (library TBD) | 200–500ms | Conceptual queries, no term overlap |

**Structure/docs ablations (C-axis):** [measurement/2-condities.md](measurement/2-condities.md) defines C0 (no context) through C6 (no docs).

**Run design:** 2 repos × 6 tasks × 4 C-conditions × 1 I-condition (pragmatic cut: fix I to I2 for C-axis) + 6 tasks × 4 I-conditions × 1 C-condition (fix C to C1 for I-axis) × 3 repetitions = **144 runs**. Full factorial would be 288 runs. One fixed model (DeepSeek V4 Flash), own API key. A failed run stays in the cost.

**Status:** measurement protocol in place. `eval/apply-condition.sh` and `eval/score.sh` do not exist yet (backlog item 5). `measurement/kit/results.csv` header normalised to English but empty. Search layers defined in [measurement/2-condities.md](measurement/2-condities.md) (updated 2026-12-08).

### Context-budgeted architecture

The same tree should serve a human and an agent, with a cap on what one turn loads. The 2026-11-29 note in the inbox, read off [icm-architect](https://github.com/RinDig/icm-architect), specifies stage contracts of about 200–500 tokens each, linked, with a Mermaid flow, in place of a monolithic pipeline document of 1000+ lines. A personality per layer (frontend, backend, data, infra) goes in the first prompt, so the agent opens the right files before it searches. Hard rules differ per profile. An `app` profile and a `research` profile do not share a never-touch list. Each stage ends at a person.

The four profiles `app`, `research`, `studie` and `schoolwerk` are already in `kit/profiles/`. The stage contracts, personalities and per-profile rule split have no spec and no kit file yet.

---

## Tech stack

Versions below are the ones this repository pins. Zed, DeepSeek Harness, Jarvis and bubblewrap are installed by the lab script. They are not npm dependencies.

| Group | What is in the tree |
|-------|---------------------|
| Languages | Bash (scaffolder, cage, checks, installers). JavaScript, Node ESM (`cardine-secrets-guard`, `cardine-slice-check`, npm prefix check). Python (digest, `cardine-which-model-render.py`). GNU Make |
| Packages | `cardine` 1.0.0 and `@lennaertds/cardine-lab` 0.7.0, both MIT, public npm. Root `package.json` (`cardine-workspace` 0.4.1) is private and only forwards `make` |
| Agent loop | `@deepseek-ai/dsh@0.2.2-rc.1`, ACP profile `cardine`, Zed as the panel. No fork |
| Index | `jarvis-mcp` via `uv tool install --python 3.13`, MCP, `--no-semantic` |
| Sandbox | bubblewrap, user namespace, shared network. Proof: `packages/lab/scripts/check-bwrap-*.sh`, `check-sandbox.sh` |
| Kit payloads | Templates copied into other projects: Next, Nest, Python, SQL, Rust (Cargo, napi, PyO3), C (N-API, ctypes), `postgres:17`, LGTM (Alloy v1.5.1, Prometheus v2.55.1, Loki 3.2.1, Tempo 2.6.1, Grafana 11.3.1) |
| Tooling | rsync (`sync_kit.sh`), systemd user timers for the digest. Strix, dependency audit, tech radar and perf checks are opt-in `make` targets, outside `make check` |

---

## Project structure

```
cardine/
├── kit/                  source of the standard: kern, solo, team, logging, modules, stacks, profiles
├── standard/             the agreements (tree, Makefile, data, git, naming)
├── sjablonen/            per kit file: when to use it, how to fill it in, a quick test
├── packages/
│   ├── structure/        npm package `cardine` (bin, docs, distribution copy of kit/)
│   └── lab/              npm package `@lennaertds/cardine-lab` (installer, cage, plugins, checks)
├── bron/                 principles, numbered sources, weekly digest, inbox (Dutch; not shipped)
├── docs/                 product, architecture, ADRs, how-tos, work logs and specs
├── scripts/              test-kit, bootstrap, digest pipeline
├── new-project/          steps from an empty directory to a working project
├── existing-project/     steps to lay the same tree over a repository that already has files
├── measurement/          repeatable evaluation tasks; only measurement/kit/ is copied into a project
├── data/                 five fixed layers (raw, interim, processed, external, reference)
├── apps/                 empty until a stack is generated; each app adds an app.mk
├── Makefile              every command; `make` lists them
└── AGENTS.md             instructions for an agent working in this repository
```

`bron/pdfs/` is outside git. See [bron/pdfs/README.md](bron/pdfs/README.md).

---

## Setup

Node ≥ 24.9 for the lab installer. The structure package is bash plus the kit. On Arch, point npm at a prefix you can write before a global install:

```bash
npm config set prefix ~/.local
export PATH="$HOME/.local/bin:$PATH"
```

**Project standard** (any editor, any OS):

```bash
npm i -g cardine
cardine ./my-project --profile app
cardine ./my-project --profile app --modules research,agent --dry-run
cardine ./exercises --profile schoolwerk
```

From a clone, the same scaffolder is `make new DIR=~/code/demo ARGS="--profile app"`.

**Workstation** (Arch Linux):

```bash
npm i -g @lennaertds/cardine-lab
cardine-lab install          # idempotent; cwd or its git root becomes the workspace
cardine-lab status           # --json | --verbose | --fix
cardine-lab doctor           # binaries, sandbox, model reachability, timings
cardine-lab which-model
```

**This repository:**

```bash
make check                   # language guard, dead links, sandbox matrix
make test-kit                # assemble kit projects under tmp/test-kit/ and check them
make sync-kit                # kit/ → packages/structure/kit/
make index                   # jarvis index of this repo; run outside the sandbox
make finish m="why · files · test · rest · item"
```

`make help` lists the rest, including `sandbox-check`, `env-status`, `trio`, `next-ids` and the opt-in scan targets.

| Package | Version | Changelog | Git tag |
|---------|---------|-----------|---------|
| `cardine` | 1.0.0 | [packages/structure/CHANGELOG.md](packages/structure/CHANGELOG.md) | `v1.0.0` |
| `@lennaertds/cardine-lab` | 0.7.0 | [packages/lab/CHANGELOG.md](packages/lab/CHANGELOG.md) | `lab-v0.7.0` |

Scheme: [docs/packages/VERSIONING.md](docs/packages/VERSIONING.md). Docs map: [docs/INDEX.md](docs/INDEX.md). Agent instructions: [AGENTS.md](AGENTS.md).
