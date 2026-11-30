# Promote drafts — 2026-W49 — Software design (AI-tijdperk)

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### A Single Pass Captures the Gain of Document Assessment in Retrieval-Augmented Generation

- **Link:** https://arxiv.org/abs/2611.37839v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Software design (AI-tijdperk) _(kw)_
- **Abstract:** Retrieval-augmented generation gives a large language model (LLM) only a few retrieved documents, so outdated or misleading passages can displace useful evidence. Document assessment scores the candidates before generation, and recent systems spend extra LLM calls on repeated judgments or specialized assessor roles. However, it is unclear how much of this work a system with a fixed retriever and answer generator needs. To answer this question, we compare assessment recipes under a matched protocol that fixes the questions, candidate pools, answer generator, and context budget. Across conflict…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Single Pass Captures the Gain of Document Assessment in Retrieval-Augmented Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37839v1


### OS-Omni: Benchmarking Generalist Computer-Using Agents on Long-Horizon Workflows Across Platforms

- **Link:** https://arxiv.org/abs/2611.34232
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Software design (AI-tijdperk) _(kw)_
- **Gist (HF ai_summary):** A live cross-platform benchmark evaluates computer-using agents on long-horizon workflows across Windows, Ubuntu, macOS, iOS, Android, and Web, showing that current agents remain far from platform-robust computer use and trail humans on iOS and macOS.
- **Abstract:** Computer-using agents are increasingly expected to complete realistic user goals rather than isolated GUI actions. However, existing benchmarks typically isolate web, mobile, or desktop environments, leaving it unclear whether a single generalist agent can execute long-horizon workflows that span multiple operating systems and persistent application states. We introduce OS-Omni, a live cross-platform benchmark and execution environment for evaluating computer-using agents across Windows, Ubuntu, macOS, iOS, Android, and Web environments. OS-Omni is released in versioned waves of 300 tasks eac…
- **Upvotes:** 123

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OS-Omni: Benchmarking Generalist Computer-Using Agents on Long-Horizon Workflows Across Platforms
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34232


### RecreationWorld: Scalable and Verifiable Environments for Hybrid Computer-Use Agents

- **Link:** https://arxiv.org/abs/2609.22000
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Software design (AI-tijdperk) _(kw)_
- **Gist (HF ai_summary):** RecreationWorld and RecreationBench evaluate hybrid computer-use agents that interleave graphical exploration with software development to recreate running applications across platforms, revealing limited success on interactive and computed tasks.
- **Abstract:** Computer-use agents (CUAs) have advanced along two separate lines: graphical interaction and software development through code and the command line. Real digital work requires both, interleaved rather than stacked end to end. We study hybrid CUAs that autonomously decide when to explore an interface, implement software, and run and visually verify their artifacts. We introduce RecreationWorld, a five-platform framework built around recreation: given a running reference, an agent must discover its behavior and build a faithful implementation with no prescribed workflow. RecreationWorld provide…
- **Upvotes:** 72

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: RecreationWorld: Scalable and Verifiable Environments for Hybrid Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.22000


### GameLogicBench: Evaluating Coding Agents on Runtime Game Logic with Tick-Level State Assertions

- **Link:** https://arxiv.org/abs/2609.21562
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** Software design (AI-tijdperk) _(kw)_
- **Gist (HF ai_summary):** GameLogicBench evaluates coding agents on 72 Godot gameplay tasks using automated rule-checking across varied scenarios, revealing that agents struggle with repository-scale features and that reliable evaluation requires mutant validation and restricted external access.
- **Abstract:** Coding agents can modify and test code across large software projects. Game development is a domain where agents must implement gameplay rules. A game can end in a valid state even after violating its rules during the run. Current game-development benchmarks replay fixed examples, score videos, or ask another model to judge the result. However, no existing benchmark checks game rules throughout execution across varied evaluator-selected scenarios while ensuring exactly reproducible verdicts. We introduce GameLogicBench, a benchmark of 72 gameplay-logic tasks in Godot projects. An automated ev…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: GameLogicBench: Evaluating Coding Agents on Runtime Game Logic with Tick-Level State Assertions
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.21562

