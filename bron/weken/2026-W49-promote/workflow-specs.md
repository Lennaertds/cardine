# Promote drafts — 2026-W49 — Workflow & Specs

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### One Representation to Rule Them All -- Open-Vocabulary Change Detection from Text or Visual Examples

- **Link:** https://arxiv.org/abs/2611.34430
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** OVTSID3 is a training-free framework that unifies region grouping, concept identification, and temporal comparison in DINOv3’s representation space to enable open-vocabulary change detection using either text queries or visual prompts.
- **Abstract:** Open-vocabulary change detection (OVCD) aims to localise user-specified changes without retraining for predefined categories. Existing approaches typically rely on textual descriptions and combine separate models for region proposal, semantic recognition, and temporal comparison. This limits how target concepts can be expressed and makes detection dependent on several intermediate predictions. We introduce OVTSID3, a training-free framework that unifies region grouping, concept identification, and temporal comparison in the representation space of DINOv3. OVTSID3 supports two complementary mo…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: One Representation to Rule Them All -- Open-Vocabulary Change Detection from Text or Visual Examples
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34430


### MediaStormBench-CameraLog: Can Multimodal Models Identify a Camera's Log Curve?

- **Link:** https://arxiv.org/abs/2611.32172
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Abstract:** MediaStormBench is a multimodal benchmark for real-world film and television production, with each subset drawn from MediaStorm's day-to-day work. We release its first subset, MediaStormBench-CameraLog (CameraLogBench), on a common foundational task in footage ingest and initial color grading: identifying the Log curve of a clip without metadata. Cameras record Log footage by compressing a wide range of scene light into code values with a vendor-defined logarithmic curve, and color can be restored correctly only once that curve is known. The curve, however, is recorded only in file metadata,…
- **Upvotes:** 50

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MediaStormBench-CameraLog: Can Multimodal Models Identify a Camera's Log Curve?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.32172


### MeshAxiom: An Agent-Native 3D Foundation Stack for Programmable Worlds

- **Link:** https://arxiv.org/abs/2611.36484
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Abstract:** Agents that build 3D worlds need assets they can inspect, edit and reuse through code, yet dense generators such as TRELLIS.2 and Pixal3D produce hundreds of thousands to millions of triangles from one image. We present MeshAxiom, an agent-native 3D foundation stack for building programmable worlds from explicit low-polygon meshes. Its geometry backend, MeshAxiom-Base, generates vertices and triangles from a single image and a target face count. We train it on 600,000 real-world Unreal Engine (UE) assets, each with fewer than 20,000 faces. On a development set of 500 objects, MeshAxiom-Base a…
- **Upvotes:** 13

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MeshAxiom: An Agent-Native 3D Foundation Stack for Programmable Worlds
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36484


### Cross-Benchmark Transfer from RL on Agentic Coding Tasks

- **Link:** https://arxiv.org/abs/2610.00890
- **Source:** HF q:agentic · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Abstract:** Coding agents often fail in the last mile: they build most of a feature but drop a requirement, test only the cases their implementation already handles, break behavior that was supposed to stay intact, or validate against an unchecked assumption. We ask whether reinforcement learning (RL) on expert-built agentic coding tasks closes this gap, and whether what the agent learns transfers beyond the training distribution. We post-train Kimi K2.7 Code, a 1T-parameter (32B active) open-weight mixture-of-experts model, with RL alone on 1,700 tasks: 1,000 repository tasks graded by hidden fail-to-pa…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Cross-Benchmark Transfer from RL on Agentic Coding Tasks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.00890


### SWE-OPD: On-Policy Distillation for Agentic Coding

- **Link:** https://arxiv.org/abs/2611.21020
- **Source:** HF q:agentic · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Abstract:** In this work, we study on-policy distillation (OPD) for transferring agentic coding capabilities from a large teacher model to a smaller student model. Prior work has focused primarily on reasoning and short-horizon agentic tasks. We present SWE-OPD, a minimal OPD study for software engineering, where the student interacts with executable repositories and the teacher supervises the prefixes visited by the student. Across three teacher--student pairs, two training sources, and three SWE benchmarks, we find that on-policy supervision transfers coding capability: supervision from Qwen3.6-27B inc…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SWE-OPD: On-Policy Distillation for Agentic Coding
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.21020


### Safe Actions Alone Do Not Ensure Safe Agents: Identifying Unfulfilled Obligations with Guard Models

- **Link:** https://arxiv.org/abs/2610.11773
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** Agent safety requires identifying unfulfilled safety-critical obligations, not just forbidden actions, prompting a new benchmark and model to address this overlooked risk.
- **Abstract:** Guard models are increasingly used to safeguard LLM-based agents, primarily by identifying actions that agents are forbidden to perform. However, identifying forbidden actions alone is insufficient to ensure agent safety. In this paper, we argue that agent safety also depends on identifying required yet unperformed safety-critical actions, which we call obligations. Our preliminary study on a popular benchmark for evaluating safety shows that 56.92% of GLM-5.3 trajectories contain unfulfilled obligations, compared with only 30.00% containing forbidden actions. This finding reveals unfulfilled…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Safe Actions Alone Do Not Ensure Safe Agents: Identifying Unfulfilled Obligations with Guard Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.11773


### SWE-Trail: History-Guided Trajectory Collection for Coding Agent Training

