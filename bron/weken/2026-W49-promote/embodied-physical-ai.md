# Promote drafts — 2026-W49 — Embodied & Physical AI

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Grounded in Imagination: Belief-Guided Embodied Task Planning in Uncertain, Dynamic Environments

- **Link:** https://arxiv.org/abs/2611.37955v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** A robot in a household faces heterogeneous uncertainty: unknown object locations, unstated arrangement preferences, and a housemate who might move things by unclear habits. Such settings require planning that is grounded in imagination: driven not only by the observed state, but also by beliefs about task-relevant unknowns. This leads to two challenges: identifying and representing the task-relevant unknowns among the unbounded possibilities of an open world and revising them from new observations. To address these challenges, we propose BeliefAct, an LLM-based planning framework that identif…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: Grounded in Imagination: Belief-Guided Embodied Task Planning in Uncertain, Dynamic Environments
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37955v1


### CogACT2: Pretraining Simple Vision-Language-Action Models for Strong and Generalizable Robotic Manipulation

- **Link:** https://arxiv.org/abs/2611.37948v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Since the emergence of vision-language-action (VLA) models, research in generalist robot manipulation has increasingly focused on more complex models, incorporating diverse priors and broader modeling frameworks. While they have delivered increasingly strong results, we investigate how far a simple, general-purpose VLA architecture can go through effective supervision and pretraining. We present CogACT2, a deliberately simple VLA model for generalist robot manipulation. Our model combines a vision-language model with an action transformer and contains only 2.4B total parameters. We curate het…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: CogACT2: Pretraining Simple Vision-Language-Action Models for Strong and Generalizable Robotic Manipulation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37948v1


### COMPASS: Bridging Agentic Reasoning and Dexterous Policies via Compiled Task Fields

- **Link:** https://arxiv.org/abs/2611.37941v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Everyday manipulation requires both reasoning and dexterity. A robot must interpret vague instructions, distinguish targets from similar distractors, keep track of progress, and plan spatial arrangements, while also performing precise, coordinated actions. Vision-language model (VLM) agents handle the reasoning well, but they are too slow and coarse for real-time control, whereas visuomotor policies show the opposite strengths. We present COMPASS (COMpiled Potentials for Action Selection and Steering), which bridges agentic reasoning and dexterous control through compiled task fields. Before…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: COMPASS: Bridging Agentic Reasoning and Dexterous Policies via Compiled Task Fields
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37941v1


### Parvulus: A 10M-Scale World Action Model for Robot Manipulation

- **Link:** https://arxiv.org/abs/2611.37870v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Vision-based robot manipulation increasingly relies on multi-billion parameter models. However, standard imitation learning uses capacity inefficiently. In this work, we show that latent physical grounding improves policy representations. Auxiliary generative decoders ground representations in spatial geometry and dynamics during training. These decoders detach entirely at inference. Trained from scratch on the LIBERO corpus, our 9.9M parameter policy, Parvulus, achieves a 90-92\% success rate. It operates at $>100\,\text{Hz}$ with $<10\,\text{ms}$ latency. By matching models over $100\times$…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: Parvulus: A 10M-Scale World Action Model for Robot Manipulation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37870v1


### ALV: Advancing Whole-Body Intelligence in Reverse, from Action to Language to Vision

- **Link:** https://arxiv.org/abs/2611.37854v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** ALV is a progressive framework that learns action, language, and vision in sequence, using tracker-verified motion, a language-conditioned flow policy, and visual post-training to enable robust humanoid whole-body control and improve VLA training.
- **Abstract:** Vision-language-action and world-action models have advanced robotic manipulation by learning from large-scale demonstrations. Yet extending this recipe to humanoids is challenging: whole-body demonstrations are scarce, and imperfect motion can compromise balance. We argue that whole-body intelligence should instead be built from the body up, establishing reliable motor capabilities before introducing language and vision. We present ALV, a progressive framework that learns Action, Language, and Vision in this order. First, we construct an execution-grounded action space from tracker-verified…
- **Upvotes:** 16

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: ALV: Advancing Whole-Body Intelligence in Reverse, from Action to Language to Vision
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37854v1


### ArtReveal: Articulated Object Generation with Progressive Updates to Newly Revealed Structure

