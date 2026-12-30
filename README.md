# Cardine

Cardine is a local-first hinge between a developer and an AI coding agent: one fixed project tree, a sandboxed workstation and a measurement plan for how agents find their way through a repository.

## Why I started this

Ad-hoc vibe coding treats every chat as a fresh start. The agent has no stable map of the repo, so it rereads files, fills the context window and spends tokens rediscovering what a previous session already knew. Two runs of the same task are hard to compare. An agent with an unconstrained shell can also reach files and secrets it should never see.

I started Cardine to replace that with a workflow a person and an agent can both repeat.

## Why the name

*Cardine* is the Latin ablative of *cardo*: the hinge a gate, a city, or a structure turns on. Here the hinge is the shared starting point between the human and the agent. The editor and the model can change. The structure they meet should not.

## Goal and approach

The goal is a deterministic project layout with lower token overhead and local-first tooling another machine can reproduce. The approach is three pieces:

1. A scaffolder that lays down the same tree in every project.
2. A workstation that runs the agent locally, with the shell inside a bubblewrap sandbox and the model on your own API key.
3. A bachelor's-thesis measurement plan that compares retrieval layers and records cost per solved task.

The structure package works with any editor. The measured lab path is Arch Linux with Zed and DeepSeek Harness. Neither package forks the editor or the agent loop.

---

## Technical Architecture & Deep Dive

Two npm packages share one source tree. `kit/` is the standard. `packages/structure/sync_kit.sh` keeps `packages/structure/kit/` identical and that copy is what `cardine` ships. `packages/lab/` installs the workstation and draws the boundary around it. Zed and DeepSeek Harness stay upstream.

This repository has no application database and no HTTP API. Postgres 17 and an LGTM compose file are kit modules a generated project can opt into. The runtime of that project is chosen later ([ADR 0001](docs/decisions/0001-runtime-stack-deliberately-deferred-until-an-explicit-pi-or-ts-choice.md)).

### Architecture overview

```mermaid
flowchart TB
  human[Developer]
  zed[Zed Agent Panel]
  dsh["dsh --profile cardine"]
  kit["cardine / kit"]
  jarvis[Jarvis MCP]
  cage[cardine-bwrap]
  gate[cardine-slice-check]
  meas[measurement protocol]

  human --> zed
  human --> kit
  zed -->|ACP| dsh
  dsh -->|MCP search| jarvis
  dsh -->|shell| cage
  dsh -->|turn-stopping| gate
  gate -->|make check| cage
  dsh -.->|planned eval runs| meas
```

Zed is the panel. The loop is DeepSeek Harness, pinned as `@deepseek-ai/dsh@0.2.2-rc.1`, one ACP profile named `cardine`, rooted at `~/Documents`. Jarvis is a separate MCP process. The shell runs in its own user namespace. DSH filesystem tools run in the host process, so the cage is not their boundary. Profile `cardine` does not load `cardine-secrets-guard`; that plugin's allowlist refuses paths outside the session cwd. The read boundary on that profile is the cage masks. Details: [docs/architecture/agent-environment.md](docs/architecture/agent-environment.md), [docs/architecture/dsh-sandbox.md](docs/architecture/dsh-sandbox.md).

The token logger and the eval run-loop are specified and not built. The diagram's dashed edge is that gap.

### Packages and components

| Path | What it does |
|------|----------------|
| `kit/` | Source of the project standard: `kern`, `solo`, `team`, `logging`, modules, stacks, profiles |
| `standard/` | The agreements: tree, Makefile, data, git, naming |
| `sjablonen/` | Per kit file: when to use it, how to fill it in, a quick test |
| `packages/structure/` | npm package `cardine` ([package.json](packages/structure/package.json) 1.0.1): CLI, docs, distribution copy of `kit/` |
| `packages/lab/` | npm package `@lennaertds/cardine-lab` ([package.json](packages/lab/package.json) 0.8.0): installer, cage, plugins, checks, model list |
| `bron/` | Principles `P1`–`P28` and sources `§n` (Dutch; not shipped) |
| `docs/` | Product, architecture, ADRs, how-tos, work logs and specs |
| `measurement/` | Repeatable evaluation tasks and the thesis protocol |
| `scripts/` | test-kit, bootstrap, digest pipeline |
| `new-project/`, `existing-project/` | Steps to lay the tree down on an empty or existing repo |
| `Makefile` | Every command; `make` lists them |
| `AGENTS.md` | Instructions for an agent working in this repository |

