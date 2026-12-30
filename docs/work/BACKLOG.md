# Backlog

> **Role:** an **index** of open work: one short line per item plus a link to the spec. No plan, slices or essay here.
> **Not here:** the plan ([specs/](specs/)), finished work (git and `logs/`), decisions (`decisions/`).

A new item under **Now** (or Parked with a plan): only through `make spec s=<slug>` — that writes both the index line and the spec. Pasting a long row into this table by hand is wrong. **Later** allows one short line without a spec (until you promote it with `make spec`). The category is a column, not a directory.

Finished items have been removed from this index; the documentation lives in [product/](../product/) and [decisions/](../decisions/).

## Order (whole product)

Work **one step at a time**. Relations and groups: [totaalproduct.md](../product/totaalproduct.md). The next completion is the personal stack on Arch Linux Hyprland, not the guide ([ADR 0012](../decisions/0012-the-next-completion-is-the-personal-stack-on-arch-linux-hyprland.md), [ADR 0013](../decisions/0013-cardine-is-the-public-shop-window-and-pulls-the-structure-from-agent-engineering.md)).

| Step | Spec / doc | Why here |
|------|------------|------------------|

Finished steps 0–8 (framework through session spine) are in [product/](../product/) and [totaalproduct.md](../product/totaalproduct.md#order-of-deciding-no-code-before-an-adr). No code and no `--starter` until a runtime ADR. [0001](../decisions/0001-runtime-stack-deliberately-deferred-until-an-explicit-pi-or-ts-choice.md) stands; [0003](../decisions/0003-the-agent-loop-is-upstream-deepseek-harness-pinned-as-a-dsh-profile-acp-without-fork.md) is the harness import, not an app stack.

Priority: the **bachelorproef** (four search layers I0–I3, tokens per solved task). Two groups under Now — part 1 is the preparation that must exist before the first measurement run; part 2 is the measurement work itself (the thesis).

## Now

### 1. Bachelorproef — voorbereiding (vóór de eerste meetrun)

| Order | Item | Category | Status |
|------|------|-----------|--------|
| 1 | [tokenlogger](specs/tokenlogger.md) | harness | Promote from Later: per-turn/per-session token logging to `data/runtime/tokens/` (JSONL), pricing per model. Prerequisite for any cost measurement — branch `feat/tokenlogger` does not exist yet |
| 2 | Jarvis installatie gezond | packages | `make install-lab` + `make index` + `make env-status`. Currently broken on this machine (`jarvis-server` → bad interpreter, missing python in `~/.local/share/uv/tools/jarvis-mcp/`); Zoekt/scip binaries still in `~/.jarvis/bin`. The I2 (trigram) backend needs it |
| 3 | Metingschema normaliseren | research | `measurement/kit/tasks.yaml` mixes English (`oracle`, `kind`) and Dutch (`orakel`, `soort`, `regels_om_te_bewaken`) keys; `measurement/kit/results.csv` is empty with a Dutch header. Normalise to English (ADR 0018) |
| 4 | Zoeklaag-condities I0–I3 | research | Add the four search layers to `measurement/2-condities.md` (currently only C0–C6 docs/structure ablations). I0 no search tool, I1 live grep, I2 trigram index (Zoekt), I3 on-demand embeddings |

### 2. Bachelorproef — during (after the preparation)

| Order | Item | Category | Status |
|------|------|-----------|--------|
| 5 | Eval run-loop | research | Build `eval/apply-condition.sh` + `eval/score.sh` that `measurement/3-protocol.md` references — they do not exist yet (clean workdir on `base_commit`, mixed order, ≥3 runs, headless `--output-format json`) |
| 6 | Vier zoekbackends achter één interface | harness | I0–I3 behind one standard tool output (path, line, fragment ≤80 chars, max 20 hits). I1 `rg`, I2 `mcp__jarvis__searchCode` (Zoekt-MCP, ADR 0006), I3 on-demand embeddings (library still open vóór eerste meetrun) |
| 7 | Verificatie-tokenlogger + cache-logging | harness | Extend part-1 logger: sum of categorised input tokens must equal the API-reported `prompt_tokens`; log `cache-hit rate` identically across backends |
| 8 | Analyse-scripts JSONL→CSV→stats | research | Parse `data/runtime/tokens/` → `measurement/kit/results.csv`, compute median/IQR per backend. No analysis scripts exist yet |
| 9 | "Relevant file"-score | research | Overlap of opened files with the task's oracle paths → `stappen_tot_relevant` column in the CSV |
| 10 | 144 runs | research | 2 repo's × 6 tasks × 4 layers × 3 runs, one fixed model, own API key. Failed runs stay in the cost per solved task |

### 3. Lab (lopend)

| Order | Item | Category | Status |
|------|------|-----------|--------|
| — | [lab-and-structure-test-round](specs/lab-and-structure-test-round.md) | packages | Test and fix towards the next versions — prove it works first, extend only after that |
| — | [agent-work](specs/agent-work.md) | harness | Work loop: spec before code, one PR per finished branch, rejection written back on the spec. P2. Installing in this change |
| — | [check-closes-stdin](specs/check-closes-stdin.md) | packages | Turn-end `make check` closes stdin so a gate that reads `-` cannot hang the turn for 120s. P1. |
| — | [models-yml](specs/models-yml.md) | packages | One model list in `packages/lab/models.yml`. `make lab-models` regenerates the shared patch. P2. |
| — | [keep-review-runs](specs/keep-review-runs.md) | docs | Commit the review runs left untracked, and let the reviewer read a diff that contains terminal escapes. P3. |
| — | [root-readme](specs/root-readme.md) | docs | Rewrite the root README for two audiences. P2. |
| — | [pin-updates](specs/pin-updates.md) | packages | One pin for DSH and Zed, a bump path for a new lab release, and a user-local model list. P2. |
| — | [sandbox-levels](specs/sandbox-levels.md) | packages | User can switch named sandbox levels; every level stays inside cardine-bwrap. P2. |

## Later

| Item | Category | Why later |
|------|-----------|--------------|
| [lab-macos](specs/lab-macos.md) | packages | packages/lab/ on macOS (Intel + Apple Silicon) — behind the bachelorproef |
| [lab-other-linux](specs/lab-other-linux.md) | packages | packages/lab/ on Debian, Fedora, openSUSE — behind the bachelorproef |
| A new Zed thread sees `mcp__jarvis__searchCode` | harness | The mount is in place. A thread from before the insert is not |
| The A5 H×M matrix (after enough harness and LLM direction) | research | Feeds ADR step 4/6; not the bachelorproef (one model fixed) |
| Indexing baseline against `rg` | product | Described in [indexing.md](../product/indexing.md). Covered by bachelorproef items 4–6 (I1 vs I2) |
| Runtime + `--starter` and generators | apps | After the ADRs; bootstrap guards it |
| Put the API key into `~/.dsh/.env` yourself | harness | How-to [lab install](../how-to/zed-dsh.md); the value is still missing (needed for the 144 runs) |
| Rotate `CARDINE_KEY` at the publisher | harness | Value was read in a session log and counts as leaked; the repo names it only. Carried over from the closed fix-environment spec |
| Seam tests | architecture | Only after the stack |
| OTel / `make obs-*` | observability | No app |
| Performance budgets + `bench.sh` | performance | No measurement path without a runtime |
| Strix install + key | security | No network-facing app yet |
| [MCP server: structure & docs](specs/mcp-server-structuur-en-docs.md) | lab/mcp | Custom MCP server for project structure and docs — agent finds rules instead of guessing |
| [MCP server: external](specs/mcp-server-extern.md) | lab/mcp | Exploration of external MCP servers: GitHub, DeepInfra status, Arch packages — which are useful and which do we write? |
| [MCP server: write from scratch (learning)](specs/mcp-server-eigen-schrijven.md) | lab/mcp | Minimal MCP server without SDK to understand the protocol — learning exercise |
| [MCP server: measurement](specs/mcp-server-measurement.md) | lab/mcp | MCP server that exposes token usage, run progress and check status — agent measures itself |
| [MCP server: kit template](specs/mcp-server-kit-sjabloon.md) | kit | Reusable MCP server example in the kit, with `--with-mcp` flag, Makefile targets and AGENTS.md fragment |
| [MCP roadmap & product vision](../../bron/fundament/agents/mcp-roadmap.md) | lab/mcp | Strategic MCP product vision: 5 enterprise-ready MCP products, learning path, gap analysis |
| [cardine-mcp-gateway](specs/cardine-mcp-gateway.md) | lab/mcp | MCP proxy that aggregates multiple servers with dynamic tool routing, auth, audit, rate limiting |
| [cardine-mcp-security-scanner](specs/cardine-mcp-security-scanner.md) | lab/mcp | MCP vulnerability scanner: tool poisoning, prompt injection, fuzzing, permission audit |
| [cardine-mcp-monitor](specs/cardine-mcp-monitor.md) | lab/mcp | MCP observability: latency, token cost, error tracking, usage dashboards per tool/server |
| [@cardine/mcp-provider SDK](specs/cardine-mcp-provider-sdk.md) | lab/mcp | TypeScript SDK for production MCP servers with built-in OAuth, sampling, rate limiting, audit |
| [MCP enterprise template (kit)](specs/cardine-mcp-enterprise-template.md) | kit | Enterprise MCP adoption template: production server, gateway, security scan, adoption guide |
| [Learning assessment — three good fits](../../bron/bronnen.md) | research | Three learning areas assessed against Cardine (2026-12-11). 1. **Vector DB & Knowledge Graphs** — directly I3 (BACKLOG 4, 6); §52, §146; library choice before first measurement run. **High — fits now**. 2. **Observability / Tracing** — infra exists (docs, spec); tokenlogger first, OTel after app exists. **Medium — after bachelorproef**. 3. **Cloud Deployment / CI/CD** — no runtime yet (ADR 0001); local-first philosophy. **Low — separate project**. |

## Parked

| Item | Category | Waiting on |
|------|-----------|----------|
| Pi fork | apps | An explicit runtime choice = Pi |
| Productisation: portfolio + free release (OS or closed) | product | Lab quality "genuinely good" + an explicit choice |
| Prod hosting / multi-user auth | architecture | A productisation ADR |
| Repo spine (`.agent/`) | product | A coupling that does solve the chat's path binding |
| [icm-architect](specs/icm-architect.md) | kit | Bachelorproef, then an explicit yes before a kit change. Study is in `bron/icm-brug.md`; stage contracts and the other bridge candidates are not in the kit |