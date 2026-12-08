# Step 2 — Choose the conditions

> **Role:** Which variants of structure, docs, and search layer you measure against each other, each time with one change.
> **Not here:** how you run them ([protocol](3-protocol.md)).

There are **two independent ablation axes**: the structure/docs axis and the search layer axis. The bachelor thesis measures both: structure C0–C6 against search I0–I3.

## Axis A: structure & docs (C0–C6)

Compare **one** change at a time (ablation, §19). Possible conditions:

| Code | Condition | What you remove or add |
|------|----------|-------------------------------|
| **C0** | No agent context | `AGENTS.md`, `.cursorrules` and `.cursor/rules/` gone; `docs/` stays |
| **C1** | Current state | Nothing changed |
| **C2** | New skeleton | After the reorganisation from [bestaand-project](../existing-project/INDEX.md), or the kit for a new project |
| C3 | C2 without the map | Only `docs/INDEX.md` removed |
| C4 | C2 without `make check` | the check command removed from `AGENTS.md` and `Makefile` |
| C5 | C2 with a folder tree | A full tree added to `AGENTS.md` |
| C6 | No docs | `docs/` and every `.md` removed (as in §20: shows whether docs add anything) |

For a first measurement **C0, C1 and C2** are enough. C3 to C6 are ablations that show *which* part makes the difference. That is where a bachelor thesis contributes.

## Axis B: search layer (I0–I3)

**The search layer determines how the agent finds files and symbols during a task.** Each layer changes only the retrieval mechanism; everything else (model, prompt, structure) stays fixed. All four layers expose the **same tool interface** so the agent's strategy does not need to change — only the speed and quality of results differ.

| Code | Layer | What it uses | Typical latency | Typical recall | Token cost per call |
|------|-------|-------------|----------------|---------------|-------------------|
| **I0** | No search | The agent has no search tool. It must navigate via known paths, `read`, and enumeration (`ls`, `glob`). This is the baseline — how much does *any* search help? | — | — | 0 (but more read turns) |
| **I1** | Live grep | `rg --no-heading -n -m 20 '<query>'` — raw regex search over the workspace. No index, no symbol knowledge. Every run starts cold. | Fast for small repos (≤100ms); slows with repo size | High precision, low recall (you must guess the right term) | Low per call, but many calls |
| **I2** | Trigram index (Zoekt) | `mcp__jarvis__searchCode` — Zoekt trigram index built by `jarvis index`. Substring/regex, ranked by trigram match. The same repo only needs to be indexed once. | Very fast (≈10–50ms) regardless of repo size | High precision + good recall (trigram matching is fuzzy) | Low |
| **I3** | Vector embeddings | A semantic search backend (library TBD: ChromaDB, Qdrant, or custom). Converts query + code to embeddings, retrieves by cosine similarity. Best for "conceptual" queries where the exact term is unknown. | Slowest (embedding inference ≈200–500ms per query) | Recall depends on embedding quality; can find conceptually related code without term overlap | Highest (embedding API calls) |

### Hypothesis

| Layer | Expected pass rate | Expected tokens per solved task | Expected tool calls |
|-------|-------------------|-------------------------------|---------------------|
| I0 | Lowest | Very high (agent uses read turns to explore) | Fewest search calls, most read calls |
| I1 | Low–medium | High (many rg calls, trial-and-error queries) | Many small search calls |
| I2 | High | Medium (fewer but better queries; ranked results) | Fewer search calls, faster task completion |
| I3 | Medium–high | Medium–high (embedding cost per call) | Fewest search calls, but expensive per call |

### When to use which layer in practice

| Situation | Recommended layer |
|-----------|-----------------|
| You know the exact name or pattern | I2 (Zoekt) — fastest, most precise |
| You know *roughly* what you need but not the name | I3 (embeddings) — finds by concept |
| The repo is tiny or you're in a fresh clone | I1 (grep) — no index needed |
| The agent should prove it can navigate the project structure | I0 (no search) — forces structural reading |

### Open questions (for the thesis)

1. **I2 vs I1:** How much does a pre-built index improve pass rate over live grep? Cursor's §69 suggests "a lot" — is that true for small repos too?
2. **I3 vs I2:** Are semantic embeddings worth the extra token cost and latency for code search? Paper "Is Grep All You Need?" (2605.15184) suggests not — but does that hold for conceptual tasks?
3. **I0 vs I1:** Does providing *any* search tool matter more than the *type* of search?

### Combined measurement design

The bachelor thesis runs a **full factorial** design: every task × every C-condition × every I-condition. That is 6 tasks × 4 C-conditions × 4 I-conditions × 3 repetitions = **288 runs** for one repo. A pragmatic cut: fix C to C1 (current state) and measure only the I-axis first (6 × 1 × 4 × 3 = 72 runs). Then fix I to I2 (best guess) and measure the C-axis (6 × 4 × 1 × 3 = 72 runs). Total: 144 runs.
