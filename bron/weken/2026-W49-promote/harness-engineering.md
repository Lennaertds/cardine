# Promote drafts — 2026-W49 — Harness Engineering

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Bench the Weights: Can AI Agents Debug Neural Networks?

- **Link:** https://arxiv.org/abs/2611.37936v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** Weight-space programming, the ability to read a network's weights and edit them directly without gradients, is an emerging capability of coding agents. We introduce Bench the Weights, a benchmark that tests whether AI agents can debug neural networks in weight space. Each of its 42 problems is a public pretrained network, from seven domains and with up to 230 million parameters, in which a bug-injection agent has placed two or three targeted bugs. The bugs touch at most 3% of the weights, are hard to spot, resist simple workarounds and can be reversed exactly. A solver agent receives the modi…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Bench the Weights: Can AI Agents Debug Neural Networks?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37936v1


### A Proactive Longitudinal Clinical Agent for ICU Monitoring

- **Link:** https://arxiv.org/abs/2611.37906v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** Intensive care unit (ICU) monitoring requires continuous integration of evolving patient records, yet conventional alarm systems lack comprehensive contextual explanations and patient-specific adaptability, generating redundant alerts and still burdening clinicians with repeated review. We developed ICUGuardian, a longitudinal clinical agentic assistant powered by large-language models. It is a multi-agent system with chronological clinical memory that coordinates ICU-specific tools and draws on clinical guidelines to support proactive monitoring and free-text interaction with clinicians. In…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Proactive Longitudinal Clinical Agent for ICU Monitoring
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37906v1


### OmniEdu: Open Foundation Models for Learning and Teaching

- **Link:** https://arxiv.org/abs/2609.23088
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** OmniEdu is a family of instruction-tuned educational foundation models that improve K-12 problem solving, curriculum understanding, and tutoring through capability-balanced training data.
- **Abstract:** Educational foundation models must solve problems, understand curriculum structure, diagnose learner difficulties, and provide appropriate instructional support. Existing educational language models often focus on either problem solving or tutoring, with training mixtures organized by source or task rather than capability. We present OmniEdu, an open family of foundation models for K-12 learning and teaching. Its instruction-tuning corpus combines over 100 educational resources and general instruction sources, organized around four capabilities: subject competence, curriculum grounding, diagn…
- **Upvotes:** 56

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OmniEdu: Open Foundation Models for Learning and Teaching
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.23088


### BaseRSI: Recursive Self-Improvement of a Base Vision-Language Model via Training-Free Harness Internalization

- **Link:** https://arxiv.org/abs/2611.24578
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** BaseRSI internalizes harness improvements into a base model's weights through training-free, block-wise activation-guided edits, enabling recursive self-improvement that improves vision-language reasoning.
- **Abstract:** Recursive self-improvement (RSI) is moving from the harness of prompts and tools around a base model toward the model itself. However, existing RSI still faces key challenges, including harness-bound gains that stay outside the base model, black-box supervision that reads only the model's outputs, and imprecise edits whose site and strength are fixed in advance. To address these challenges, we propose BaseRSI, a new paradigm of Recursive Harness Internalization: the base model improves its harness, then writes what the harness adds into its own weights through training-free edits, round after…
- **Upvotes:** 85

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: BaseRSI: Recursive Self-Improvement of a Base Vision-Language Model via Training-Free Harness Internalization
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.24578


### TRACES: Proactive Safety Auditing for Multi-Turn LLM Agents via Trajectory-State Modeling

- **Link:** https://arxiv.org/abs/2605.27690
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** TRACES is a proactive auditor that predicts emerging safety risks in multi-turn LLM agent trajectories by modeling hidden-state dynamics, enabling early intervention without step-level annotations.
- **Abstract:** LLM agents increasingly operate through multi-turn tool use and environment interaction, where safety risks often emerge from intermediate steps long before they surface in the final outcome. Reactive auditing is therefore insufficient: post-hoc diagnosis frequently misses the chance to flag risks while they are unfolding. We propose TRACES, a representation-based proactive auditor that learns prefix-level trajectory risk states from the hidden representations of an observer LLM. TRACES induces latent mechanism features from step representations and models their temporal evolution to estimate…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: TRACES: Proactive Safety Auditing for Multi-Turn LLM Agents via Trajectory-State Modeling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2605.27690


### StepSafe: Learning Timely Intervention with Context-Aware Safety Reasoning

- **Link:** https://arxiv.org/abs/2610.20960
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** ASPO trains step-level guardrails to time interventions by aligning actions to risk stages and distilling reasoning from self-generated feedback, improving safety-utility tradeoffs.
- **Abstract:** Safety in agentic systems is inherently sequential: whether an action is safe depends on prior actions, tool outputs, information disclosures, and interactions among agents. Recent work has shifted agent safety guardrails from post-hoc trajectory-level assessment toward step-level action diagnosis and proactive risk prediction, yet existing training objectives provide limited supervision for how step evidence accumulates over time and when it becomes sufficient to justify intervention. We propose \methodlong~(ASPO): a training framework for step-level timely intervention. Pre-fix level stage…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: StepSafe: Learning Timely Intervention with Context-Aware Safety Reasoning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.20960


### Communication-aware Synthesis of Safe Controllers for Discrete-Time Linear Multi-Agent Systems with Distributed k-Hop Observation

- **Link:** https://arxiv.org/abs/2610.00925
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** Distributed observers and robust safe invariant sets are jointly designed via LMI optimization to ensure multi-agent safety despite remote-state estimation errors.
- **Abstract:** This paper studies communication-aware safe control for discrete-time linear multi-agent systems under limited information exchange. The main challenge lies in the coupling between remote-state estimation and safe controller design, since estimation errors affect the state evolution through the controller gains, while the controller design must account for the resulting observer-induced state perturbations to guarantee safety. To address this challenge, a distributed k-hop observer is developed to reconstruct unavailable remote states, and a uniform observer-error bound is derived. The effect…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Communication-aware Synthesis of Safe Controllers for Discrete-Time Linear Multi-Agent Systems with Distributed k-Hop Observation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.00925


