# Cardine

> **Role:** engineering overview of the project standard and the local agent workstation.
> **Not here:** fill-in guides per file ([sjablonen/](sjablonen/INDEX.md)), the decision record ([docs/decisions/](docs/decisions/)).

Agents lose the thread when every repository invents its own tree: docs, data, decisions and logs land in different places, and each session starts by guessing. Cardine fixes that with one fixed tree, laid down by an idempotent scaffolder, plus a local workstation that runs the agent shell inside a bubblewrap cage and searches code through a lexical index. The standard is the npm package `cardine`. The workstation is `@lennaertds/cardine-lab`. Neither package forks the editor or the agent loop.

---

## Architecture

Two packages, one source tree. `kit/` is the standard. `packages/structure/kit/` is the copy that ships inside `cardine`, kept identical by `sync_kit.sh`. `packages/lab/` installs and constrains the workstation. Upstream Zed and DeepSeek Harness stay upstream.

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

On the lab path the editor is upstream Zed. The agent loop is DeepSeek Harness, pinned in `install-lab.sh` as `@deepseek-ai/dsh@0.2.2-rc.1`, started as one ACP profile named `cardine` and rooted at `~/Documents`. Zed's own agent stays unused. Code search is a separate process: Jarvis, reached over MCP. The shell does not run on the host. `cardine-bwrap` starts it in its own user namespace. Filesystem tools inside DSH run in the host process, so the cage is not their boundary. The cardine profile does not register `cardine-secrets-guard` for that reason. Its allowlist is the session cwd, which conflicts with a root on `~/Documents`. The read boundary on this profile is the cage masks.

There is no application database and no HTTP API in this repository. Postgres 17 and an LGTM compose file exist only as kit modules a generated project can opt into. The runtime of a generated app is chosen later, per project, and is not fixed here ([ADR 0001](docs/decisions/0001-runtime-stack-deliberately-deferred-until-an-explicit-pi-or-ts-choice.md)).

---

## Engineering

**Scaffold, not a generator that overwrites.** `kit/new-project.sh` copies layers into a target directory and leaves existing files alone. A second run is a no-op. `--dry-run` prints the plan. `{{PROJECT}}` and `{{DATE}}` are substituted. A block between `<!-- als: … -->` stays only when that layer, module or stack was selected. A bare word that is not a path and not an existing directory is refused, so `cardine index` cannot create a project folder named `index`.

Layers, in order:

| Layer | When |
|-------|------|
| `kern/` | Always. `README.md`, `AGENTS.md`, `Makefile`, docs tree, `data/` in five layers, `apps/` |
| `solo/` or `team/` | Solo by default. `--team` adds `.github/` CI and the meetings module |
| `logging/` | Always. Topic-centred logs |
| `modules/<name>` | `--modules`, or whatever the profile lists |
| `stacks/<stack>` | `--stacks`, after that stack's generator has created the app directory |
| `profiles/<name>.profile` | `--profile app\|research\|studie\|schoolwerk` |

Omitting `--profile` installs kern, solo and logging only. The `app` profile is not implied. Explicit `--modules` and `--stacks` win over the profile file.

Stacks shipped as templates, each with an `app.mk` the project Makefile includes: Next (`apps/web`), Nest (`apps/api`), Python (`apps/analytics`), SQL (`apps/pipeline`), Rust (`apps/native`, napi and PyO3 when `--starter` is set), C (`apps/native-c`, N-API and ctypes). `make check-full` runs those native bindings with `NATIVE_STRICT=1` when the app is present, and skips them when it is not.

**Distribution copy.** `packages/structure/sync_kit.sh` rsyncs `kit/` onto `packages/structure/kit/` and drops a `COMMIT` file if one is present. `--check` is a diff with no write. `make test-kit` assembles projects from the kit under `tmp/test-kit/` and checks them. `make trio s=<topic>` prints the three places of one topic: `standard/<topic>.md`, `sjablonen/<topic>.md`, and the matching files under `kit/`.

**Cage.** `cardine-bwrap` is the shell boundary ([ADR 0007](docs/decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md)).

- `/usr`, `/lib*`, `/bin` are read-only, so `node`, `make` and `rg` run.
- The workspace is a read-write `--bind`. A write lands on the host immediately.
- `/tmp` is a host directory mode `700`, not a tmpfs, so `make` and Node can hand off a temp file.
- `/etc` is a fresh tmpfs plus hosts, resolv, CA and nss.
- `jarvis-server` is the only extra binary bind-mounted.
- `~/.dsh/profiles` is read-only and nested, so `~/.dsh/.env` stays outside the cage.
- `.env`, keys and `gh/hosts.yml` inside the mounted tree are covered with an empty read-only file. The host inode is unchanged.
- `.venv`, `venv`, `site-packages` and `node_modules` are not masked. pip unlinks a file and opens it again. Under a mask mount that write hits the mask, and a later `rm -rf .venv` stops halfway.
- The network namespace stays shared with the host, so npm and pip can fetch.
- `~/.ssh` is read-write and `~/.gitconfig` is read-only, so commit and push work from the agent shell.
- `CARDINE_BWRAP_WIDE` and `--profile cardine` are mutually exclusive. The wrapper refuses to combine them ([ADR 0020](docs/decisions/0020-the-wide-profile-gets-a-wider-cage-and-read-open-secrets.md)).
- If a mount cannot be created, or bwrap fails, the script exits non-zero. There is no fallback onto the host shell.

`make sandbox-check` runs the proof matrix: route by direction, the narrow cage, and the wide cage. Wide mode opens `$HOME` and keeps secrets read-open and write-closed.

