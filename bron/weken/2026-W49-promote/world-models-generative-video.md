# Promote drafts — 2026-W49 — World models & generative video

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### FantasyEvo: Self-Evolving Harnesses for Physically Faithful Video Generation

- **Link:** https://arxiv.org/abs/2611.37090
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** FantasyEvo learns a model-specific prompt communication policy through iterative self-improvement to improve the physical plausibility of video diffusion model outputs without test-time feedback.
- **Abstract:** Video diffusion models (VDMs) generate visually convincing footage but routinely violate physical laws. Pairing them with reasoning agents that rewrite the prompt seems a natural fix, but existing physics-aware agents gain little: across three VDMs and two benchmarks, the best of them exceeds a hand-written rewriting template by at most 4.6 points and falls below it in three of six settings. We argue that what is missing is not more test-time reasoning but better communication with the VDM: the same agent produces markedly different videos depending on how it writes the prompt, and what works…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: FantasyEvo: Self-Evolving Harnesses for Physically Faithful Video Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37090


### ReelCodeBench: Can Frontier LLMs Edit What They Rebuild?

- **Link:** https://arxiv.org/abs/2611.36565
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** A benchmark tests whether models can recreate motion-graphics videos from pixels by writing code and then edit that code from natural-language instructions, finding motion and timing are the main bottlenecks.
- **Abstract:** Large language models increasingly create visual content by writing code, and motion-graphics videos are a natural target: many are already produced as programs in HTML, SVG, Canvas, or Three.js. Code makes a video editable, yet no benchmark tests whether a model can recreate a video from pixels alone and then edit its own program on request. We introduce ReelCodeBench, a benchmark for code-based video reconstruction and editing. Given only a reference video, a model writes a program that reproduces it, and then edits that program following a natural-language instruction. ReelCodeBench contai…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ReelCodeBench: Can Frontier LLMs Edit What They Rebuild?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36565


### A Mesh to Remember: Persistent Appearance for Interactive Video Worlds

- **Link:** https://arxiv.org/abs/2611.32445
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** Video world models synthesize photorealistic observations in response to user actions but struggle to remain consistent over long interactions. Coding agents and text-to-3D models instead generate explicit 3D worlds whose geometry and state persist by construction, but whose appearance falls far short of photorealism. Recent methods combine the strengths of both by rendering such worlds into coarse proxies that guide a video model. However, since these proxies only specify where things are, the renderer must invent what they look like as the world is explored, and anything it forgets is reinv…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Mesh to Remember: Persistent Appearance for Interactive Video Worlds
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.32445


### FiatLux: Video Relighting with Lightgrams and Reciprocal Illumination Learning

- **Link:** https://arxiv.org/abs/2611.35735
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** FiatLux is an interactive video relighting system that combines Lightgram-based conditioning with in-context video generation and reciprocal illumination learning to achieve realistic, temporally coherent relighting under limited real-world supervision.
- **Abstract:** Video relighting enables creators to reshape the mood and visual emphasis of captured footage. However, existing methods lack real-time visual feedback, limit editing flexibility, and struggle with precise spatiotemporal control, while scarce real-world pairs hinder realistic generation. To address these challenges, we present FiatLux, an interactive video relighting system built around Lightgram---a pixel-aligned video of approximate direct-lighting responses rendered with a standardized material on a screen-space proxy. By driving both real-time shader previews and generative conditioning,…
- **Upvotes:** 9

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: FiatLux: Video Relighting with Lightgrams and Reciprocal Illumination Learning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35735


### Code World Model 2.0: Towards Infinite Controllable Video Generation

