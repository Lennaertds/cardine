# MCP use cases — complete taxonomy

> **Role:** a structured overview of every real-world use case for the Model Context Protocol, from solo dev to enterprise. Use this to decide which MCP servers to build and in what order.
> **Not here:** protocol comparison (MCP vs A2A vs ACP — see [protocollen.md](protocollen.md)), the product decision for cardine (see [tools.md](../../../docs/product/tools.md), [indexing.md](../../../docs/product/indexing.md)).

## How to read this

Each use case has:
- **Category** — the domain
- **Who** — solo dev, team, or enterprise
- **Server archetype** — the abstraction exposed to the MCP client (Tools, Resources, Prompts)
- **Transport** — `stdio` (local subprocess) or `Streamable HTTP` / SSE (remote server)
- **Concrete examples** — real systems it binds to
- **Priority for cardine** — what matters for this project

---

## Architectural primitives (beyond just "tools")

The MCP spec defines five primitives that dictate *who controls what*. Every MCP server exposes one or more of these:

| Primitive | Controlled by | What it does | Example |
|-----------|--------------|--------------|---------|
| **Tools** | Model | Functions the LLM decides to invoke | `search_code`, `query_db`, `create_ticket` |
| **Resources** | Application / user | Passive, URI-addressable data the host attaches to context | `file:///logs/error.log`, `postgres://users/schema` |
| **Prompts** | User | Parameterized prompt templates exposed as slash commands | `/review-pr`, `/generate-cv` |
| **Sampling** | Server | Server asks the *client* to run an LLM completion on its behalf — crucial for B2B so the server doesn't need its own API keys | Delegated inference |
| **Roots** | Client | Defines filesystem/URI boundaries for server access | `allowedPaths: ["./project"]` |

> Most public MCP servers expose only **Tools** (model-controlled). **Sampling** and **Prompts** are increasingly used in B2B/enterprise deployments. **Resources** shine for data sources where the model should *read* without *executing*.

---

## Consumer vs Provider perspective

| Role | Description | Example |
|------|-------------|---------|
| **MCP Consumer (Client)** | An application (IDE, CLI, chat) that connects to MCP servers to extend an LLM's capabilities | Claude Desktop, Cursor, DSH, Zed |
| **MCP Provider (Server)** | A service that exposes its business logic as MCP tools/resources so consumers can use it | Saply (consultant matching), Linear (issue tracking), Stripe (payments) |

B2B SaaS companies operate as **both**: they consume MCP to integrate customer data (inbound), and expose MCP so customers can use their product inside ChatGPT/Claude/Copilot without a separate UI (outbound distribution).

---

## 1. Code index & project search

**The agent finds files, symbols, definitions in its own codebase.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Trigram / regex code search | solo · team | Local Zoekt MCP | jarvis, mcp-zoekt |
| Symbol navigation (defs/refs) | solo · team | SCIP + tree-sitter MCP | jarvis, gortex |
| Semantic / embedding search | solo · team | Vector index MCP | jarvis (--semantic), custom |
| Repository map (compact) | solo · team | tree-sitter graph MCP | aider-style |
| Multi-repo search | team · enterprise | Aggregated Zoekt MCP | sourcegraph-style |
| Dependency graph | team · enterprise | Package graph MCP | blast radius, Dependabot MCP |

**Cardine priority:** ✅ jarvis exists (lexical + symbol). Semantic later.

