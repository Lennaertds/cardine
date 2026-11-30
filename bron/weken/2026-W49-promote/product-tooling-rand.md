# Promote drafts — 2026-W49 — Product / tooling-rand

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### MultiVerse: A Trustworthy Tool-Use Benchmark for Real-World Task Delegation under Harnesses

- **Link:** https://arxiv.org/abs/2611.37957v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Product / tooling-rand _(kw)_
- **Abstract:** As agents improve, users delegate increasingly complex tasks involving sequences of tool calls across multiple services. These requests are often incomplete or constrained, requiring agents to ask for clarification or follow instructions that change how they ordinarily use tools and communicate. Moreover, users often make requests through end-user harnesses, such as Hermes and OpenClaw, which change how models act. Therefore, a tool-use benchmark for such tasks must use realistic service interfaces, support multi-turn user interaction, assess instruction-based behavioral steering, and compare…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MultiVerse: A Trustworthy Tool-Use Benchmark for Real-World Task Delegation under Harnesses
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37957v1


### AutoMaster: Autonomous Post-Training by Making the Same Model a Better Teacher

- **Link:** https://arxiv.org/abs/2611.26510
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Product / tooling-rand _(kw)_
- **Abstract:** Task success alone does not specify which behaviors post-training should reinforce. Even successful teacher trajectories can contain unsupported assumptions, unproductive repetition, or superficial verification. We propose Skill-FT (Skill-Guided Fine-Tuning), which uses natural-language skills to suppress undesirable habits and elicit underrepresented effective behaviors during teacher rollouts, then fine-tunes a target model on the resulting trajectories. We introduce AutoMaster, an autonomous post-training system in which an LLM agent develops these interventions through trajectory analysis…
- **Upvotes:** 16

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AutoMaster: Autonomous Post-Training by Making the Same Model a Better Teacher
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.26510


### Evidence-Governed Adoption of Self-Generated Updates in Autonomous AI Agents

- **Link:** https://arxiv.org/abs/2611.16378
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Product / tooling-rand _(kw)_
- **Gist (HF ai_summary):** A governance framework separates generation from adoption of self-modifying autonomous-agent changes, using fresh paired audits, non-inferiority checks, and calibrated statistical bounds to confirm improvements before bounded deployment.
- **Abstract:** Autonomous agents modify prompts, memories, tools, workflows, and policies using interaction histories. Yet a plausible modification is not necessarily suitable for persistent adoption: candidate selection is adaptive, evaluators may be imperfect, and local gains can hide degradation against an earlier baseline. We introduce Evidence-Governed Evolution (EGE), a framework for governing adoption of self-generated agent modifications. EGE separates candidate generation from confirmatory adoption, evaluates frozen candidates on fresh paired audits, requires meaningful improvement on a prespecifie…
- **Upvotes:** 9

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Evidence-Governed Adoption of Self-Generated Updates in Autonomous AI Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.16378


### HybridCUA: Learning to Orchestrate GUI and CLI for Computer-Use Agents

- **Link:** https://arxiv.org/abs/2609.38008
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Product / tooling-rand _(kw)_
- **Gist (HF ai_summary):** HybridCUA combines GUI and CLI interactions through supervised fine-tuning and reinforcement learning with CLI-aware rewards, improving computer-use agent accuracy across platforms.
- **Abstract:** Computer use agents (CUAs) have demonstrated strong capabilities in completing digital tasks. However, existing CUAs either rely solely on graphical user interface (GUI) interactions, which are often inefficient and error prone, or augment GUI interactions with application specific APIs or tools, which require substantial engineering effort and are difficult to scale across applications. We argue that the next generation of CUAs should combine GUI interactions with the command line interface (CLI), leveraging the generality of the GUI and the efficiency of shell commands. A critical challenge…
- **Upvotes:** 24

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: HybridCUA: Learning to Orchestrate GUI and CLI for Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.38008


### CUA-Master: Scaling Computer-use Agents through Open-World Recursive Improvements

- **Link:** https://arxiv.org/abs/2611.03126
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Product / tooling-rand _(kw)_
- **Gist (HF ai_summary):** CUA-Master uses nested recursive loops with open-world data and feedback-driven retries to continuously improve computer-use agents across diverse benchmarks.
- **Abstract:** Despite recent advances in CUAs, their development remains constrained by the limited diversity, controllability, and reliability of interaction data. Moreover, conventional optimization pipelines lack iterative feedback, while existing recursive improvement approaches often rely on self-generated experiences, limiting ability expansion and yielding diminishing returns. To address these challenges, we introduce CUA-Master, a nested double-loop recursive improvement framework. At the system level, an outer world-data-model flywheel continuously incorporates open-world corpus and leverages evol…
- **Upvotes:** 50

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CUA-Master: Scaling Computer-use Agents through Open-World Recursive Improvements
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.03126