- **Link:** https://arxiv.org/abs/2611.22925
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** Visual proxies decouple explicit world-state simulation from photorealistic video synthesis, offering a controllable interface for both offline clip creation and real-time interactive streaming. Yet a practical renderer must address two challenges. Upstream proxies vary from coarse layouts to fine articulated geometry depending on the interaction, and streaming inference must operate in a few causal steps without accumulating drift across self-generated history. We present Invoker-Render, pairing a bidirectional creation model with a causal four-step streaming model under a shared conditionin…
- **Upvotes:** 21

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Code World Model 2.0: Towards Infinite Controllable Video Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.22925


### MovieRoll: A Systematic Framework for Rolling Out Long-Form Videos

- **Link:** https://arxiv.org/abs/2611.21339
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** Streaming video generation must sustain quality beyond the training horizon while handling self-generated history and growing cache costs. To address these challenges, we present MovieRoll, a base-to-distilled framework that connects streaming fine-tuning, long-rollout distillation, and long-horizon inference. We first establish a robust multi-step base through Window-wise Teacher Forcing (WinTF), which jointly denoises chunks at progressive noise levels with bidirectional attention within each window and causal access to preceding history. To retain historical context efficiently, hierarchic…
- **Upvotes:** 12

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MovieRoll: A Systematic Framework for Rolling Out Long-Form Videos
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.21339


### LongWM-Bench: Benchmarking Persistent and Navigable Worlds over Long-Horizon Interaction

- **Link:** https://arxiv.org/abs/2611.36088
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** LongWM-Bench evaluates interactive world models over extended rollouts, revealing that visual consistency does not guarantee reliable control, memory retention, or coherent scene evolution.
- **Abstract:** Short-term visual quality and action following offer limited evidence of whether an interactive world model remains reliable during extended use. We introduce LongWM-Bench, a benchmark of 300 tasks with target rollout durations of 60-180 seconds. Two task suites evaluate sustained control and revisit memory through combined inputs, repeated changes in control, and six families of trajectories with delayed and repeated revisits. We combine automatic visual and motion measurements with checklists tailored to each scene to assess visual quality, temporal consistency, revisit retention, physical…
- **Upvotes:** 57

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: LongWM-Bench: Benchmarking Persistent and Navigable Worlds over Long-Horizon Interaction
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36088


### MemoRenderer: Code-Driven Generative World Rendering with Geometry-Aligned Memory

- **Link:** https://arxiv.org/abs/2611.37359
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** MemoRenderer uses geometry-aligned visual memory and code-driven retrieval to maintain consistent appearance in code-driven world models, with an instance-based memory bank and a new benchmark for evaluating visual memory.
- **Abstract:** Code-driven world models use coding agents and engines to control world evolution, while video models synthesize appearance. However, persistent world state alone does not ensure consistent appearance beyond a streaming renderer's recent context. We present MemoRenderer, a generative world renderer with geometry-aligned visual memory. Engine-provided normal and instance maps constrain scene structure, while world coordinate maps (WCMs) and instance-level canonical coordinate maps (CCMs) establish surface correspondences across viewpoints and object motion. Code-driven retrieval uses these cor…
- **Upvotes:** 16

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MemoRenderer: Code-Driven Generative World Rendering with Geometry-Aligned Memory
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37359


### MaLiang: Painting Playable Game Worlds from Numbers

- **Link:** https://arxiv.org/abs/2611.35782
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** A video diffusion transformer conditioned directly on per-pixel integer scene maps renders playable game video with precise control and real-time streaming, avoiding proxy footage.
- **Abstract:** Recent playable video generation systems use a simulator to update the game state and a video model to render it. These systems typically condition the video model on proxy footage, such as low-poly or color-coded frames, that must first be rendered in a game engine. We present MaLiang, which conditions a video diffusion transformer directly on a per-pixel integer map representing the scene, characters, body parts, and attack effects. Our Native Numerical Conditioning method encodes this map with a 9.4-million-parameter class-pooling encoder, eliminating the need to render proxy footage or en…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MaLiang: Painting Playable Game Worlds from Numbers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35782


### TACO-Zero: Zero-Shot Multi-Reference Compositional Video Editing

