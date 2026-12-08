# Spec — cardine-mcp-monitor

> **Role:** an MCP observability layer that wraps any MCP server and adds telemetry: latency, token cost, error tracking, usage dashboards, cost attribution.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Why this is a spec:** MCP has no standard observability — companies running MCP in production have no visibility into tool performance or cost.

## Goal

A team running MCP servers for their product (like Saply) can see: which tools are called most, how much they cost in tokens, which ones fail, and how slow each backend is. All surfaced through the same agent loop — or through a dashboard.

## Problem

- No visibility into MCP tool performance
- Token cost per tool is invisible without custom logging
- Failed tool calls are silent (the model just gets an error message)
- No usage analytics: which tools are popular, which are unused
- No cost attribution: who uses which server how much

## Features

| Priority | Feature | What it does |
|----------|---------|-------------|
| P0 | Per-tool latency | Time from tool call to response, by server |
| P0 | Token tracking | Tokens spent per tool per session |
| P0 | Error tracking | Failed tool calls with error messages |
| P1 | Success/failure rate | Percentage of successful calls per tool |
| P1 | Usage heatmap | Which tools called most, by time of day |
| P2 | Cost dashboard | Estimated cost per tool/server/user per period |
| P2 | Anomaly detection | Alert if a tool's latency or error rate spikes |

## Architecture

```
Client ──MCP──► cardine-mcp-monitor (wrapper)
                     │
           ┌─────────┴─────────┐
           ▼                   ▼
    Backend MCP server    Data logger
    (unchanged)           (JSONL → SQLite → dashboard)
```

The monitor is an MCP proxy (like the gateway but read-only observability). It forwards every call to the backend, measures everything, and logs to `data/runtime/mcp-monitor/`.

## Data model

```jsonl
{"ts":"2026-12-08T10:00:00Z","tool":"search_consultants","server":"saply","latency_ms":342,"success":true,"tokens":450,"user":"ventje"}
{"ts":"2026-12-08T10:00:01Z","tool":"format_cv","server":"saply","latency_ms":1200,"success":false,"error":"timeout","tokens":0,"user":"ventje"}
```

## Interfaces

- File: `packages/lab/cardine-mcp-monitor/`
- Language: TypeScript
- Output: JSONL to `data/runtime/mcp-monitor/`
- Dashboard: CLI (`cardine-mcp-monitor --report`) + optional web
- Integrates with: `cardine-mcp-gateway` (as a plugin/middleware)

## Dependencies

- Builds on: `mcp-server-measurement` spec (measurement MCP server for cardine)
- Builds on: `tokenlogger` spec (token logging infrastructure)
- Data: `data/runtime/` directory structure (already exists)

## Acceptance

- [ ] Monitor wraps an existing MCP server and forwards all calls
- [ ] `data/runtime/mcp-monitor/YYYY-MM-DD.jsonl` contains per-call telemetry
- [ ] `cardine-mcp-monitor --report` shows top 5 tools by calls and by cost
- [ ] `make check` stays green