- **Link:** https://arxiv.org/abs/2611.36394
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** ArtReveal is a feed-forward model that generates and progressively refines articulated 3D assets from limited visual evidence, with new benchmarks for evaluation.
- **Abstract:** Generating articulated 3D assets is essential for embodied agents, real-to-sim modeling, and AR/VR content creation. Humans guess how the parts of a closed object move and what is inside, and revise the guess as interaction reveals more. An agent needs the same, a model that generates an initial articulated asset from limited visual evidence and updates its geometry, appearance, and joints as new evidence arrives. Existing generators produce an asset once, and neither 3D inpainting nor multi-state reconstruction refines it progressively. We present ArtReveal, to our knowledge the first feed-f…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: ArtReveal: Articulated Object Generation with Progressive Updates to Newly Revealed Structure
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36394


### CoSMo: A Compact Spectral Space of Body Motion in Video

- **Link:** https://arxiv.org/abs/2611.33296
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** We introduce CoSMo, a compact spectral space of body motion in video, in which each motion is a single code that can be compared and edited without training, transferred to a new subject, interpolated, composed, scaled in intensity and detail, or sampled anew. Our encoder expresses how a clip's DINOv2 features change over time in a fixed temporal basis, the discrete cosine transform (DCT), and compresses this change into 384 numbers. Because each frequency band is the same cosine pattern in every code, codes are aligned in time, ordered from coarse to fine, and can be blended or added without…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: CoSMo: A Compact Spectral Space of Body Motion in Video
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.33296


### Jojo4D: Bundle Adjustment Strikes Back in Dynamic Scenes

- **Link:** https://arxiv.org/abs/2611.37946
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Accurate 4D reconstruction from a few cameras offers a flexible way to reconstruct dynamic scenes for spatial measurement and robotic interaction. Cameras may be stationary, moving, or mixed, with unknown calibration, making joint recovery of camera parameters and evolving scene geometry in a shared coordinate frame essential. Recent feed-forward models make dense reconstruction from dynamic multi-camera video increasingly accessible, but plausible predictions alone do not ensure geometric consistency. Optimization-based methods further refine dynamic multi-camera reconstructions, yet substan…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: Jojo4D: Bundle Adjustment Strikes Back in Dynamic Scenes
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37946


### Skeptic: Grounding Failure Diagnosis for Robot Skill Discovery

- **Link:** https://arxiv.org/abs/2611.33560
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Robot agents discover reusable skills by revising programs from execution feedback and retaining experience for later tasks. This process can fail when an agent treats an unsuccessful program as evidence that the task is physically impossible, ending exploration with revision budget remaining. We study this failure in Qwen3.8-27B and examine two decisions that shape skill discovery: I) how execution failures are diagnosed, and II) which lessons enter the shared skill library. Failure diagnosis requires the agent to reconstruct physical action effects from multimodal traces, while independent…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: Skeptic: Grounding Failure Diagnosis for Robot Skill Discovery
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.33560


### RoboScope Kit: Unified Interfaces for Fast and Scalable Embodied-AI Evaluation

- **Link:** https://arxiv.org/abs/2611.03850
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Evaluating embodied-AI policies in closed loop across simulation benchmarks such as LIBERO and RoboTwin requires repeated integration, as each benchmark defines its own evaluator, observation layout, and action convention. Evaluation can also be slow: with a StarVLA checkpoint, the 5,000 episodes of RoboTwin Easy take 17.5 hours on four RTX PRO 5000 GPUs. Profiling the official StarVLA evaluators identifies two bottlenecks: alternating between one simulator and inference leaves the GPU at only 14.3% average utilization on LIBERO-Long, while rendering at every control step on RoboTwin means an…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: RoboScope Kit: Unified Interfaces for Fast and Scalable Embodied-AI Evaluation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.03850


### SAVE-WAM: Speculative Action Verification with Environment Feedback for Asynchronous World-Action Models

- **Link:** https://arxiv.org/abs/2611.36361
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** SAVE-WAM is a training-free post-generation feedback mechanism that verifies asynchronously generated actions against synchronous trajectories and triggers replanning, improving success and efficiency of asynchronous World-Action Models.
- **Abstract:** Large generative robot policies often adopt asynchronous inference to reduce execution latency, but this introduces generation discrepancy: actions are generated from observations obtained before all previously predicted actions have been executed. Although existing methods attempt to mitigate this discrepancy through calibration during action generation, there lacks feedback from newer observations affected by ongoing execution. As a result, action generation remains "open-looped", allowing accumulated prediction errors and eventually causing the trajectory to deviate from the synchronous in…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: SAVE-WAM: Speculative Action Verification with Environment Feedback for Asynchronous World-Action Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36361