- **Link:** https://arxiv.org/abs/2611.02074
- **Source:** HF q:agentctx · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** SWE-Trail improves trajectory collection for coding agents by using past rollouts to guide exploration without exposing history to the agent, yielding better-trained student models.
- **Abstract:** Coding agents solve repository issues through long sequences of exploration, editing, and validation. These trajectories are increasingly used as post-training data, so how they are collected shapes what the trained model learns. A common approach is to sample multiple trajectories independently for each issue and then select or curate them. However, as more trajectories are sampled independently, later trajectories become increasingly redundant, even though earlier trajectories could guide where subsequent collection effort should be spent. A natural way to use this history is to expose it t…
- **Upvotes:** 41

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SWE-Trail: History-Guided Trajectory Collection for Coding Agent Training
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.02074


### SoftwareGym: Scaling Computer-Use Agent Training with Diverse Synthesized Software Environments

- **Link:** https://arxiv.org/abs/2610.12611
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** SoftwareGym automates synthesis of diverse, executable GUI applications to provide scalable training data that improves computer-use agent performance on out-of-domain benchmarks.
- **Abstract:** Computer-use agents (CUAs) are rapidly improving, yet synthesizing diverse and reliable software environments at scale remains challenging. Native application environments require substantial construction and integration effort, which limits application coverage and increases the risk of application-specific overfitting. Browser-hosted environments provide limited interaction depth and workflow complexity. These limitations motivate SoftwareGym, an automated pipeline for synthesizing GUI software environments with diverse interfaces, executable functionality, and runtime-verified behavior. It…
- **Upvotes:** 82

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SoftwareGym: Scaling Computer-Use Agent Training with Diverse Synthesized Software Environments
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.12611


### PersonaCUABench: Benchmarking Computer-Use Agents Serving Diverse Personas

- **Link:** https://arxiv.org/abs/2610.22990
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** PersonaCUABench reveals that computer-use agents frequently fail to satisfy real user requirements and constraints, reducing task completion and satisfaction compared to fixed benchmark instructions.
- **Abstract:** Computer-use agents (CUAs) are commonly evaluated against fixed task specifications, but users may omit requirements, add constraints, or require approval before consequential actions. Completing the benchmark instruction does not guarantee serving the person who asked. We introduce PersonaCUABench, which holds 74 tasks across 11 domains fixed and varies only who asks. A persona agent, playing one of 44 personas in four groups, rewrites each instruction in that user's own words and answers the CUA's questions, while the CUA sees only the dialogue, never the profile or the original instruction…
- **Upvotes:** 19

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: PersonaCUABench: Benchmarking Computer-Use Agents Serving Diverse Personas
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.22990


### CUA-SWE: When Computer-Use Agents Meet Visual Software Engineering

- **Link:** https://arxiv.org/abs/2609.32600
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** CUA-SWE introduces a benchmark and evaluation framework for software engineering agents that use visual interface feedback and interaction to diagnose, repair, and verify code changes.
- **Abstract:** Software development requires more than editing code: developers repeatedly run software, interact with its interfaces, visually inspect its behavior, and use these observations to decide what to change next and whether a change works. Existing coding agents and computer-use agents are largely studied in isolation, leaving this integrated development process underexplored. Diagnosing a runtime interaction failure requires agents to connect visual observations with the responsible code, then use the application again to verify the repair. We introduce CUA-SWE, a benchmark, environment, and eva…
- **Upvotes:** 15

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CUA-SWE: When Computer-Use Agents Meet Visual Software Engineering
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.32600


### RAPO-Sol: Retrieval-Augmented Preference Optimization for Repository-Level Solidity Code Generation

- **Link:** https://arxiv.org/abs/2610.08429
- **Source:** HF q:repocontext · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** RAPO-Sol improves repository-level Solidity generation through retrieval-augmented fine-tuning and preference optimization using semantic perturbations, achieving better accuracy without inference overhead.
- **Abstract:** Smart contracts written in Solidity manage assets, permissions, and irreversible state changes, making code generation both useful and security-critical. Repository-level Solidity generation is challenging because models must synthesize complete contracts or libraries while preserving consistency across state variables, modifiers, events, inheritance, external calls, and access-control logic. We present RAPO-Sol, a two-stage training framework for repository-level Solidity code generation. First, Retrieval-Augmented Fine-Tuning (RAFT) augments each training input with similar Solidity example…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: RAPO-Sol: Retrieval-Augmented Preference Optimization for Repository-Level Solidity Code Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.08429


### TestSuiteBench: Coding Agents Struggle to Generate Strong Test Suites from Specifications

- **Link:** https://arxiv.org/abs/2610.13065
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Gist (HF ai_summary):** TestSuiteBench reveals that coding agents can build software but fail to generate adequate test suites, highlighting a verification gap in autonomous development.
- **Abstract:** Coding agents are increasingly used to create large software projects. While code-generation benchmarks have scaled accordingly to full applications, test-generation benchmarks remain limited to individual functions or bug fixes. In particular, generating complete test suites for complex software from scratch remains unexplored. To address this gap, we introduce TestSuiteBench, a benchmark of 165 open-source applications, each with a structured and detailed specification of intended behavior, a reference implementation, a reference test suite, and on average 74 mutants. Each mutant is generat…
- **Upvotes:** 3

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: TestSuiteBench: Coding Agents Struggle to Generate Strong Test Suites from Specifications
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.13065


### OASIS: Static and Dynamic OpenAPI Specification Inference

- **Link:** https://arxiv.org/abs/2611.36386
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Workflow & Specs _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OASIS: Static and Dynamic OpenAPI Specification Inference
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36386

