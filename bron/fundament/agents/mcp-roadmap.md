# MCP roadmap — from cardine lab to MCP specialist

> **Role:** strategic product vision: which MCP gaps to fill, in what order, and how cardine-lab becomes a platform for MCP infrastructure, security, and enterprise adoption.
> **Not here:** the taxonomy of MCP use cases ([mcp-use-cases.md](mcp-use-cases.md)), protocol comparison ([protocollen.md](protocollen.md)), or the cardine product decisions ([docs/product/](../../../docs/product/)).

## The insight: MCP has five unsolved gaps

The MCP protocol solves the *connectivity* problem (agent ↔ tool). But 105 papers in 2025–2026 (see [mcp-use-cases.md](mcp-use-cases.md#research-landscape-105-papers-2025%E2%80%932026)) prove that production MCP deployments struggle with:

| Gap | Problem | Papers |
|-----|---------|--------|
| **Scale** | 50+ tools → context bloat, bad selection | RAG-MCP, ScaleMCP, ToolACE-MCP |
| **Security** | Tool poisoning, prompt injection, trojans | 34 security papers (MCPTox, MCP-Guard, MCP-SafetyBench) |
| **Observability** | No visibility into tool cost, latency, failures | — (no dedicated MCP telemetry paper yet) |
| **Enterprise tooling** | No OAuth helper, no sampling standard, no audit middleware | Bridging Protocol and Production (2603.13417) |
| **Adoption patterns** | Companies don't know how to start with MCP | — (no adoption guide exists) |

A specialist fills these gaps. Cardine is uniquely positioned because it already has the building blocks: sandbox (`cardine-bwrap`), turn hooks (`cardine-slice-check`), security guards (`cardine-secrets-guard`), and a paper radar (`digest-fetch`).

## What cardine-lab already brings

| Cardine component | MCP relevance |
|---|---|
| `packages/lab/install-lab.sh` + DSH profile | Pattern for mounting MCP servers in a harness — reusable for any MCP server |
| `cardine-bwrap` (435 lines) | MCP tool sandbox — namespace isolation for tool execution |
| `cardine-slice-check` | MCP turn hook — middleware that runs between agent turns |
| `cardine-secrets-guard` | MCP security guard — checks secret exposure from the cage |
| `scripts/digest-fetch.sh` + SOURCES.md | MCP paper radar — 9 daily MCP-specific queries catching every new paper |
| `bron/fundament/agents/mcp-use-cases.md` | Complete MCP taxonomy with 105 linked papers |

## The five product gaps (and the plan to fill them)

### Product A: MCP Gateway (tool selection at scale)

**Problem:** An enterprise (or SaaS like Saply) runs 10+ MCP servers. A model sees 50+ flat tools → context bloat, bad selection, no auth management.

**Solution:** `cardine-mcp-gateway` — a proxy that aggregates multiple MCP servers behind one entry point.

| Feature | What it does | Inspired by |
|---------|-------------|-------------|
| Dynamic tool routing | RAG over tool descriptions to select the right server | RAG-MCP (2505.03275), ToolACE-MCP (2601.08276) |
| Auth proxy | OAuth 2.1 for each backend, single sign-on | MCP spec Streamable HTTP |
| Audit logging | Every tool call logged: who, what, when, result | Enterprise compliance requirement |
| Rate limiting | Per-server/per-user quotas | — |
| Health checks | Detect dead servers, circuit breaker | — |
| Tool schema caching | Avoid re-fetching tool lists on every connection | MCP-Flow (2510.24284) |

**Cardine starting point:** `cardine-bwrap` (sandbox pattern) + `cardine-slice-check` (middleware pattern) + DSH profile mounting pattern.

**Status:** spec → [docs/work/specs/cardine-mcp-gateway.md](../../../docs/work/specs/cardine-mcp-gateway.md)

---

### Product B: MCP Security Scanner

**Problem:** MCP servers are vulnerable to tool poisoning, prompt injection, and trojans. Companies shipping MCP servers have no standard security audit.

**Solution:** `cardine-mcp-security-scanner` — a tool that scans MCP servers for vulnerabilities.

| Feature | What it does | Inspired by |
|---------|-------------|-------------|
| Tool description scan | Detect injection vectors in tool names/descriptions | MCPTox (2508.14925), MCP-ITP (2601.07395) |
| Schema fuzzing | Send malformed parameters, observe behaviour | MCP-SafetyBench (2512.15163) |
| Permission audit | Check least privilege: does the tool need that scope? | Breaking the Protocol (2601.17549) |
| Supply chain scan | Check if MCP server binary/dependency is known-malicious | Trivial Trojans (2507.19880) |
| CI/CD integration | Add `make mcp-security-scan` to pipeline | — |

**Cardine starting point:** `cardine-secrets-guard` (existing security check pattern) + bwrap sandbox for isolated execution.

**Status:** spec → [docs/work/specs/cardine-mcp-security-scanner.md](../../../docs/work/specs/cardine-mcp-security-scanner.md)

---

### Product C: MCP Monitoring & Telemetry

**Problem:** No observability for MCP tool calls — cost, latency, failures are invisible.

**Solution:** `cardine-mcp-monitor` — a server that wraps any MCP server and adds telemetry.

| Feature | What it does |
|---------|-------------|
| Per-call latency | Time from tool call to response |
| Token cost | Track tokens spent per tool per session |
| Error tracking | Failed tool calls with stack traces |
| Usage dashboards | Which tools are used most, by whom |
| Cost attribution | Per-server, per-user billing breakdown |

**Cardine starting point:** `measurement MCP server` spec ([docs/work/specs/mcp-server-measurement.md](../../../docs/work/specs/mcp-server-measurement.md)) + `tokenlogger` spec ([docs/work/specs/tokenlogger.md](../../../docs/work/specs/tokenlogger.md)).

**Status:** spec (builds on existing specs) → [docs/work/specs/cardine-mcp-monitor.md](../../../docs/work/specs/cardine-mcp-monitor.md)

---

### Product D: @cardine/mcp-provider SDK

**Problem:** The official MCP SDKs are minimal — no OAuth, no sampling, no rate limiting, no audit middleware.

**Solution:** `@cardine/mcp-provider` — a TypeScript SDK for building production-grade MCP servers.

| Feature | What it does |
|---------|-------------|
| OAuth 2.1 middleware | Out-of-the-box Streamable HTTP + OAuth |
| Sampling | First-class support for server-initiated LLM calls |
| Rate limiter | Decorator-based per-tool quotas |
| Audit logger | Structured logging for every tool call |
| Middleware pipeline | Compose guards, loggers, rate limiters |
| OpenAPI → MCP | Generate MCP server from OpenAPI spec |

**Cardine starting point:** `mcp-server-eigen-schrijven` spec (learning) → TypeScript skills → MCP SDK knowledge.

**Status:** spec → [docs/work/specs/cardine-mcp-provider-sdk.md](../../../docs/work/specs/cardine-mcp-provider-sdk.md)

---

### Product E: MCP Enterprise Template (kit)

**Problem:** Companies want to adopt MCP but don't know how to structure a server, mount it safely, or document tools for the agent.

**Solution:** `kit/mcp/` — the cardine MCP enterprise adoption template.

| Component | What it is |
|-----------|-----------|
| `mcp/provider-server.ts` | Example server with OAuth + logging |
| `mcp/gateway.ts` | Router over multiple backend MCPs |
| `mcp/security-scan.sh` | CI/CD security scan integration |
| `AGENTS.md` fragment | MCP tool documentation standards |
| `Makefile` fragment | `make mcp-deploy`, `make mcp-scan` |
| `docs/mcp-adoption.md` | Guide: how to start with MCP in your org |

**Cardine starting point:** `mcp-server-kit-sjabloon` spec ([docs/work/specs/mcp-server-kit-sjabloon.md](../../../docs/work/specs/mcp-server-kit-sjabloon.md)) — extend from solo-dev to enterprise.

**Status:** spec (extends existing spec) → [docs/work/specs/cardine-mcp-enterprise-template.md](../../../docs/work/specs/cardine-mcp-enterprise-template.md)

## Learning path (personal roadmap)

| Phase | What | Why | Time |
|-------|------|-----|------|
| **1. Foundation** | `make install-lab` + `jarvis index` | Get your own stack working | 1 session |
| **2. Protocol depth** | `mcp-server-eigen-schrijven` (write MCP server from scratch, no SDK) | Understand the protocol from inside | 1–2 sessions |
| **3. First real servers** | `mcp-server-structuur-en-docs` + `mcp-server-extern` (DeepInfra status) | Build something useful for your own workflow | 2 sessions |
| **4. MCP Gateway** | `cardine-mcp-gateway` — aggregate multiple MCP servers | **First product** — fills the #1 enterprise gap | 3–5 sessions |
| **5. Security** | `cardine-mcp-security-scanner` — fuzz MCP servers for vulns | **Second product** — 34 papers say it's needed | 3–5 sessions |
| **6. SDK & kit** | `@cardine/mcp-provider` + enterprise kit template | **Third product** — distribution at scale | 5–8 sessions |

## How this makes you an MCP specialist

An MCP specialist is not someone who can *use* MCP servers. An MCP specialist:

1. **Knows the protocol spec** inside out (primitives, transports, lifecycle)
2. **Can build** an MCP server from scratch (no SDK)
3. **Can secure** an MCP deployment (threat model, audit, scanning)
4. **Can scale** MCP (gateways, tool routing, auth)
5. **Can advise** companies on adoption patterns (when MCP, when not)
6. **Knows the research landscape** (all 105 papers, what each contributes)

Cardine is your vehicle for all six. The lab gives you the environment to build and test. The digest gives you the research radar. The specs give you the plan. The kit gives you the distribution.

## See also

- [mcp-use-cases.md](mcp-use-cases.md) — the full taxonomy of MCP use cases
- [protocollen.md](protocollen.md) — MCP vs A2A vs ACP vs ANP
- The specs in [docs/work/specs/](../../../docs/work/specs/) — per-product detail
- [docs/work/BACKLOG.md](../../../docs/work/BACKLOG.md) — work tracking