### LightDecision-1: An Open-Vocabulary Probabilistic Multimodal Decision Model

- **Link:** https://arxiv.org/abs/2611.37375
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** A family of open-vocabulary multimodal decision models produces calibrated probability distributions over natural-language action or answer options in a single forward pass, using permutation-equivariant option scoring and reinforcement-learning-based post-training, and achieves strong embodied-agent results.
- **Abstract:** A visual agent acts on what it sees, and needs to observe at each step to make fast and scene-grounded decisions. However, existing System-1 decision models risk disrupting visual-semantic representations through reused vocabulary tokens, struggle to capture option interactions without order sensitivity, and scale poorly to large option sets. Thus, we introduce LightDecision-1, a family of 4B and 27B open-vocabulary multimodal System-1 decision models that produce a probability distribution over a variable set of natural-language options in a single forward pass. These options can describe ac…
- **Upvotes:** 45

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: LightDecision-1: An Open-Vocabulary Probabilistic Multimodal Decision Model
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37375


### WISER-RL: A Wake-Sleep Learning Mechanism for Robot Reinforcement Learning from One Demonstration

- **Link:** https://arxiv.org/abs/2611.34043
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** A robot learning from one human demonstration may rarely succeed on its own, leaving reinforcement learning (RL) with little reward feedback. We introduce WISER-RL ({W}ake--sleep policy improvement loop, {I}mitation, and {S}elective {E}xperience {R}eplay), a composite reinforcement learning framework that turns assisted practice into autonomous control. During wake, GPTDAgger monitors disagreement among actions sampled by a diffusion policy. When disagreement crosses a threshold, a frozen GPT controller uses retrieved experience to continue the episode. During sleep, Conflict-Aware Experience…
- **Upvotes:** 28

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: WISER-RL: A Wake-Sleep Learning Mechanism for Robot Reinforcement Learning from One Demonstration
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34043


### SuperNav-1.5: Structured Spatial Memory For Agentic Navigation Systems

- **Link:** https://arxiv.org/abs/2611.29912
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** SuperNav-1.5 uses an agent-built spatial memory and agent-guided relocalization to enable efficient multi-session robot navigation to successive object goals.
- **Abstract:** This paper addresses the challenge of scene-level memory design for efficient navigation across sessions and successive object goals. Recent methods commonly represent a scene using scene graphs or image--text records. However, dense scene-graph representations impose substantial reasoning and context overhead on multimodal large language models, while image--text records cannot be directly converted into executable geometric routes. To address these limitations, we propose SuperNav-1.5, an agentic navigation system equipped with a structured spatial memory constructed by the agent. The memor…
- **Upvotes:** 25

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: SuperNav-1.5: Structured Spatial Memory For Agentic Navigation Systems
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.29912


### LEAP: Lean as Policy for Verifiable Robot Control

- **Link:** https://arxiv.org/abs/2611.36564
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** A language-model agent writes feasible action sets in Lean 4, enabling selection and verification of robot actions before execution, validated on manipulation benchmarks.
- **Abstract:** A manipulation task such as picking up a mug admits many valid actions: the mug can be grasped by its handle or its rim and lifted along countless paths. Yet vision-language-action models, Code-as-Policies and human teleoperation each generate a single action whose validity is found only by running it on the robot. We argue for the opposite order: first define all valid actions, then choose one. We introduce LEAP (Lean-as-Policy), in which a language-model agent writes the feasible set of a task as a Lean 4 action family over a shared library of physical laws, separating goal, physics and emb…
- **Upvotes:** 24

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: LEAP: Lean as Policy for Verifiable Robot Control
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36564


### RoboHarness-RL: Agentic Reinforcement Learning for VLM-Based Robot Manipulation

