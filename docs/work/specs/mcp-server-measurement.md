# Spec — MCP server for measurement / tracing

> **Role:** an MCP server that exposes turn metrics, token usage and run status, so the agent can measure and report its own performance.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Context:** part of the MCP roadmap ([mcp-roadmap.md](../../../bron/fundament/agents/mcp-roadmap.md)) — phase 5 (monitoring); feeds into `cardine-mcp-monitor`
- **Why this is a spec:** the data (token logger, measurement schema) does not exist yet; this spec runs ahead of the bachelorproef measurement setup.

## Goal

The agent can ask during or after a run: "How many tokens did I use this turn? Which search layer was fastest? How many runs are left for the bachelorproef?" — without me parsing JSONL files manually.

## What it delivers

- Metrics are directly available in the agent loop — no manual analysis for intermediate checks.
- The toolset for the bachelorproef measurement run (I0–I3) can be driven through the same MCP server.
- The agent can monitor itself: "this run costs too many tokens, stop and report why."

## Concrete metrics (what to measure)

| Metric | Source | Tool name |
|--------|--------|-----------|
| Token usage per turn/session | `data/runtime/tokens/*.jsonl` (token logger) | `get_token_usage(session?)` |
| Turn count, total tokens, cost (€) | token logger + pricing config | `get_session_stats(session_id)` |
| Search layer per turn | each turn log with `search_layer: I0/I1/I2/I3` | `get_search_layer_stats()` |
| Run progress (how many of 144 done) | `measurement/kit/results.csv` + count | `get_run_progress()` |
| Latest check status | `make check` exit code + output | `get_check_status()` |

## Open questions (hence a spec)

1. **What is the minimal set?** Only token usage? Or also run progress and check status?
   - Proposal: start with token usage only (that data is available first via the token logger), expand later.
2. **How to prevent the agent from entering an infinite measurement loop?** Rate limit: max 1 metric call per 5 turns.
3. **Read-only or also write access?** Only read-only in v1. Write (e.g. start a measurement) is v2 if the need arises.
4. **Should this be a separate server or a tool in the structure server?** Separate — different data, different update frequency.

## Scope

- **In:** MCP server that reads `data/runtime/tokens/` and `measurement/kit/results.csv` and exposes them as tools.
- **Tools:** `get_token_usage`, `get_session_stats`, `get_run_progress`.
- **Out:** no live agent monitoring, no alerts, no write.
- **Out:** no changes to the token logger or the measurement schema.

## Interfaces

- File: `packages/lab/mcp-measurement-server/`.
- Data: reads existing JSONL/CSV files from `data/runtime/` and `measurement/`.
- Mount in DSH profile, only in the measurement lab environment (not in the regular agent loop).

## Acceptance

- [ ] `get_token_usage()` returns the tokens for the latest session from the token logger.
- [ ] `get_run_progress()` returns "X/Y runs completed" from `results.csv`.
- [ ] `make check` stays green.