`bron/pdfs/` is outside git. See [bron/pdfs/README.md](bron/pdfs/README.md).

**Scaffold.** `kit/new-project.sh` never overwrites. A second run is a no-op. `--dry-run` prints the plan. `{{PROJECT}}` and `{{DATE}}` are filled in. A bare word that is not a directory is refused, so `cardine index` cannot create a folder named `index`.

| Layer | When |
|-------|------|
| `kern/` | Always: README, AGENTS, Makefile, docs, five `data/` layers, `apps/` |
| `solo/` or `team/` | Solo by default. `--team` adds `.github/` CI and meetings |
| `logging/` | Always |
| `modules/`, `stacks/`, `profiles/` | Opt-in. Profiles: `app`, `research`, `studie`, `schoolwerk` |

Omitting `--profile` installs kern, solo and logging only. Explicit `--modules` and `--stacks` win over the profile.

### Retrieval and benchmark methodology

The lab path today searches through Jarvis as MCP ([ADR 0006](docs/decisions/0006-the-agent-searches-via-jarvis-as-mcp-zed-search-and-lsp-stay-with-the-editor.md)). `make index` runs `jarvis index <repo> --no-semantic`: a lexical Zoekt index, per repository. The thesis design compares four search layers behind one tool shape (path, line, fragment, hit cap). Those four backends are not yet switchable in code.

| Layer | Retrieval | Status in this tree |
|-------|-----------|---------------------|
| I0 | No search tool | Defined in [measurement/2-condities.md](measurement/2-condities.md); not a runnable condition yet |
| I1 | Live `rg` | Same |
| I2 | Zoekt trigram via Jarvis | The lab install path; I2 as an isolated eval backend is not wired |
| I3 | On-demand vector embeddings | Library still open |

A second axis ablates structure and docs: C0 (no agent context) through C6 (no docs). Method: [measurement/INDEX.md](measurement/INDEX.md).

**What is logged today.** `measurement/kit/results.csv` has an English header and no rows. `measurement/kit/tasks.yaml` still mixes English and Dutch keys. `eval/apply-condition.sh` and `eval/score.sh` do not exist. The token logger ([spec](docs/work/specs/tokenlogger.md)) is meant to append JSONL to `data/runtime/tokens/` on every LLM call; that hook is not in the tree. Cache-hit logging is a later backlog item. No thesis runs have been recorded here, so this README reports no pass rates, token totals or cache figures.

**Planned run design** (from the protocol, not from results): 2 repos × 6 tasks × 4 search layers × 3 repetitions, with a pragmatic cut that also measures the C-axis, totalling 144 runs. One fixed model, own API key. A failed run stays in the cost per solved task. Full factorial would be 288 runs. See [measurement/2-condities.md](measurement/2-condities.md) and [measurement/3-protocol.md](measurement/3-protocol.md).

### Sandboxing and reproducibility

`cardine-bwrap` is the shell boundary ([ADR 0007](docs/decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md)). `make sandbox-check` proves it.