**Relevant papers:** [Codebase-Memory: Tree-Sitter KG for LLM Code Exploration via MCP (2603.27277)](https://arxiv.org/abs/2603.27277) · [Code Understanding is a Bottleneck for Coding Agents (2610.10610)](https://arxiv.org/abs/2610.10610) · [STEPWISE-CODEX-Bench (2508.05193)](https://arxiv.org/abs/2508.05193) · [PrologMCP: Standardized Prolog Interface for LLMs (2606.14935)](https://arxiv.org/abs/2606.14935)

---

## 2. Development workflow & CI/CD

**The agent reads and acts on the development lifecycle.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| GitHub issues / PRs | solo · team | GitHub MCP | `@modelcontextprotocol/server-github`, `github-mcp-server` |
| GitLab merge requests | team | GitLab MCP | `gitlab-mcp-server` |
| CI pipeline status | team | CI MCP | GitHub Actions, GitLab CI, Jenkins MCP |
| Deployment status | team | Deploy MCP | Vercel, Railway, Kubernetes MCP |
| Code review comments | team | Review MCP | local review-format MCP |
| Package registry | team | Registry MCP | npm, PyPI, AUR status |
| Environment health | team · enterprise | Infra-check MCP | uptime, disk, memory |
| Secret / credential rotation | enterprise | Secrets MCP | Vault, AWS Secrets Manager |

**Cardine priority:** 🟡 GitHub MCP is useful. DeepInfra status small. Others not yet.

**Relevant papers:** [Z-Space: Multi-Agent Tool Orchestration for Enterprise LLM Automation (2511.19483)](https://arxiv.org/abs/2511.19483) · [AgentDistill: MCP-based Training-Free Agent Distillation (2506.14728)](https://arxiv.org/abs/2506.14728) · [Tool Receipts for Hallucination Detection (2603.10060)](https://arxiv.org/abs/2603.10060)

---

## 3. Documentation & knowledge

**The agent reads project docs, standards, rules, and external knowledge.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Internal docs (Markdown) | solo · team | Docs index MCP | custom per repo |
| Confluence / Notion | team | CMS MCP | confluence-mcp, notion-mcp |
| ADRs / architecture | solo · team | Structure MCP | custom (cardine: structuur-en-docs) |
| Runbooks / on-call docs | team · enterprise | Runbook MCP | PagerDuty, Opsgenie |
| Training materials | enterprise | LMS MCP | custom |
| Regulatory / compliance docs | enterprise | Compliance MCP | custom |
| Handbook / people wiki | enterprise | HR MCP | notion-mcp, custom |

**Cardine priority:** ✅ structure & docs MCP (spec exists). Confluence/Notion later.

**Relevant papers:** [ContextNest: Verifiable Context Governance for Autonomous AI Agents (2607.02116)](https://arxiv.org/abs/2607.02116) · [RAG-MCP: Mitigating Prompt Bloat via Retrieval-Augmented Generation (2505.03275)](https://arxiv.org/abs/2505.03275) · [Toolshed: Scale Tool-Equipped Agents with RAG-Tool Fusion (2410.14594)](https://arxiv.org/abs/2410.14594) · [AgentDistill: Training-Free Agent Distillation with MCP Boxes (2506.14728)](https://arxiv.org/abs/2506.14728)

---

## 4. Observability & operations

**The agent reads live system metrics and logs to diagnose or report.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Application logs | team · enterprise | Log MCP | Loki, Elastic, CloudWatch |
| Metrics / dashboards | team · enterprise | Metrics MCP | Prometheus, Datadog, Grafana |
| Error tracking | team | Error MCP | Sentry, Rollbar |
| APM / traces | team · enterprise | Trace MCP | Datadog APM, New Relic, Honeycomb |
| Uptime / status pages | team | Status MCP | Statuspage, healthchecks.io |
| Alert history | team · enterprise | Alert MCP | PagerDuty, Opsgenie |
| Token / cost tracking | solo · team | Cost MCP | custom (cardine: measurement) |

**Cardine priority:** ✅ measurement MCP (spec exists). Others enterprise-scale.

**Relevant papers:** [TEA-Bench: Tool-Enhanced Emotional Support Dialogue (2601.18700)](https://arxiv.org/abs/2601.18700) · [AutoBinder Agent: MCP-based Protein Design (2602.00019)](https://arxiv.org/abs/2602.00019) · [Mind the Metrics: Telemetry-Aware In-IDE AI (2506.11019)](https://arxiv.org/abs/2506.11019)

---

## 5. Database & data sources

**The agent runs read-only (or write) queries against databases.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| PostgreSQL / MySQL | team · enterprise | SQL MCP | `@anthropic/mcp-database` |
| SQLite (local) | solo · team | SQLite MCP | `mcp-sqlite` |
| Vector DB / embeddings | solo · team | Vector MCP | ChromaDB, Qdrant |
| Object storage | team · enterprise | S3 / GCS MCP | custom |
| Data warehouse | enterprise | Warehouse MCP | Snowflake, BigQuery, Redshift |
| Graph DB | team · enterprise | Graph MCP | Neo4j |

**Cardine priority:** ❌ not yet. Only if a project explicitly needs DB access.

**Relevant papers:** [AEGIS: Pre-Execution Firewall for Tool Calls (2603.12621)](https://arxiv.org/abs/2603.12621) · [TRUST-SQL: RL for Text-to-SQL (2603.16448)](https://arxiv.org/abs/2603.16448) · [ProvenanceGuard: Factuality Verification for MCP Agents (2606.18037)](https://arxiv.org/abs/2606.18037)

---

## 6. External APIs & SaaS

**The agent queries or acts on third-party services.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Weather / geolocation | solo · team | Public data MCP | weather-mcp |
| News / RSS / papers | solo · team | Feed MCP | arXiv, HuggingFace papers |
| Social media | team | Social MCP | Twitter, LinkedIn (read-only) |
| CRM | team · enterprise | CRM MCP | Salesforce, HubSpot |
| Support tickets | team · enterprise | Support MCP | Zendesk, Intercom |
| Billing / subscriptions | team · enterprise | Billing MCP | Stripe, Chargebee |
| Email | team | Email MCP | Gmail, Outlook |
| Calendar / scheduling | team | Calendar MCP | Google Calendar, Outlook |
| Maps / routing | team · enterprise | Maps MCP | Google Maps, Mapbox |
| Shipping / logistics | enterprise | Logistics MCP | ShipStation, EasyPost |
| Payment processing | enterprise | Payments MCP | Stripe, Adyen |
| Identity / SSO | enterprise | IAM MCP | Okta, Auth0 |

**Cardine priority:** 🟡 arXiv / HF papers for research use. CRM / support not yet.

**Relevant papers:** [Tool Decathlon: Benchmark for Diverse API Use (2510.25726)](https://arxiv.org/abs/2510.25726) · [Capability Gates vs Authorization in LLM Frameworks (2606.28679)](https://arxiv.org/abs/2606.28679) · [Approve What, Exactly? Step-Up Authorization (2610.21063)](https://arxiv.org/abs/2610.21063)

---

## 7. AI & model ecosystem

**The agent talks to other models, evaluators, or AI services.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Model status / quota | solo · team | Provider status MCP | DeepInfra, OpenAI, Anthropic |
| Prompt testing / eval | team · enterprise | Eval MCP | custom (A/B test prompts) |
| Embedding generation | solo · team | Embed MCP | local embedding server |
| Image generation | solo · team | Image MCP | Stable Diffusion, DALL-E |
| Speech / TTS | team | Speech MCP | ElevenLabs, Whisper |
| Content moderation | enterprise | Moderation MCP | OpenAI Moderation, custom |
| Model routing | enterprise | Router MCP | custom (which model for which task) |
| Guardrails / safety | enterprise | Guardrail MCP | custom (filter before tool call) |

**Cardine priority:** 🟡 DeepInfra status MCP (small). Embedding MCP if semantic search is enabled.

**Relevant papers:** [ToolGuardian: Declarative Security for Agent-Tool Interactions (2607.21835)](https://arxiv.org/abs/2607.21835)

---

## 8. File system & storage

**The agent reads, writes, or transforms files beyond the basic workspace tools.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| S3 / cloud storage | team · enterprise | Storage MCP | s3-mcp, gcs-mcp |
| Image / video processing | solo · team | Media MCP | ffmpeg wrapper, exif |
| PDF / document extraction | solo · team | Document MCP | pdf-mcp, pandoc wrapper |
| Archive / compression | solo · team | Archive MCP | tar/zip wrapper |
| Large file chunking | solo · team | Chunk MCP | custom (split/read large files) |
| File transformation / pipeline | team · enterprise | Pipeline MCP | custom (ETL-style) |

**Cardine priority:** ❌ covered by basic workspace tools (read/edit/shell/bwrap).

---

## 9. Security & compliance

**The agent scans, checks, or enforces security policies.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Secret scanning | solo · team | Secrets MCP | truffleHog, Gitleaks wrapper |
| Dependency audit | team | Audit MCP | npm audit, pip audit wrapper |
| SBOM generation | enterprise | SBOM MCP | CycloneDX, SPDX |
| Policy enforcement | enterprise | Policy MCP | OPA, custom |
| Vulnerability lookup | team · enterprise | CVE MCP | NVD API, OSV.dev |
| License check | team · enterprise | License MCP | FOSSA, custom |
| Threat intelligence | enterprise | Threat MCP | MITRE ATT&CK, custom |

**Cardine priority:** ❌ not yet. Security scanning is a separate track (Strix).

**MCP security is the single most-researched MCP topic (30+ papers in 2025–2026).** Key clusters:
- **Threat modelling & specification analysis:** [Breaking the Protocol (2601.17549)](https://arxiv.org/abs/2601.17549) · [Beyond the Protocol (2506.02040)](https://arxiv.org/abs/2506.02040) · [MCP Security Audit (2504.03767)](https://arxiv.org/abs/2504.03767) · [Systematic Analysis (2508.12538)](https://arxiv.org/abs/2508.12538) · [MCP at First Glance (2506.13538)](https://arxiv.org/abs/2506.13538)
- **Tool poisoning & trojans:** [Trivial Trojans (2507.19880)](https://arxiv.org/abs/2507.19880) · [MCPTox (2508.14925)](https://arxiv.org/abs/2508.14925) · [MCP-ITP (2601.07395)](https://arxiv.org/abs/2601.07395) · [When MCP Servers Attack (2509.24272)](https://arxiv.org/abs/2509.24272) · [MCP Tool Poisoning in Agentic AI (2611.03555)](https://arxiv.org/abs/2611.03555)
- **Defense frameworks:** [MCP-Guard (2508.10991)](https://arxiv.org/abs/2508.10991) · [MCP-SandboxScan (2601.01241)](https://arxiv.org/abs/2601.01241) · [SMCP (2602.01129)](https://arxiv.org/abs/2602.01129) · [Enterprise-Grade Security (2504.08623)](https://arxiv.org/abs/2504.08623) · [Epistemic Guard (2611.27095)](https://arxiv.org/abs/2611.27095)
- **Vulnerability discovery & red-teaming:** [MCP Vulnerability Tracing (2611.11104)](https://arxiv.org/abs/2611.11104) · [MCPGuard (2610.23673)](https://arxiv.org/abs/2610.23673) · [Automatic Red Teaming (2509.21011)](https://arxiv.org/abs/2509.21011) · [MCPSecBench (2508.13220)](https://arxiv.org/abs/2508.13220) · [Rethinking MCP Security (2607.11086)](https://arxiv.org/abs/2607.11086) · [Large-Scale MCP Security Dataset (2506.23474)](https://arxiv.org/abs/2506.23474)
- **From Prompt Injections to Protocol Exploits:** [2506.23260](https://arxiv.org/abs/2506.23260) · [MCP Safety Training (2505.23634)](https://arxiv.org/abs/2505.23634) · [MCP-SafetyBench (2512.15163)](https://arxiv.org/abs/2512.15163) · [MCP Security Bench (2510.15994)](https://arxiv.org/abs/2510.15994)
- **Detection & monitoring:** [MCPHunt (2604.27819)](https://arxiv.org/abs/2604.27819) · [Malicious MCP Detection (2604.01905)](https://arxiv.org/abs/2604.01905) · [Privacy Leakage in MCP Servers (2606.21338)](https://arxiv.org/abs/2606.21338) · [MCP Tool Descriptions Are Smelly (2602.14878)](https://arxiv.org/abs/2602.14878) · [Securing the MCP: Risks, Controls, Governance (2511.20920)](https://arxiv.org/abs/2511.20920) · [Securing AI Agent Execution (2610.21236)](https://arxiv.org/abs/2610.21236) · [Multi-Layer Agent Red Teaming (2606.31227)](https://arxiv.org/abs/2606.31227)

---

## 10. Communication & collaboration

**The agent reads or sends messages in team communication tools.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Slack (read) | team | Slack MCP | slack-mcp |
| Discord | team | Discord MCP | discord-mcp |
| Email (read/send) | team | Email MCP | gmail-mcp, outlook-mcp |
| Meeting transcripts | team · enterprise | Meeting MCP | custom (read transcripts for context) |
| Wiki / knowledge base | team · enterprise | Wiki MCP | notion-mcp, confluence-mcp |
| Status updates / standups | team · enterprise | Standup MCP | custom (read/write daily updates) |
| Pull request feedback | team | PR MCP | GitHub MCP (reuse) |

**Cardine priority:** ❌ not yet. Solo dev does not need Slack/email integration.

---

## 11. Browser & web

**The agent reads or interacts with web pages.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Web scraping | solo · team | Scrape MCP | Puppeteer / Playwright MCP |
| Web search | solo · team | Search MCP | Brave Search, Google Custom Search |
| Page rendering / screenshot | solo · team | Render MCP | headless browser |
| Form automation | team | Form MCP | Playwright MCP |
| RSS / feed reader | solo · team | Feed MCP | custom |
| Documentation site crawler | solo · team | Doc-crawl MCP | custom (for external API docs) |

**Cardine priority:** ❌ not yet. Web scraping if needed for research.

---

## 12. Custom business logic

**The agent runs company-specific rules, calculations, or validations.**

| Use case | Who | MCP server | Examples |
|----------|-----|------------|----------|
| Pricing / quoting | team · enterprise | Price MCP | custom |
| Inventory check | enterprise | Inventory MCP | custom (ERP) |
| Shipping / logistics | enterprise | Ship MCP | custom |
| Employee lookup | enterprise | HR MCP | custom (HRIS) |
| Contract validation | enterprise | Contract MCP | custom |
| Approval workflows | enterprise | Approval MCP | custom |
| Reporting / BI | enterprise | Report MCP | custom (query internal data) |

**Cardine priority:** ❌ enterprise-scale. Not relevant for solo dev or kit.

---

## 13. Computer use & OS / GUI automation

**The agent controls operating systems, desktop applications, mobile devices, and browser-based computer-use workflows — beyond web scraping into native UI automation.**

| Use case | Who | Server archetype | Transport | Examples |
|----------|-----|------------------|-----------|----------|
| Desktop OS automation (accessibility tree) | team · enterprise | Tools + Resources | stdio | LiteCUA, OSWorld-MCP |
| Mobile device bridge (ADB, iOS sim) | team · enterprise | Tools | stdio | MobileWorld |
| Computer-use agent framework | solo · team | Tools | stdio/SSE | CUA (computer-use agent), Playwright MCP |
| Screen recording / screenshot analysis | team · enterprise | Tools + Sampling | HTTP | Vision-based agents |
| Local app automation (no web UI) | team · enterprise | Tools | stdio | AppleScript, AutoIt wrappers |
| Clipboard / file dialog interaction | solo · team | Tools | stdio | custom |

**Cardine priority:** ❌ not yet. Relevant only if computer-use agents become part of the measurement path.

**Relevant papers:** [LiteCUA: Computer as MCP Server for Computer-Use Agent (2505.18829)](https://arxiv.org/abs/2505.18829) · [OSWorld-MCP (2510.24563)](https://arxiv.org/abs/2510.24563) · [MobileWorld (2512.19432)](https://arxiv.org/abs/2512.19432) · [MCP for Vision Systems: Audit, Security, Protocol Extensions (2509.22814)](https://arxiv.org/abs/2509.22814) · [Lucy: Mobile Agentic Web Search (2508.00360)](https://arxiv.org/abs/2508.00360) · [EE-MCP: Self-Evolving MCP-GUI Agents (2604.09815)](https://arxiv.org/abs/2604.09815) · [Agent-World: Real-World Environment Synthesis (2604.18292)](https://arxiv.org/abs/2604.18292)

---

## 14. MCP infrastructure, gateways & meta-servers

**In enterprise deployments, teams don't connect 30 raw MCP servers directly to an IDE (context bloat, auth sprawl). They use gateways, proxies, and aggregators to manage scale, security, and routing.**

| Use case | Who | Server archetype | Transport | Examples |
|----------|-----|------------------|-----------|----------|
| Dynamic tool router / aggregator | team · enterprise | Tools (single entry point) | HTTP | ScaleMCP, ToolACE-MCP, RAG-MCP |
| Auth / OAuth 2.1 proxy | team · enterprise | Tools + Roots | HTTP | custom (wraps 3rd-party MCPs) |
| Audit logging & compliance gateway | enterprise | Tools (passthrough) | HTTP | custom (logs every tool call) |
| Semantic tool selector | solo · team | Tools + Prompts | stdio | RAG-MCP (retrieval over tool descriptions) |
| MCP server registry / discovery | team · enterprise | Resources | HTTP | custom (internal tool catalogue) |
| Load-balanced MCP server pool | enterprise | Tools | HTTP | horizontal scaling of heavy MCP servers |
| WASM-based sandbox for MCP tools | solo · team | Tools | stdio | MCP-SandboxScan |

**Cardine priority:** 🟡 Not needed yet. Relevant when the number of MCP servers exceeds ~5 to avoid context bloat.

**Relevant papers:** [ScaleMCP: Dynamic Auto-Synchronizing MCP Tools (2505.06416)](https://arxiv.org/abs/2505.06416) · [RAG-MCP: Retrieval-Augmented Tool Selection (2505.03275)](https://arxiv.org/abs/2505.03275) · [ToolACE-MCP: History-Aware Routing (2601.08276)](https://arxiv.org/abs/2601.08276) · [MCP-SandboxScan: WASM-based Secure Execution (2601.01241)](https://arxiv.org/abs/2601.01241) · [Declarative Agentic Layer for MCP Ecosystems (2601.17435)](https://arxiv.org/abs/2601.17435) · [MCP-Flow: Mastering Diverse MCP Tools (2510.24284)](https://arxiv.org/abs/2510.24284) · [MCP-Cosmos: World Model-Augmented Agents (2605.09131)](https://arxiv.org/abs/2605.09131) · [Tool Attention Is All You Need (2604.21816)](https://arxiv.org/abs/2604.21816)

---

## 15. B2B product distribution (SaaS-as-an-MCP-Server)

**A SaaS company exposes its core business logic as a remote MCP server so customers can use the product inside ChatGPT, Claude, or Copilot without opening a separate web UI. This is the fastest-growing MCP adoption pattern in 2026.**

| Use case | Who | MCP primitives used | Examples |
|----------|-----|---------------------|----------|
| Vertical workflow execution | B2B SaaS · enterprise | Tools + OAuth 2.1 (Streamable HTTP) | **Saply** (consultant matching & CV formatting in Copilot/Claude), Salesforce MCP |
| Customer data read/write | B2B SaaS · enterprise | Tools + Resources | Linear, Notion, Stripe, HubSpot remote MCPs |
| Standardized domain workflows | B2B SaaS · team | Prompts (slash commands) | Pre-built RFP analysis, audit templates |
| Client-funded inference | B2B SaaS | Sampling | SaaS server delegating LLM calls back to host client |

### How Saply uses MCP (real B2B example)

**Outbound — Saply as an MCP Server (distribution):**
Saply exposes its core product — matching consultants to client RFPs, checking availability, formatting CVs — as a remote MCP Server (Streamable HTTP + OAuth) that plugs into Claude Desktop, ChatGPT, or Microsoft Copilot. Account managers at consultancies use Saply *inside their existing chat tool* — no new UI to learn. Tools: `search_consultants(skills, availability_date)`, `match_rfp_to_bench(rfp_text)`, `format_cv_to_client_template(consultant_id, client_template_id)`.

**Inbound — Saply as an MCP Client (integration):**
Consultancy data is fragmented across ATS (Bullhorn/Carerix), SharePoint (old CVs), Outlook (client requests), and ERP (bench availability). MCP connectors let Saply's matching agents pull context from each source via standardized adapters instead of brittle bespoke glue code.

### When NOT to use MCP (anti-patterns)

A specialist knows when MCP is the wrong tool:

| Anti-pattern | Why MCP is wrong | What to use instead |
|--------------|------------------|---------------------|
| **Deterministic pipelines** (PDF layout, ETL batch jobs, strict state machines) | LLM orchestration is slow, expensive, non-deterministic | Standard backend workers (queues, cron, webhooks) |
| **Service-to-service RPC** (internal microservices without an LLM in the loop) | MCP carries LLM-centric overhead (natural language descriptions, token-heavy JSON schemas) | gRPC, REST, message queues |
| **Bulk data sync** (indexing 50K documents into a vector DB) | MCP is for just-in-time context, not batch ingestion | ETL pipelines, batch workers |
| **Massive uncurated toolsets** (50+ tools exposed flat) | Tool-selection accuracy degrades, context window bloats | MCP gateway + dynamic tool retrieval (RAG-MCP) |
| **Stateful multi-agent handoffs** (agent A passes state to agent B) | MCP is vertical (agent ↔ tool), not horizontal (agent ↔ agent) | A2A, ACP, or internal state machines |
| **High-frequency polling** (check status every 100ms) | JSON-RPC overhead; MCP is not built for sub-millisecond loops | WebSocket, server-sent events directly |

---

## Summary: cardine priority map

| Priority | Use cases | Why |
|----------|-----------|-----|
| ✅ **Built** | Code index & search (jarvis) | Core agent capability |
| 🟢 **Spec ready** | Structure & docs (custom), Measurement (custom), Kit template | Directly useful for cardine workflow |
| 🟡 **Explore** | GitHub MCP, DeepInfra status, arXiv/HF papers, Embedding MCP | Useful but not critical |
| 🔴 **Later** | MCP Infrastructure (gateways), B2B SaaS distribution, Computer Use, DB, CRM, security | Not needed for solo dev scale |

---

## Next: which MCP servers to write (vs use existing)

| Type | Decision | Why |
|------|----------|-----|
| **jarvis** | Use (exists) | Already integrated |
| **Structure & docs** | Write custom | Repo-specific — no generic server exists |
| **Measurement** | Write custom | Cardine-specific metrics |
| **Kit template** | Write custom | Learning + distribution |
| **GitHub** | Use existing | `github-mcp-server` is mature |
| **DeepInfra status** | Write small | ~20 lines, trivial |
| **arXiv / HF papers** | Use existing or write small | Both exist; eval first |
| **Everything else** | Use existing if needed | No point reinventing |

---

## Research landscape (105 papers, 2025–2026)

This section lists every MCP-relevant paper found via `digest-fetch` (HF search queries across MCP variants). Papers are grouped by theme. The full deduplicated list lives in `tmp/mcp-papers-true.tsv`.

### Benchmarks & evaluation (31 papers)

MCP has the most active benchmark ecosystem of any agent protocol — at least 15 dedicated MCP benchmarks appeared in 2025–2026 alone.

| Paper | What it measures |
|-------|-----------------|
| [MCP-Atlas (2602.00933)](https://arxiv.org/abs/2602.00933) | Large-scale tool-use competency with real MCP servers |
| [MCPAgentBench (2512.24565)](https://arxiv.org/abs/2512.24565) | Real-world task benchmark for MCP tool use |
| [MCP-Bench (2508.20453)](https://arxiv.org/abs/2508.20453) | Complex real-world tasks via MCP servers |
| [MCP-AgentBench (2509.09734)](https://arxiv.org/abs/2509.09734) | Real-world language agent performance with MCP |
| [MCPMark (2509.24002)](https://arxiv.org/abs/2509.24002) | Stress-testing realistic and comprehensive MCP use |
| [MCP-Persona (2606.02470)](https://arxiv.org/abs/2606.02470) | Real-world personal applications via environment simulation |
| [MCPEvol-Bench (2607.14642)](https://arxiv.org/abs/2607.14642) | Performance across dynamic evolutions of MCP servers |
| [DynamicMCPBench (2607.20531)](https://arxiv.org/abs/2607.20531) | Trace-grounded, effect-scored benchmark over live MCP servers |
| [MCPEval (2507.12806)](https://arxiv.org/abs/2507.12806) | Automatic MCP-based deep evaluation for AI agent models |
| [MCP-Universe (2508.14704)](https://arxiv.org/abs/2508.14704) | Real-world MCP server ecosystem benchmark |
| [MCPToolBench++ (2508.07575)](https://arxiv.org/abs/2508.07575) | Large-scale AI agent MCP tool use benchmark |
| [MCP-RADAR (2505.16700)](https://arxiv.org/abs/2505.16700) | Multi-dimensional benchmark for tool use capabilities |
| [LiveMCPBench (2508.01780)](https://arxiv.org/abs/2508.01780) | Can agents navigate an ocean of MCP tools? |
| [HumanMCP (2602.23367)](https://arxiv.org/abs/2602.23367) | Human-like query dataset for MCP tool retrieval |
| [OSWorld-MCP (2510.24563)](https://arxiv.org/abs/2510.24563) | MCP tool invocation in computer-use agents |
| [MedMCP-Calc (2601.23049)](https://arxiv.org/abs/2601.23049) | Medical calculator scenarios via MCP |
| [FinMCP-Bench (2603.24943)](https://arxiv.org/abs/2603.24943) | Financial tool use under MCP |
| [PHMForge (2604.01532)](https://arxiv.org/abs/2604.01532) | Industrial prognostics via MCP-native algorithms |
| [MobileWorld (2512.19432)](https://arxiv.org/abs/2512.19432) | Autonomous mobile agents in MCP-augmented environments |
| [CivBench (2609.02459)](https://arxiv.org/abs/2609.02459) | Long-horizon tool-mediated agents in Civilization VI |
| [M3-Bench (2511.17729)](https://arxiv.org/abs/2511.17729) | Multi-modal, multi-hop, multi-threaded tool-using MLLM |
| [InfoMosaic-Bench (2510.02271)](https://arxiv.org/abs/2510.02271) | Multi-source information seeking in tool-augmented agents |
| [ComplexMCP (2605.10787)](https://arxiv.org/abs/2605.10787) | Evaluation in dynamic, interdependent, large-scale tool sandboxes |
| [AgentCheck (2607.11098)](https://arxiv.org/abs/2607.11098) | Reproduce-Intervene-Mitigate workbench for agents over MCP |
| [Evaluation Report on MCP Servers (2504.11094)](https://arxiv.org/abs/2504.11094) | Direct evaluation report |
| [RAG-MCP (2505.03275)](https://arxiv.org/abs/2505.03275) | Mitigating prompt bloat via retrieval-augmented generation |
| [Tool-to-Agent Retrieval (2511.01854)](https://arxiv.org/abs/2511.01854) | Bridging tools and agents for scalable multi-agent systems |
| [Nexus (2608.20397)](https://arxiv.org/abs/2608.20397) | KV-cache splicing and tool routing for agentic LLMs |
| [Beyond Static Leaderboards (2606.19704)](https://arxiv.org/abs/2606.19704) | Predictive validity for LLM agent evaluation |
| [Benchmarking the Benchmarks (2607.02577)](https://arxiv.org/abs/2607.02577) | Validity audit of tool-calling evaluation |

### Security & adversarial (34 papers)

The largest single research cluster in MCP research. Covers specification analysis, tool poisoning, defense frameworks, red-teaming, and privacy.

See section 9 above for the full categorized list.

### Protocol infrastructure & architecture (23 papers)

| Paper | Contribution |
|-------|-------------|
| [MCP: Landscape, Security Threats, Future Directions (2503.23278)](https://arxiv.org/abs/2503.23278) | Comprehensive landscape survey |
| [Bridging Protocol and Production (2603.13417)](https://arxiv.org/abs/2603.13417) | Design patterns for deploying AI agents with MCP |
| [MCP Server Architecture Patterns (2606.30317)](https://arxiv.org/abs/2606.30317) | Architecture patterns for LLM-integrated applications |
| [ScaleMCP (2505.06416)](https://arxiv.org/abs/2505.06416) | Dynamic and auto-synchronizing MCP tools |
| [MCP-Flow (2510.24284)](https://arxiv.org/abs/2510.24284) | Facilitating LLM agents to master real-world MCP tools |
| [ToolACE-MCP (2601.08276)](https://arxiv.org/abs/2601.08276) | History-aware routing from MCP tools to the agent web |
| [Declarative Agentic Layer (2601.17435)](https://arxiv.org/abs/2601.17435) | Declarative layer for MCP-based server ecosystems |
| [EE-MCP (2604.09815)](https://arxiv.org/abs/2604.09815) | Self-evolving MCP-GUI agents via automated environment generation |
| [MCP-Cosmos (2605.09131)](https://arxiv.org/abs/2605.09131) | World model-augmented agents for complex MCP task execution |
| [MCP-Universe RL (2608.22167)](https://arxiv.org/abs/2608.22167) | Training MCP tool-use agents via reinforcement learning |
| [MemTool (2507.21428)](https://arxiv.org/abs/2507.21428) | Optimizing short-term memory for dynamic tool calling |
| [LLM Agents Making Agent Tools (2502.11705)](https://arxiv.org/abs/2502.11705) | Agents that create their own tools |
| [LiteCUA (2505.18829)](https://arxiv.org/abs/2505.18829) | Computer as MCP server for computer-use agents |
| [Tool Attention Is All You Need (2604.21816)](https://arxiv.org/abs/2604.21816) | Dynamic tool gating and lazy schema loading |
| [LiveMCP-101 (2508.15760)](https://arxiv.org/abs/2508.15760) | Stress testing and diagnosing MCP-enabled agents |
| [SAFEFLOW (2506.07564)](https://arxiv.org/abs/2506.07564) | Principled protocol for trustworthy autonomous agents |
| [Teaching a Language Model to Speak Tools (2506.23394)](https://arxiv.org/abs/2506.23394) | Tool-aware language model training |
| [Gaming Tool Preferences (2505.18135)](https://arxiv.org/abs/2505.18135) | How LLMs develop tool preferences |
| [Beyond Quantity: Trajectory Diversity (2602.03219)](https://arxiv.org/abs/2602.03219) | Trajectory diversity scaling for code agents |
| [Overthinking Loops (2602.14798)](https://arxiv.org/abs/2602.14798) | Structural risk of overthinking via MCP tools |
| [Agent-Reflex (2610.17953)](https://arxiv.org/abs/2610.17953) | Teaching language agents to act reflectively |
| [ToolSpace (2611.05036)](https://arxiv.org/abs/2611.05036) | Scaling tool-centric environment synthesis |
| [Prompts Don't Protect (2605.18414)](https://arxiv.org/abs/2605.18414) | Architectural enforcement via MCP proxy |

### Domain-specific MCP applications (17 papers)

| Paper | Domain |
|-------|--------|
| [AutoBinder Agent (2602.00019)](https://arxiv.org/abs/2602.00019) | Protein binder design (bioinformatics) |
| [CT-Flow (2603.00123)](https://arxiv.org/abs/2603.00123) | Medical CT interpretation workflow |
| [SUMO-MCP (2506.03548)](https://arxiv.org/abs/2506.03548) | Traffic simulation and optimisation |
| [IoT-MCP (2510.01260)](https://arxiv.org/abs/2510.01260) | Bridging LLMs and IoT systems |
| [MCP for Vision Systems (2509.22814)](https://arxiv.org/abs/2509.22814) | Vision system audit, security, protocol extensions |
| [qibocal-mcp (2612.01515)](https://arxiv.org/abs/2612.01515) | Quantum calibration framework |
| [MCP-based Internet of Experts (2505.01834)](https://arxiv.org/abs/2505.01834) | Wireless environment-aware LLM agents |
| [MCP in Adaptive Transport (2508.19239)](https://arxiv.org/abs/2508.19239) | Transport systems survey |
| [Anemoi (2508.17068)](https://arxiv.org/abs/2508.17068) | Semi-centralized multi-agent system |
| [MCP for HPC (2508.18489)](https://arxiv.org/abs/2508.18489) | Science and high performance computing |
| [Z-Space (2511.19483)](https://arxiv.org/abs/2511.19483) | Enterprise-grade LLM automation |
| [Advancing Multi-Agent Systems via MCP (2504.21030)](https://arxiv.org/abs/2504.21030) | Multi-agent architecture and implementation |
| [Collaborative Human-Agent Protocol (2606.09751)](https://arxiv.org/abs/2606.09751) | Human-agent collaboration protocol |
| [ContextNest (2607.02116)](https://arxiv.org/abs/2607.02116) | Verifiable context governance for autonomous AI agents |
| [LDP: Identity-Aware Protocol (2603.08852)](https://arxiv.org/abs/2603.08852) | Identity-aware protocol for multi-agent LLM systems |
| [AIP: Agent Identity Protocol (2603.24775)](https://arxiv.org/abs/2603.24775) | Verifiable delegation across MCP and A2A |
| [Codebase-Memory (2603.27277)](https://arxiv.org/abs/2603.27277) | Tree-sitter KG for LLM code exploration |

### Protocol comparisons & surveys (5 papers)

| Paper | What it compares |
|-------|-----------------|
| [Survey of Agent Interoperability Protocols (2505.02279)](https://arxiv.org/abs/2505.02279) | MCP vs A2A vs ACP vs ANP |
| [Security Threat Modeling for Agent Protocols (2602.11327)](https://arxiv.org/abs/2602.11327) | Comparative security analysis of MCP, A2A, ACP |
| [Do More Agents Help? (2606.05670)](https://arxiv.org/abs/2606.05670) | Controlled protocol-aligned evaluation of LLM workflows |
| [Matched Capabilities, Different Behaviors (2610.34298)](https://arxiv.org/abs/2610.34298) | Controlled study of MCP vs CLI interfaces |
| [CUBE: Standard for Unifying Agent Benchmarks (2603.15798)](https://arxiv.org/abs/2603.15798) | Unifying benchmark standard |

---

## See also

- [protocollen.md](protocollen.md) — MCP vs A2A vs ACP vs ANP
- [tool-use-en-memory.md](tool-use-en-memory.md) — broader agent capabilities
- [docs/product/indexing.md](../../../docs/product/indexing.md) — cardine's indexing MCP decision
- [docs/product/tools.md](../../../docs/product/tools.md) — tool whitelist and MCP v1 scope
- `data/external/digest/2026-12-08-huggingface*` — raw MCP paper dumps (HF search results)
- `tmp/mcp-papers-abstracts.tsv` — full deduplicated 395-paper TSV (inc. false positives)
- `tmp/mcp-papers-true.tsv` — 105 true MCP-relevant papers
- `bron/digest/SOURCES.md` — MCP-specific HF search queries added 2026-12-08