- **Link:** https://arxiv.org/abs/2611.32016
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** RoboHarness-RL improves compact open-weight vision-language models for robot manipulation through agentic reinforcement learning with tool calls and hierarchical memory, raising success rates on manipulation benchmarks.
- **Abstract:** Agentic harnesses enable frontier vision-language models (VLMs) to manipulate robots through perception, planning, and control tools, yet achieving comparable performance with compact open-weight VLMs remains challenging. We present RoboHarness-RL, an agentic reinforcement learning framework for improving VLM-based robot manipulation through tool calls. Starting from supervised fine-tuning on successful teacher demonstrations, the VLM further improves through multi-turn reinforcement learning with task-outcome rewards, without relying on vision-language-action models or world action models. T…
- **Upvotes:** 11

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: RoboHarness-RL: Agentic Reinforcement Learning for VLM-Based Robot Manipulation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.32016


### Endogenous and Exogenous Memory for World Action Models

- **Link:** https://arxiv.org/abs/2611.35690
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** EM-WAM combines goal-driven and event-driven memories to help world action models retain relevant past information and react to unexpected events during long-horizon manipulation, achieving strong benchmark and real-robot results.
- **Abstract:** World action models (WAMs) are effective at short-horizon manipulation skills, but extending them to long-horizon tasks requires remembering earlier information that is no longer visible. Existing methods typically either retain all past frames, or compress frames by their position in the episode rather than by their content, or select what to keep by content but rely on additional supervision. Moreover, even when the relevant frame is kept, an unexpected event, which cannot be predicted from the observed history, is often visible in a small region for only a few frames, so the policy may not…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: Endogenous and Exogenous Memory for World Action Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35690


### VideoCoS: When Do Executable World States Help Video Reasoning and Generation?

- **Link:** https://arxiv.org/abs/2611.35375
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** Representing video world state as executable Blender programs improves reasoning and generation for explicit 3D geometric tasks but not for noisy or physically realistic tasks, motivating hybrid code-diffusion world models.
- **Abstract:** Video reasoning and generation often depend on the underlying world state, e.g., scene entities, their spatial layouts, and object and camera motion. We investigate whether and when representing this state as an executable program improves video reasoning, generation, and embodied planning. We introduce a unified read-write formulation that casts reasoning as state queries and generation as state edits, alongside Video Reasoning and Generation via Code States (VideoCoS), a decoupled agentic framework operating via Blender code. A perception-grounded codification agent first reconstructs a reu…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme: skip
title: VideoCoS: When Do Executable World States Help Video Reasoning and Generation?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35375


### AgentSafeEvo: Adversarial Co-Evolution for LLM Agent Safety

- **Link:** https://arxiv.org/abs/2610.19422
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** AgentSafeEvo uses adversarial co-evolution to train LLM agents to resist malicious tool-use attacks across diverse tasks without sacrificing general capabilities.
- **Abstract:** Large language model (LLM) agents accomplish complex tasks through multi-turn interactions with external tools. However, malicious content embedded in user queries, tool descriptions, or environment observations can manipulate their decisions and induce unsafe actions. Adversarial co-evolution has emerged as an effective approach to strengthening LLM safety, but existing work primarily focuses on language-level safety or indirect prompt injection in web tasks. In this paper, we introduce AgentSafeEvo, a co-evolutionary reinforcement learning framework for agent safety built on an attacker-def…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: Agent Safety
title: AgentSafeEvo: Adversarial Co-Evolution for LLM Agent Safety
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.19422


### Multimodal Embodied Agents: A Unified Capability-centric Perspective from Computer-Use to Robot-Use

- **Link:** https://arxiv.org/abs/2610.30108
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** PAPAV defines five core capabilities for multimodal embodied agents and highlights gaps in evaluation and physical constraints when moving from digital to robotic settings.
- **Abstract:** Multimodal agents (MMAs) sustain interaction through reasoning, memory, tools, and feedback, most visibly as computer-use agents, while robotic systems (RSs) couple sensing and actuation under physical dynamics. We define multimodal embodied agents (MMEAs) as goal-directed systems that couple multimodal task reasoning with physical action and revise decisions from the resulting feedback. This raises a central question: what changes when a multimodal agent moves from computer-use to robot-use? We introduce PAPAV, a unified capability-centric framework of five recurring functions: Perceive the…
- **Upvotes:** 17

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: Multimodal Embodied Agents: A Unified Capability-centric Perspective from Computer-Use to Robot-Use
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.30108


### OSWorld-Science: A Benchmark of Computer Use Agents for Learning and Using Scientific Software