- **Link:** https://arxiv.org/abs/2611.35430
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** Training-free compositional video editing assigns each target region to its own instruction and reference via cross-attention, improving edit success and introducing a balanced benchmark.
- **Abstract:** Instruction-based video editing changes a clip with words, and reference images show what words cannot describe. Moreover, users often ask for several edits at once, some with references. Existing editors drop or entangle instructions and their references, and training them to compose edits means rebuilding compositional data for every new task. We instead compose edits zero-shot with a frozen single-instruction editor. Our cross-attention analysis shows: (i) each instruction alone finds its target and lands its edit, (ii) a joint prompt locates every target but entangles the instructions, an…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: TACO-Zero: Zero-Shot Multi-Reference Compositional Video Editing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35430


### VibePrevisBench: Evaluating Agentic Coding for 4D Scene Generation in Blender

- **Link:** https://arxiv.org/abs/2611.15789
- **Source:** HF q:agentic · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** Controllable real-world video generation models can condition on a rendered graybox proxy video, which fixes layout, motion and camera. Coding agents can build such videos by reconstructing a 4D scene in Blender, yet no benchmark checks both these videos and the long, multi-shot scenes behind them. We introduce VibePrevisBench, a benchmark for 4D scene reconstruction: an agent turns a brief into an executable 4D scene and renders its proxy video. Its 242 tasks span four input kinds, including scripts, photos, continuations, and reference videos. Each delivery is scored along two evaluation di…
- **Upvotes:** 90

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: VibePrevisBench: Evaluating Agentic Coding for 4D Scene Generation in Blender
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.15789


### Video-Coder: Reinforcing Agentic Coding for Video Generation

- **Link:** https://arxiv.org/abs/2611.09894
- **Source:** HF q:agentic · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** Video-Coder is a code-driven video generation agent that writes and executes code to build structured 3D draft videos, then uses supervised fine-tuning and reinforcement learning with execution and video rewards to improve controllable video generation.
- **Abstract:** Recent years have witnessed remarkable progress in video generation in terms of visual quality and temporal consistency. However, generating videos with precise spatial structure, coherent motion dynamics, and controllable scene composition remains challenging. In this paper, we introduce Video-Coder, the first attempt to train a code-driven video generation agent, which autonomously writes and executes code to construct a dynamic 3D scene (Draft Video) that provides structure and motion signals to downstream video generators. To support this paradigm, we design a dedicated data pipeline and…
- **Upvotes:** 22

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Video-Coder: Reinforcing Agentic Coding for Video Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.09894


### Computer-Use Agents Gain Little Benefit from a World Model When Conditioned on Tutorials

- **Link:** https://arxiv.org/abs/2611.04073
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** Tutorial-conditioned computer-use agents gain little from world-model rollouts, with the main bottleneck being the judge’s reasoning over future states and recognition of task completion rather than next-state prediction fidelity.
- **Abstract:** Recent work has improved computer-use agents (CUAs) by combining retrieved task-relevant tutorials and look-ahead planning using world models with MLLM judges. However, the contribution of each component -- tutorials, the judge, and the world model -- to overall improvement has not been evaluated in isolation. To fill this gap, we first construct OSWorld-Tutorial and ScienceBoard-Tutorial: two datasets for CUAs with curated multimodal tutorials, covering everyday and scientific domains. We then propose RAG-PolicyJudge (RAG-PJ), a policy-judge framework for CUAs conditioned on task-specific tu…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Computer-Use Agents Gain Little Benefit from a World Model When Conditioned on Tutorials
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.04073


### Agent World Model in the Wild: Computer-Use Agent Environment Synthesis