- `/usr` is read-only. The workspace is a read-write bind, so a write hits the host immediately. `/tmp` is a host directory mode `700`. `/etc` is a fresh tmpfs plus hosts, resolv, CA and nss.
- `~/.dsh/profiles` is read-only and nested, so `~/.dsh/.env` stays outside the agent's reach as a readable secret. Inside the cage that file is an empty read-only mask. `.env` and key files in the workspace are covered the same way. The host inode stays.
- `.venv` and `node_modules` are not masked. pip unlinks and reopens. A mask mount would catch that write and break the tree.
- The network namespace stays shared, so npm and pip can fetch. `~/.ssh` and `~/.gitconfig` are read-only. Commit signing and push use a forwarded host `ssh-agent` socket that holds a key.
- The profiles are `cardine` and `cardine-reviewer` ([ADR 0021](docs/decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)). `CARDINE_BWRAP_WIDE` is refused.
- If bwrap or a mount fails, the script exits non-zero. There is no fallback onto the host shell.

`install-lab.sh` is idempotent: it installs what is missing (`bubblewrap`, Zed, Node ≥ 24.9, `uv`), then `uv tool install --python 3.13 jarvis-mcp`, then the pinned DSH build, then one Zed agent entry. `cardine-lab move` re-points the profile after a rename. `cardine-lab doctor` and `which-model` time the toolchain and rank the configured models. The model list lives in [`packages/lab/models.yml`](packages/lab/models.yml); the default id is `deepseek-ai/DeepSeek-V4.1-Flash-1214`.

`cardine-slice-check` listens for `agent/turn-stopping`, finds the nearest `Makefile` and runs `make check`. A red check steers the agent at most twice. No Makefile means no gate.

A change of behaviour starts as a spec in `docs/work/specs/`. One finished spec is one branch and one pull request. An independent reviewer merges or writes the findings back onto the spec. The loop: [docs/how-to/work.md](docs/how-to/work.md).

### Goals

The current priority is the bachelor's thesis: cost per solved task across four search layers (I0–I3). Preparation has to exist before the first measurement run. The full open list is [docs/work/BACKLOG.md](docs/work/BACKLOG.md).

**Bachelor thesis**

1. [Token logger](docs/work/specs/tokenlogger.md) — per-turn and per-session token counts in `data/runtime/tokens/`. Nothing else that measures cost can start without it.
2. A healthy Jarvis install — `make install-lab`, `make index`, `make env-status`. The I2 trigram backend needs it.
3. Four search backends behind one tool output — I0 none, I1 live `rg`, I2 Zoekt via Jarvis, I3 on-demand embeddings (library still open).
4. Eval run-loop — `eval/apply-condition.sh` and `eval/score.sh`, which the protocol already names and the tree does not yet contain.
5. Cache-hit logging, JSONL-to-CSV analysis, and a relevant-file score, then the planned 144 runs.

<details>
<summary>Next to the thesis (full roadmap)</summary>

Lab and harness

- [Lab and structure test round](docs/work/specs/lab-and-structure-test-round.md) — install and fix `cardine` and `@lennaertds/cardine-lab` on a clean machine before adding features.
- [Pin updates](docs/work/specs/pin-updates.md) — one place to bump DeepSeek Harness and Zed, ship a new lab package, and let a user add a model without waiting for that release.
- [Sandbox levels](docs/work/specs/sandbox-levels.md) — the user switches named cage levels; every level still runs the shell inside `cardine-bwrap`.
- [Agent work loop](docs/work/specs/agent-work.md) — spec before code, one pull request per finished branch, rejection written back on the spec.
- [Agent view](docs/work/specs/agent-view.md) — agents see other running agents, so one does not start `make check` while another is still changing code.
- A new Zed thread sees `mcp__jarvis__searchCode`. The mount is in place; a thread from before the insert is not.
- [Lab on macOS](docs/work/specs/lab-macos.md) and [lab on other Linux](docs/work/specs/lab-other-linux.md) — behind the thesis.
- [ICM architect](docs/work/specs/icm-architect.md) — parked: study is done; remaining kit work waits for the bachelorproef and an explicit yes.
- [Package READMEs](docs/work/specs/fix-readmes.md) — bring the package READMEs in line with the tree.

MCP