### HazardAuditor: From Executable Threats to Safer Computer-Use Agents

- **Link:** https://arxiv.org/abs/2609.15134
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** HazardAuditor provides execution-grounded safety supervision for computer-use agents and introduces Guard Policy Optimization to align generative guard training with sequence-level safety outcomes.
- **Abstract:** Computer-use agents increasingly interact with browsers, terminals, file systems, and external services, introducing safety risks that emerge through runtime behavior rather than generated content alone. Existing guard models target static prompts and responses and are poorly suited to agent execution; existing executable safety platforms produce evaluation verdicts rather than the normalized supervision a guard model needs to learn across heterogeneous agent frameworks. We introduce HazardAuditor, an execution-grounded framework that closes both gaps. Its infrastructure runs heterogeneous ag…
- **Upvotes:** 16

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: HazardAuditor: From Executable Threats to Safer Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.15134


### AgentHorizon: Evaluating Agentic Judges for Long-Horizon Computer-Use Tasks

- **Link:** https://arxiv.org/abs/2610.11050
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Gist (HF ai_summary):** AgentHorizon introduces a benchmark for evaluating automatic judges on long computer-use trajectories, revealing that even advanced agentic judges struggle to verify hidden evidence of task completion across extended interaction histories.
- **Abstract:** Computer-use agents are capable of completing complex tasks, increasing the use of automatic judges to determine success, either for training or for evaluation without human involvement. Despite their flexibility, their reliability on long tasks spanning multiple applications remains unclear. A trajectory, composed of long sequences of screenshots and actions, may appear complete, but in reality violates constraints from the instruction or introduces an unwanted side effect. To identify these errors, a judge needs to examine the trajectory with respect to the user's instruction. To this end,…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AgentHorizon: Evaluating Agentic Judges for Long-Horizon Computer-Use Tasks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.11050


### Swarms, Flocks, Gangs: How to build, train, and evaluate multi-agent systems

- **Link:** https://huggingface.co/blog/training-swarms
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Swarms, Flocks, Gangs: How to build, train, and evaluate multi-agent systems
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/training-swarms


### STAGE-Med: A Multi-Agent Framework for Interactive Medical Diagnosis Based on Structured Action Spaces and Global Exploration

- **Link:** https://arxiv.org/abs/2611.35332
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: STAGE-Med: A Multi-Agent Framework for Interactive Medical Diagnosis Based on Structured Action Spaces and Global Exploration
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35332


### Collective Intelligence or Collective Error? Social-Epistemic Dynamics in Diverse Multi-Agent Societies

- **Link:** https://arxiv.org/abs/2611.35547
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Collective Intelligence or Collective Error? Social-Epistemic Dynamics in Diverse Multi-Agent Societies
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35547


### ReasModel: An Asynchronous Multi-Agent System for End-to-End Mathematical Modeling

- **Link:** https://arxiv.org/abs/2611.35569
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ReasModel: An Asynchronous Multi-Agent System for End-to-End Mathematical Modeling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35569


### WeaveMX: Zero-Code Orchestration of Structured Multi-Agent Systems for Asset Generation

- **Link:** https://arxiv.org/abs/2611.35783
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: WeaveMX: Zero-Code Orchestration of Structured Multi-Agent Systems for Asset Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35783


### ChipArc: Auditable Multi-Agent RTL Generation, Repair and Optimization with Verifier-Gated Memory

- **Link:** https://arxiv.org/abs/2611.37679
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ChipArc: Auditable Multi-Agent RTL Generation, Repair and Optimization with Verifier-Gated Memory
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37679


### Multi-Agent Reinforcement Learning for V2X Resource Allocation: Disentangling MARL Challenges Through Benchmarking

- **Link:** https://arxiv.org/abs/2603.06607
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Multi-Agent Reinforcement Learning for V2X Resource Allocation: Disentangling MARL Challenges Through Benchmarking
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2603.06607


### AD-CARE: A Criteria-guided LLM Agent Framework for Alzheimer's Disease Dementia Assessment from Heterogeneous Routine Clinical Data

- **Link:** https://arxiv.org/abs/2603.25322
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AD-CARE: A Criteria-guided LLM Agent Framework for Alzheimer's Disease Dementia Assessment from Heterogeneous Routine Clinical Data
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2603.25322


### An Empirical Study of Multi-Agent Collaboration for Automated Research

- **Link:** https://arxiv.org/abs/2603.29632
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: An Empirical Study of Multi-Agent Collaboration for Automated Research
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2603.29632


### Multi-Agent Systems are Mixtures of Experts: Who Becomes an Influencer?

- **Link:** https://arxiv.org/abs/2605.25929
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Multi-Agent Systems are Mixtures of Experts: Who Becomes an Influencer?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2605.25929


### Modeling multi-agent motion dynamics in immersive rooms

- **Link:** https://arxiv.org/abs/2511.08763
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Modeling multi-agent motion dynamics in immersive rooms
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2511.08763


### AMoRE: An agentic framework for end-to-end metamorphic testing of web applications

- **Link:** https://arxiv.org/abs/2611.37418
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AMoRE: An agentic framework for end-to-end metamorphic testing of web applications
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37418


### Reinforcement Building: Toward Self-Improving Harnesses for Defensive Software Security Agents

- **Link:** https://arxiv.org/abs/2611.36559
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Harness Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Reinforcement Building: Toward Self-Improving Harnesses for Defensive Software Security Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36559