- **Link:** https://arxiv.org/abs/2610.26828
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** WildAWM synthesizes controllable computer-use environments and tasks to train general agents via interaction, improving out-of-distribution performance across web, CLI, and GUI benchmarks.
- **Abstract:** Agent learning is shifting from learning from human data toward learning through interaction with the world. However, scaling such learning directly in real-world computer systems is challenging and can introduce substantial security risks. We therefore propose Agent World Model in the Wild (WildAWM), a scalable pipeline for synthesizing controllable environments and tasks for training general computer-use agents (CUAs). Whereas existing approaches typically specialize in a single agent interaction interface, we construct executable environments that jointly support graphical user interfaces,…
- **Upvotes:** 72

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Agent World Model in the Wild: Computer-Use Agent Environment Synthesis
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.26828


### AdvSim2Real : Training Web Agents Against Adaptive Prompt Injection in a Web World Model

- **Link:** https://arxiv.org/abs/2610.08773
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** AdvSim2Real co-evolves tasks, adversarial injections, and a web agent within a frozen simulator to improve both capability and robustness against adaptive attacks, with gains transferring to real browsers.
- **Abstract:** Web agents complete user requests by reading and acting on pages that third parties write, so an instruction planted on a page can redirect the agent away from the user's goal. The agent cannot simply ignore the page, because the page also holds the values and controls the task requires. Current defenses fine-tune the agent on injections fixed before training, and attackers that adapt to the trained model bypass them. Adversarial training lets the attacker adapt but keeps the tasks fixed, so a task stops teaching once the agent solves it. We introduce AdvSim2Real, which co-evolves a task curr…
- **Upvotes:** 10

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AdvSim2Real : Training Web Agents Against Adaptive Prompt Injection in a Web World Model
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.08773


### ANTE: Anticipate, Then Execute -- Learning Internal World Models for Coding Agents from Verified Beliefs

- **Link:** https://arxiv.org/abs/2610.15368
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** ANTE is a reinforcement learning framework that uses pre-action predictions verified by execution to provide per-step credit and improve coding agent decisions, significantly boosting benchmark performance.
- **Abstract:** Rapid advances in large language models have made software engineering agents capable of tackling complex coding tasks. Within a containerized environment, a coding agent receives tool responses or execution results, and determines its later actions by those earlier results. However, most existing coding agents never look ahead: their policies do not anticipate the consequences of actions, and the terminal reward barely attributes a failure to certain earlier steps, so an ill-judged edit can corrupt the repository state irreversibly before any signal arrives. Recent code world models aim to a…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ANTE: Anticipate, Then Execute -- Learning Internal World Models for Coding Agents from Verified Beliefs
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.15368


### WeVisCut: The Whole Editing Room in One Agent From Narration to Long-Form Video

- **Link:** https://arxiv.org/abs/2610.38352
- **Source:** HF q:toolout · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Gist (HF ai_summary):** WeVisCut is a script-to-video system that trains a compact policy to coordinate video editing tools, recover from failures, and reduce token usage while maintaining quality.
- **Abstract:** Producing long-form videos from narration requires interdependent decisions that remain coherent across shots. Existing agentic editors often use multi-stage workflows driven by general models, leaving the quality-cost trade-off of compact, task-adapted policies unclear. We address this gap with WeVisCut, a long-form script-to-video system that connects tool execution with policy learning. Its agent harness maintains shared production state so that tool feedback informs subsequent decisions and repairs. Because finished videos do not expose these decisions, our four-stage data pipeline combin…
- **Upvotes:** 25

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: WeVisCut: The Whole Editing Room in One Agent From Narration to Long-Form Video
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.38352


### The Content-Geometry Tradeoff in World Models: When JEPA Learns Latent Maps

- **Link:** https://arxiv.org/abs/2611.35007
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: The Content-Geometry Tradeoff in World Models: When JEPA Learns Latent Maps
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35007


### Toward Social World Models: Emergent Stories and Playable Cinematic Worlds

- **Link:** https://arxiv.org/abs/2611.35062
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** World models & generative video _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Toward Social World Models: Emergent Stories and Playable Cinematic Worlds
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35062

