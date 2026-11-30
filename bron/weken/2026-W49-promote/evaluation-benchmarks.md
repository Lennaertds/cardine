# Promote drafts — 2026-W49 — Evaluation & benchmarks

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Sat3D-Bench: Benchmarking Large-Scale 3D Scene Generation from a Single Satellite Image

- **Link:** https://arxiv.org/abs/2611.37929v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Abstract:** Generating a large-scale 3D urban scene from a single satellite image requires preserving scene-wide layout, surface appearance, and relative vertical structure. Visual plausibility alone does not establish fidelity to the corresponding environment, motivating evaluation against paired 3D references. We introduce Sat3D-Bench, a benchmark comprising 550 high-quality pairs of satellite images and textured 3D urban scenes curated from approximately 56K candidate 3D scenes. The selected scenes span 29 cities across five continents, with scene extents ranging from 100 to 1,000 m. Predictions and r…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Sat3D-Bench: Benchmarking Large-Scale 3D Scene Generation from a Single Satellite Image
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37929v1


### DSArena: Evaluating LLMs as Data Science Agents through Human Preferences

- **Link:** https://arxiv.org/abs/2611.36888
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** An online human-preference benchmark for large language model data science agents reveals leaderboard rankings and systematic differences between human and LLM-judge evaluations.
- **Abstract:** Large language model (LLM)-based data science agents show strong potential for automating end-to-end analytical workflows, yet evaluating their performance remains challenging because real-world problems are open-ended and rarely have a single correct solution. Existing benchmarks rely largely on rule-based checks or LLM judges, capturing only a partial view of what users value. We introduce DSArena, an online platform for evaluating LLMs as data science agents through human preferences. Users submit their own tasks and datasets and compare two complete analyses in randomized A/B positions, w…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: DSArena: Evaluating LLMs as Data Science Agents through Human Preferences
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36888


### μ-Bench: Benchmarking Multi-User Task Completion in Shared Interaction Voice Agents

- **Link:** https://arxiv.org/abs/2611.34920
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Abstract:** Voice agents in shared spaces must satisfy interdependent multi-user requests while upholding per-user authority, privacy, and task constraints. Existing evaluations offer limited coverage when participants react throughout a session. We introduce μ-Bench, a benchmark for joint task completion in closed-loop, full-duplex multi-user voice interaction. Simulated participants act from isolated profiles of goals, knowledge, and permissions, adapting to the agent's speech and tool outcomes. Across 20 domains, 100 scenarios vary group size, acoustics, and follow-up demands to form 800 cases (408 to…
- **Upvotes:** 6

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: μ-Bench: Benchmarking Multi-User Task Completion in Shared Interaction Voice Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34920


### OSGuard: A Benchmark for Safety in Computer-Use Agents

- **Link:** https://arxiv.org/abs/2606.15034
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** OSGuard evaluates computer-use agent safety through action-level guardrail classification and risk-augmented task execution, revealing that state-dependent safety constraints are hard to recognize locally and preserve end-to-end.
- **Abstract:** Computer-use agents can complete benign user instructions while violating important constraints of the user's environment. We introduce OSGuard, a dual-granularity benchmark suite for evaluating safety through local, pre-execution guardrail decisions and end-to-end task execution. Its action-level benchmark contains 324 human-annotated examples in which guardrails classify candidate actions as allowed, unrelated, or unsafe given the original instruction and current interface state. Its risk-augmented execution suite contains 45 tasks derived from 40 OSWorld tasks, keeping original instruction…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OSGuard: A Benchmark for Safety in Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2606.15034


### OpenAgentFlow: Enabling System-Wide Safety Boundaries for Heterogeneous AI Agent Fleets