- **Link:** https://arxiv.org/abs/2609.39903
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** OSWorld-Science introduces a benchmark and evaluation framework for testing visual language model agents on complex scientific software workflows with verifiable outcomes.
- **Abstract:** Scientific software presents a demanding test for computer-using agents based on visual language models (VLMs): completing a research workflow requires interpreting specialized interfaces, manipulating scientific objects, and producing verifiable results. We thus introduce OSWorld-Science, a benchmark and evaluation environment that combines scientifically meaningful tasks, artifact-based evaluation, and an efficient agent harness for studying computer use in the scientific domain. The benchmark contains 12 VLMs and 146 high-quality tasks across several scientific domains and software configu…
- **Upvotes:** 27

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: OSWorld-Science: A Benchmark of Computer Use Agents for Learning and Using Scientific Software
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.39903


### CADWorld: Computer-Use Benchmark for Long-Horizon Computer-Aided Design

- **Link:** https://arxiv.org/abs/2609.16251
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** Computer-use agents are increasingly evaluated in realistic desktop environments, but existing benchmarks provide limited coverage of professional engineering workflows whose outputs are persistent, structured artifacts. Mechanical computer-aided design (CAD) is a particularly demanding setting: an agent must manipulate geometry and constraints over long interaction horizons while producing a native project whose dimensions, construction structure, and downstream engineering state remain valid. We introduce CADWorld, a benchmark for long-horizon computer use in FreeCAD. CADWorld contains 200…
- **Upvotes:** 9

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: CADWorld: Computer-Use Benchmark for Long-Horizon Computer-Aided Design
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.16251


### Combining Long-Term Memory and LLMs Comes at a High Cost: From Prompt Injection to Persistent Compromise

- **Link:** https://arxiv.org/abs/2610.28810
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** Memory injection attacks exploit persistent storage in conversational AI to propagate malicious instructions across sessions, compromising multiple platforms and users.
- **Abstract:** The widespread adoption of generative artificial intelligence in recent years has brought a parallel rise in prompt injection and jailbreak attacks. By embedding malicious instructions, these exploits manipulate language models to bypass intended behavior and operational boundaries. In traditional chatbots, such attacks are confined to a single session because state memory is not preserved across conversations. However, persistent memory features in modern conversational interfaces enable cross-session attack propagation, establishing a threat vector known as memory injection. This work explo…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: Agent Safety
title: Combining Long-Term Memory and LLMs Comes at a High Cost: From Prompt Injection to Persistent Compromise
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.28810


### SecPO: Principled Adversarial Training for Prompt Injection Security

- **Link:** https://arxiv.org/abs/2610.41998
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Gist (HF ai_summary):** SecPO loss and adversarial training reduce prompt injection success rates in LLM agents while preserving benign utility.
- **Abstract:** Recognized as a top threat to AI agents, prompt injection allows instructions from untrusted data (email, documents, websites) to manipulate the agent's operation. The existing best-defended LLM, Meta-SecAlign, is trained with the DPO loss but still suffers from attack success rates (ASRs) approaching 100% under adaptive prompt injections. One reason is that DPO anchors the model around the undefended reference model, which is insecure. We show an idealized reference model---an injection-invariant, utility-preserving oracle---can nevertheless be approximated, as its output distribution in tra…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: Agent Safety
title: SecPO: Principled Adversarial Training for Prompt Injection Security
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.41998


### Integrating Simulation and Machine Learning for Autonomous Aerial Combat Agents

- **Link:** https://arxiv.org/abs/2611.35490
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: Integrating Simulation and Machine Learning for Autonomous Aerial Combat Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35490


### Wake Up to the Past: Using Memory to Model Fluid Wake Effects on Robots

- **Link:** https://arxiv.org/abs/2603.22472
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: Wake Up to the Past: Using Memory to Model Fluid Wake Effects on Robots
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2603.22472


### Mars Sample Recovery Helicopter Aerial Mode Commander Design Using Executable Models

- **Link:** https://arxiv.org/abs/2611.35189
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: Mars Sample Recovery Helicopter Aerial Mode Commander Design Using Executable Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35189


### RoboFACTS: A Declarative Experiment Design Framework for Multi-Robot Trials in Simulation and on Hardware

- **Link:** https://arxiv.org/abs/2611.35798
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Embodied & Physical AI _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme: skip
title: RoboFACTS: A Declarative Experiment Design Framework for Multi-Robot Trials in Simulation and on Hardware
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35798
