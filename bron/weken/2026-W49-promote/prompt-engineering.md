# Promote drafts — 2026-W49 — Prompt Engineering

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Iris Content Guard: Conversation Review at Scale

- **Link:** https://arxiv.org/abs/2611.36611
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** An open-weight safety classifier scores user requests and assistant responses across 14 harm categories in a single forward pass, using a pruned mixture-of-experts model fine-tuned with distillation to achieve high F1 and low compute while allowing threshold-based false-positive control.
- **Abstract:** Teams that review logged conversations between users and AI assistants need a classifier that catches policy violations without flooding reviewers with safe content, at a cost low enough to run over large volumes of logs. We introduce Iris Content Guard (ICG), an open-weight safety classifier that scores user requests and assistant responses across 14 harm categories in a single forward pass, reading no policy prompt and generating no text. We built ICG by pruning an in-house mixture-of-experts language model to 18 layers (28.7B total parameters, 3.2B active per token) and fine-tuning it on l…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Iris Content Guard: Conversation Review at Scale
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36611


### Agent Learning from Single-Feedback Deployment Experience

- **Link:** https://arxiv.org/abs/2611.35765
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** A testbed for sequential workspace and AI research tasks enables a self-rewarded exploration method that improves small self-hosted LLM assistants from single-feedback deployment experience by expanding rollouts and using live feedback as reward anchors.
- **Abstract:** The success of LLM agents has attracted growing interest in deploying small-size, self-hosted models to serve as user assistants for everyday work. After deployment, users would like these assistants to improve as they work. In practice, however, tasks arrive sequentially, and users cannot be expected to repeatedly evaluate different attempts at the same task. A common approach is to adapt memories or skills in the agent harness while keeping model parameters fixed. Parameter-based learning provides another promising direction, yet how to effectively train models from such single-feedback dep…
- **Upvotes:** 18

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Agent Learning from Single-Feedback Deployment Experience
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35765


### SafeEvolve: Harness-Policy Co-Evolution from Agent Experience for Safety Alignment

- **Link:** https://arxiv.org/abs/2609.02786
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** SafeEvolve improves LLM agent safety by jointly evolving the interaction harness and policy through experience-driven co-evolution, reducing harmful outputs while preserving utility.
- **Abstract:** The performance of LLM-based agents is jointly shaped by the base model and the harness used when interacting with the environment. This exposes them to safety risks in both harmful final responses and multi-step execution trajectories. Existing safety alignment mechanisms often rely on either external harness updates or policy optimization, yet applying either paradigm in isolation fails to bridge runtime control with intrinsic safety. We propose SafeEvolve, an experience-driven self-evolving framework for agent safety alignment. SafeEvolve leverages safety experience from completed on-polic…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SafeEvolve: Harness-Policy Co-Evolution from Agent Experience for Safety Alignment
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.02786


### Hybrid Computer Use: A Unified Programmatic, Semantic, and Visual Interface for General Agents

- **Link:** https://arxiv.org/abs/2610.41432
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** Hybrid Computer Use unifies programmatic, accessibility-based, and visual interaction channels to improve agent efficiency and success on complex desktop tasks.
- **Abstract:** Computer-use agents increasingly tackle tasks ranging from everyday desktop activities to long-horizon professional workflows. Yet interfaces centered on screenshots and mouse-and-keyboard actions can impose a human-interaction prior, requiring repeated screen interpretation while leaving the computer's semantic and programmatic capabilities underexposed. We argue for exposing these capabilities and letting models choose and combine them. We introduce Hybrid Computer Use (HCU), a unified interface for general agents that combines three complementary channels: programmatic interaction through…
- **Upvotes:** 19

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Hybrid Computer Use: A Unified Programmatic, Semantic, and Visual Interface for General Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.41432


### NorthCUA Technical Report: Turbocharging Computer-Use Agents through Experience at Scale

- **Link:** https://arxiv.org/abs/2611.02102
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** NorthCUA scales computer-use agents via an experience flywheel, recursive self-improvement, staged learning, and reinforcement learning to achieve state-of-the-art open-source GUI and web interaction results.
- **Abstract:** Scaling computer-use agents from individual actions to complex software work requires experience that connects decisions to complete outcomes. We present NorthCUA, an integrated system for turbocharging computer-use agents through experience at scale. Its Experience Flywheel supplies diverse executable tasks to the NorthCUA Harness, which sustains long interactions, records decisions, and checks task outcomes. The Flywheel uses these records to curate verified trajectories. For unsolved tasks, recursive self-improvement evolves reusable skills and preserves verified milestones so later attemp…
- **Upvotes:** 29

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: NorthCUA Technical Report: Turbocharging Computer-Use Agents through Experience at Scale
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.02102


### Mage-VL-Cowork: A Full Training Recipe to Learn Hybrid Computer Use From Evolved Harnesses

- **Link:** https://arxiv.org/abs/2610.40747
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** Mage-VL-Cowork is a 4B hybrid computer-use agent trained via a progressive curriculum and scalable synthetic data generation, achieving state-of-the-art performance on OSWorld-Verified with efficient reasoning.
- **Abstract:** Effective computer-use agents (CUAs) should seamlessly combine visual GUI interaction with code and terminal execution within a single policy. We present Mage-VL-Cowork, a 4B hybrid CUA trained from a general multimodally aligned checkpoint through an end-to-end, progressive five-stage curriculum across midtraining, SFT, and RL. To power this curriculum at scale, Mage-CUA-Forge replaces per-task agent construction with reusable, skill-conditioned generation workflows and application-specific preparers, synthesizing 293,806 desktop and web tasks across 6,915 skills while reducing recurring per…
- **Upvotes:** 24

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Mage-VL-Cowork: A Full Training Recipe to Learn Hybrid Computer Use From Evolved Harnesses
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.40747


### BrickBench: Evaluating Agentic Brick Design

- **Link:** https://arxiv.org/abs/2610.12452
- **Source:** HF q:explore · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Gist (HF ai_summary):** BrickBench evaluates agents on text-conditioned LEGO design requiring physical validity and semantic alignment, revealing that current agents meet basic constraints but lag behind human quality.
- **Abstract:** We propose BrickBench, a benchmark for agentic text-conditioned LEGO-set design. Given a prompt, an agent is tasked with producing an assembly that not only satisfies semantic and design criteria, but that can also be physically built. To do so, it must select parts from a discrete library and reason jointly about local and global constraints. We score validity, alignment, and design across three settings that vary in scale and part availability. We provide BrickAgent, an environment for coding agents to construct, inspect, and validate their designs. We find that leading agents largely satis…
- **Upvotes:** 9

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: BrickBench: Evaluating Agentic Brick Design
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.12452


### Interactive Prompting Assistant: Just-in-Time Requirement Clarification for Agentic Software Development

- **Link:** https://arxiv.org/abs/2611.35585
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Prompt Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Interactive Prompting Assistant: Just-in-Time Requirement Clarification for Agentic Software Development
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35585