- [MCP roadmap](bron/fundament/agents/mcp-roadmap.md) — learning path and the later product pieces.
- [MCP server for structure and docs](docs/work/specs/mcp-server-structuur-en-docs.md) — the agent fetches the rule that applies, without walking the tree.
- [MCP server for external systems](docs/work/specs/mcp-server-extern.md) — which outside servers are useful, and which to write.
- [MCP server for measurement](docs/work/specs/mcp-server-measurement.md) — token use, run progress, and check status, after the token logger exists.
- [MCP server kit template](docs/work/specs/mcp-server-kit-sjabloon.md) — a reusable server example in the kit, with `--with-mcp`.
- [cardine-mcp-gateway](docs/work/specs/cardine-mcp-gateway.md) — one proxy in front of several MCP servers, with routing, auth, audit, and rate limiting.
- [cardine-mcp-security-scanner](docs/work/specs/cardine-mcp-security-scanner.md) — tool poisoning, prompt injection, fuzzing, permission audit.
- [cardine-mcp-monitor](docs/work/specs/cardine-mcp-monitor.md) — latency, token cost, errors, and usage per tool or server.
- [@cardine/mcp-provider SDK](docs/work/specs/cardine-mcp-provider-sdk.md) — TypeScript SDK with OAuth, sampling, rate limiting, and audit.
- [MCP enterprise template](docs/work/specs/cardine-mcp-enterprise-template.md) — kit template for production server, gateway, and security scan.

Later research and product

- Vector search library for I3, then observability after the token logger. Cloud deploy stays a separate project.
- A5 harness × model matrix, after the thesis keeps one model fixed.

</details>

### Quick start

`cardine` and `@lennaertds/cardine-lab` ship with zero npm dependencies. npm is only the install channel. The structure package is bash plus the kit. The lab path needs Node ≥ 24.9 on the machine because DeepSeek Harness and the lab plugins (`cardine-slice-check`, `cardine-secrets-guard`) run on Node; `install-lab.sh` installs it when it is missing. On Arch, point npm at a prefix you can write before a global install:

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

From a clone, the same scaffolder is `make new DIR=~/code/demo ARGS="--profile app"`. Use `./name` or a path: a bare word that is not an existing directory is refused.

**Workstation** (Arch Linux):

```bash
npm i -g @lennaertds/cardine-lab
cardine-lab install          # idempotent; cwd or its git root becomes the workspace
cardine-lab status           # --json | --verbose | --fix
cardine-lab doctor           # binaries, sandbox, model reachability, timings
cardine-lab which-model
```

Put the API key in `~/.dsh/.env` yourself. The installer creates the file and does not overwrite an existing key. How-to: [docs/how-to/zed-dsh.md](docs/how-to/zed-dsh.md).

**This repository:**

```bash
make check                   # language guard, dead links, sandbox matrix
make test-kit                # assemble kit projects under tmp/test-kit/ and check them
make sync-kit                # kit/ → packages/structure/kit/
make index                   # jarvis index of this repo; run outside the sandbox
make finish m="why · files · test · rest · item"
```

`make help` lists the rest, including `sandbox-check`, `env-status`, `trio`, `next-ids` and the opt-in scan targets.

Versions below are the ones already in the package manifests on `main`. This README was behind those files.

| Package | Version | Manifest | Changelog | Git tag |
|---------|---------|----------|-----------|---------|
| `cardine` | 1.0.1 | [packages/structure/package.json](packages/structure/package.json) | [packages/structure/CHANGELOG.md](packages/structure/CHANGELOG.md) | `v1.0.1` |
| `@lennaertds/cardine-lab` | 0.8.0 | [packages/lab/package.json](packages/lab/package.json) | [packages/lab/CHANGELOG.md](packages/lab/CHANGELOG.md) | `lab-v0.8.0` |

Scheme: [docs/packages/VERSIONING.md](docs/packages/VERSIONING.md). Docs map: [docs/INDEX.md](docs/INDEX.md). Agent instructions: [AGENTS.md](AGENTS.md). License: [MIT](LICENSE).

Lennaert De Schepper

https://www.linkedin.com/in/lennaert-de-schepper-b40649334/