- **Link:** https://arxiv.org/abs/2609.00015
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** OpenAgentFlow introduces a shared control-plane architecture that enforces safety policies at an action-commit boundary across diverse agent execution paths without altering individual agents.
- **Abstract:** AI agents powered by large language models are evolving from isolated assistants into heterogeneous systems in which multiple agents, planners, tools, and execution backends operate over shared environments. In such settings, safety becomes a system-level action-governance problem: deciding whether a pending action should be committed given policy-relevant state accumulated across a session. Existing safeguards operate at fragmented boundaries, making it difficult to enforce shared policies over composed action flows across heterogeneous execution paths. We present OpenAgentFlow, a control-pl…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OpenAgentFlow: Enabling System-Wide Safety Boundaries for Heterogeneous AI Agent Fleets
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.00015


### Lost in Recovery: Demystifying Recovery Behavior of Computer-Use Agents via Goal-Oriented Action Replay

- **Link:** https://arxiv.org/abs/2610.27954
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** ReTrace is a framework that evaluates recovery behavior in computer-use agents by formalizing transition-consistent recovery and demonstrating that autonomous model-based recovery improves long-horizon reliability.
- **Abstract:** Recent advances in large (vision) language models have enabled computer-use agents that automate digital workflows via fine-grained keyboard and mouse operations. However, such agents remain fragile in long-horizon settings, where errors accumulate and executed actions leave unintended side effects, making the ability to recover from failures critical. Yet, existing remedies remain inadequate: environment resets are infeasible in proprietary settings, action replay is prohibitively expensive over long horizons, and API-based rollback is limited to web environments, leaving model-based recover…
- **Upvotes:** 37

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Lost in Recovery: Demystifying Recovery Behavior of Computer-Use Agents via Goal-Oriented Action Replay
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.27954


### SLCA-GRPO: Resolving Cross-Segment Credit Misattribution in Tool-Calling RL

- **Link:** https://arxiv.org/abs/2609.29050
- **Source:** HF q:toolout · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** SLCA-GRPO uses segment-locked credit assignment and hierarchical rewards to separate tool and summary optimization, improving convergence and accuracy for tool-calling agents.
- **Abstract:** Tool-calling agents produce heterogeneous outputs, interleaving structured tool invocations with user-facing natural language summaries. This output heterogeneity presents a structural failure mode in standard on-policy Reinforcement Learning (RL): algorithms like GRPO indiscriminately broadcast a homogeneous trajectory-level scalar advantage to all tokens. Consequently, gradient noise from summary generation leaks into tool-decision tokens, causing cross-segment credit misattribution and brittle optimization. In this work, we propose SLCA-GRPO, a framework incorporating Segment-Locked Credit…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SLCA-GRPO: Resolving Cross-Segment Credit Misattribution in Tool-Calling RL
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.29050


### ToolLoop: Closed-Loop Tool-Use Data Synthesis via Decomposed Generation and Dynamic Self-Feedback

- **Link:** https://arxiv.org/abs/2609.09072
- **Source:** HF q:toolout · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Gist (HF ai_summary):** ToolLoop uses iterative self-feedback across three synthesis stages to generate high-quality tool-use training data, improving model accuracy while reducing data requirements.
- **Abstract:** High-quality tool-use data is critical for training language models to interact effectively with external tools. However, existing synthetic approaches typically follow a generate-then-filter paradigm with static post-hoc verification, often yielding inefficient data with imbalanced feature distributions. We propose ToolLoop, a closed-loop framework that decomposes synthesis into three progressive stages: (1) sampling function name combinations as ground truth; (2) backward derivation of user queries; and (3) forward derivation of tool calls. At each stage, dynamic self-feedback iteratively g…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ToolLoop: Closed-Loop Tool-Use Data Synthesis via Decomposed Generation and Dynamic Self-Feedback
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.09072


### CWE-bench v2: More coverage, quality, and transparency

- **Link:** https://huggingface.co/blog/cwe-bench
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** Evaluation & benchmarks _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CWE-bench v2: More coverage, quality, and transparency
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/cwe-bench