**Filesystem tools.** `cardine-secrets-guard` is a DSH pre-execute plugin. It can only deny. Paths are resolved with `realpath` and a walk to the nearest existing ancestor, so `..`, symlinks and not-yet-created files cannot slip past a string match. `.env` (except `*.example`), private keys, `.pem`, `.p12` and `.pfx` are refused even inside the workspace. On profile `cardine` the plugin is intentionally not registered. `make secrets-check` still runs its unit tests and treats that absence as expected for this profile.

**Turn gate.** `cardine-slice-check` listens for `agent/turn-stopping`, walks up from the session cwd to the nearest `Makefile`, and runs `make check` there. A red check steers the agent at most twice. No Makefile above the cwd means no gate. The check does not fall back to this repository, which used to make another repo's files look green or red for the wrong reason.

**`make check` in this repo** is the language guard, dead-link check, and `sandbox-check`. The language guard ([ADR 0018](docs/decisions/0018-english-is-the-only-project-language.md)) fails on Dutch outside `bron/` and historical files. `make finish m="…"` runs that check and only then appends a line under `## Done` in the day's log. `make links` is the dead-link check alone. Kit layers are excluded from it: their links resolve only after a project is assembled, which is what `make test-kit` covers.

**Index.** `make index` runs `jarvis index <repo> --no-semantic`. The index is lexical and per repository. `jarvis-check` reports a lock file in `~/.jarvis/` whose pid is dead, and whether the current repo slug is indexed. Embeddings are source notes in `bron/`, not a pipeline in this tree.

**Install and move.** `install-lab.sh` is idempotent. On Arch it installs missing packages with one `pacman` call (`bubblewrap`, `zed` when absent, Node ≥ 24.9, `uv`), then `uv tool install --python 3.13 jarvis-mcp`, then the pinned DSH build, then one Zed agent entry. A second run changes only what is still wrong. `cardine-lab move` re-points the DSH profile after a repository is renamed or moved, repairs the Jarvis client, and re-indexes. `cardine-lab doctor` checks binaries, the sandbox, model reachability and command timings. `cardine-lab which-model` ranks the configured models and pings them.

**Knowledge base.** `bron/` holds principles `P1`–`P28` and numbered sources `§n`. `make next-ids` prints the next free numbers. A weekly digest fetches RSS and Atom, places items, and promotes a subset into `bron/weken/`. systemd user timers live under `packages/lab/systemd/` and `scripts/systemd/`. Notes in `bron/` do not edit `kit/` on their own. That crossing is [bron/fundament/brug.md](bron/fundament/brug.md).

---

## Tech stack

Versions below are the ones this repository pins or vendors. Zed, DeepSeek Harness, Jarvis and bubblewrap are installed by the lab script. They are not dependencies of the npm manifests.

| Group | What is in the tree |
|-------|---------------------|
| Languages | Bash for the scaffolder, cage, checks and installers. JavaScript (Node, ESM) for `cardine-secrets-guard`, `cardine-slice-check` and the npm prefix check. Python for the digest (`scripts/digest-*.py`) and `cardine-which-model-render.py`. GNU Make as the command surface |
| Packages | `cardine` 1.0.0 and `@lennaertds/cardine-lab` 0.7.0, both MIT, `publishConfig.access: public`. The repo root `package.json` (`cardine-workspace` 0.4.1) is private and only forwards `make` targets |
| Agent loop | `@deepseek-ai/dsh@0.2.2-rc.1`, one ACP profile `cardine`, Zed as the panel. No fork of either upstream |
| Index | `jarvis-mcp` via `uv tool install --python 3.13`, queried over MCP, built with `--no-semantic` |
| Sandbox | bubblewrap, user namespace, shared network, proof scripts under `packages/lab/scripts/check-bwrap-*.sh` and `check-sandbox.sh` |
| Kit payloads | Templates only, copied into other projects: Next, Nest, Python, SQL, Rust (Cargo, napi, PyO3), C (N-API, ctypes), `postgres:17`, and an LGTM compose (Alloy v1.5.1, Prometheus v2.55.1, Loki 3.2.1, Tempo 2.6.1, Grafana 11.3.1). Not the runtime of this repository |
| Tooling | rsync (`sync_kit.sh`), systemd user timers for the digest, optional Strix scan, dependency audit, tech-radar and perf scripts. Those last four are opt-in Make targets, not part of `make check` |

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
├── bron/                 principles, numbered sources, weekly digest (Dutch; not shipped in the kit)
├── docs/                 product, architecture, ADRs, how-tos, work logs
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

Node ≥ 24.9 for the lab installer. The structure package is a bash script plus the kit and needs no runtime of its own. On Arch, npm's default prefix is `/usr/lib/node_modules`. Point it at a directory you can write before a global install:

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

From a clone of this repository the same scaffolder is `make new DIR=~/code/demo ARGS="--profile app"`.

**Workstation** (Arch Linux):

```bash
npm i -g @lennaertds/cardine-lab
cardine-lab install          # idempotent; cwd or its git root becomes the workspace
cardine-lab status           # --json | --verbose | --fix
cardine-lab doctor           # binaries, sandbox, model reachability, timings
cardine-lab which-model
```

**Working in this repository:**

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

Scheme: [docs/packages/VERSIONING.md](docs/packages/VERSIONING.md). Map of the rest of the docs: [docs/INDEX.md](docs/INDEX.md). Agent instructions for this repo: [AGENTS.md](AGENTS.md).
