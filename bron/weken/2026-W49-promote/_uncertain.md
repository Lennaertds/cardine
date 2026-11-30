# Promote drafts — 2026-W49 — _uncertain

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Role:** no confident theme — set `theme:` to an exact H1 of `bronnen.md`, or `skip`.
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Native Position Reindexing for Sparse Attention

- **Link:** https://arxiv.org/abs/2611.37952v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Sparse attention typically inherits positional encodings designed for dense attention, despite changing each query's context. Although sparse attention bounds the number of attended keys, these encodings retain large original-sequence distances poorly covered or unseen during training. We argue that positional distances should instead be co-designed with sparse attention, letting long-range interactions share positional representations with short-range ones. To realize this co-design, we make position reindexing native to sparse-attention training: each query's selected tokens receive consecu…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Native Position Reindexing for Sparse Attention
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37952v1


### PocketRL: Training a 7B Language Model with Reinforcement Learning on One RTX 5090

- **Link:** https://arxiv.org/abs/2611.37942v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** PocketRL reduces the memory and cost of reinforcement learning with verifiable rewards for large language models by projecting gradients and optimizer states onto activation-fitted bases and using 16-bit weights with an extra rounding-error byte.
- **Abstract:** It is now common to post-train large language models with reinforcement learning with verifiable rewards (RLVR), but its heavy memory use, and hence high cost, is an important bottleneck for RLVR research and a major expense in training frontier models. We introduce PocketRL, a low-cost, memory-efficient RLVR code base that trains a 7B model on a single RTX 5090 and a 27B model on only four, without CPU offloading. PocketRL combines two ideas. First, we project each layer's gradient and optimizer state onto a small basis fitted to the layer's input activations by a QR factorisation, which we…
- **Upvotes:** 3

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: PocketRL: Training a 7B Language Model with Reinforcement Learning on One RTX 5090
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37942v1


### A Quantum Duality for Grokking Transformers

- **Link:** https://arxiv.org/abs/2611.37934v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** We present a quantum duality for Transformers, and use it to study Grokking. This duality originates from the exact correspondence between the kernel formulation of Transformers and coherent-state representation of bosonic quantum dynamical systems. We highlight its usefulness through a quantum-chaos-style analysis of Grokking in Transformer training dynamics. In particular, we introduce $\underline{E}$qual-$\underline{T}$ime-$\underline{O}$rdered $\underline{C}$orrelator (ETOC) to characterize the memorization-generalization transitions in Grokking. Our key insight is - ETOC predicts and loc…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Quantum Duality for Grokking Transformers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37934v1


### Generative Ising Models on a Quantum Annealer

- **Link:** https://arxiv.org/abs/2611.37899v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** We distill a configuration-dependent generative energy into an Ising model with fixed pairwise couplings for a quantum annealer. The student contains auxiliary spins whose Boltzmann weights can be summed exactly to obtain a visible free energy. We fit this score to the frozen HyperIsing teacher's energy differences within each class, centered energies, and class probabilities. The visible score supports classification and restoration of MNIST images, and samples from the joint Ising Hamiltonian decode to images conditioned on a requested digit. Across three distilled students, 100 updates usi…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Generative Ising Models on a Quantum Annealer
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37899v1


### Puns Lost in Translation: A Location-Based Measure and Benchmark for English-French Pun Translation

- **Link:** https://arxiv.org/abs/2611.37881v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Existing machine translation measures and LLM-as-a-judge setups focus on global fluency and adequacy, so they fail to assess whether English-French translations preserve a pun or wordplay. Pun translation is a hard testbed for creative generation, requiring reconstruction of ambiguity and wordplay, where literal but unfunny outputs can still score highly under current evaluation paradigms. We introduce an annotated English-French pun test collection and a location-based measure to evaluate the preservation of the pun-bearing span, showing that it closely tracks human judgments and cleanly sep…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Puns Lost in Translation: A Location-Based Measure and Benchmark for English-French Pun Translation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37881v1


### Monitoring Activations for Real-Time Detection of Cyber Misuse

- **Link:** https://arxiv.org/abs/2611.37857v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** A large language model (LLM) that helps a defender secure a system can also assist a user attempting to compromise it. To prevent harmful misuse of LLMs, monitors can be used to recognize when a user starts misusing it and when the LLM starts to provide harmful assistance. However, using a second LLM to check each step of an agentic interaction adds significant inference cost and latency often making this impractical. We introduce Iris Cyber Probe (ICP), a small recurrent classifier that reads the deployed model's activations at every token. We train ICP on top of Beam-501B-A23B using over a…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Monitoring Activations for Real-Time Detection of Cyber Misuse
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37857v1


### Privacy Amplification by Shuffling via Random Allocation among Clones

- **Link:** https://arxiv.org/abs/2611.37850v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Shuffling is the batch sampling scheme used in most practical implementations of differentially private stochastic gradient descent (DP-SGD). Privacy amplification by shuffling is also the basis of the shuffle model of differential privacy, which is deployed in industry. Yet the privacy analysis of shuffling lags behind that of Poisson subsampling, the scheme assumed in the standard analysis of DP-SGD. For Gaussian noise addition, the known bounds for shuffling lose a factor of $\sqrt{\ln(n/δ)}$ in $\varepsilon$ relative to Poisson subsampling, and no numerically accurate accountant is availa…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Privacy Amplification by Shuffling via Random Allocation among Clones
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37850v1


### AMBI: Anytime Model-Based $π$-Improvement

- **Link:** https://arxiv.org/abs/2611.37844v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Model-based reinforcement learning (RL) enables additional computation at decision time to improve policies before executing them. Traditionally, this policy improvement is facilitated by an online planning algorithm that interacts with the model. Using the learned policy as a prior, the planning algorithm specializes it to the decision at the current state. In continuous control, this pattern has demonstrated the potential for improved sample efficiency and better performance that scales with compute. At the same time, this model that enables online planning can also generate simulated exper…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AMBI: Anytime Model-Based $π$-Improvement
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37844v1


### Learning Privately from Graphs: Privacy Amplification via Structured Subsampling

- **Link:** https://arxiv.org/abs/2611.37840v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Privacy-preserving machine learning on graphs is characterized by a unique privacy-utility trade-off: to make accurate predictions, models must aggregate information across neighborhoods of multiple nodes, but this aggregation allows private features and relations to propagate throughout the graph. This trade-off has precluded the effective use of differentially private stochastic gradient descent (DP-SGD), since a single node is likely to influence many gradients in a batch. We address this gap by studying privacy amplification under structured subsampling schemes, which combine neighborhood…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Learning Privately from Graphs: Privacy Amplification via Structured Subsampling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37840v1


### GeoGroup: Scalable Geometry-Preserving Dictionary Sharing for LLM Compression

- **Link:** https://arxiv.org/abs/2611.37838v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Cross-layer redundancy offers a powerful opportunity to compress large language models, but sharing a representation across projections must account for the different inputs they receive. Existing approaches either fit all members using pooled input statistics, obscuring these differences, or retain projection-specific statistics while restricting sharing to pairs. We introduce GeoGroup, a training-free framework that shares sparse dictionaries across groups of arbitrary size and preserves each projection's activation geometry through a matrix-free preconditioned conjugate-gradient solver. Br…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: GeoGroup: Scalable Geometry-Preserving Dictionary Sharing for LLM Compression
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37838v1


### Explanation-Guided Distillation for Human-Aligned LLM-Judges

- **Link:** https://arxiv.org/abs/2611.37828v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Large language models (LLMs) are increasingly used as automated evaluators designed to emulate human judgment, yet reliably matching human ratings remains a challenge. Prompted LLM judges often lack task-specific supervision, while specialized reward models are prone to overfitting. We propose Exp-Eval, a framework that combines the strengths of both approaches by distilling structured, criterion-level explanations from a strong LLM judge into lightweight models trained on task-specific supervised data. The system decomposes evaluation into two components: a rating module that predicts human…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Explanation-Guided Distillation for Human-Aligned LLM-Judges
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37828v1


### Generating Graphs for a Reason: Explanation-Conditioned Adapters for Discrete Flow Matching

- **Link:** https://arxiv.org/abs/2611.37801v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Generative models based on discrete flow matching can now efficiently produce molecular graphs for a specified target property. The properties of a graph often result from particular structural motifs within it. However, since different motifs can lead to the same property value, conditioning on the value alone offers no control over which of them a generated graph contains. For predictive models, such motifs can be identified using methods from explainable artificial intelligence (XAI), a field that aims to explain why a model makes a given prediction. In this work, we use the explanations o…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Generating Graphs for a Reason: Explanation-Conditioned Adapters for Discrete Flow Matching
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37801v1


### Labels, Sources and Routes: Presentation Sensitivity and Advice Following in Language Models

- **Link:** https://arxiv.org/abs/2611.37772v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** A hallmark of intelligence is the ability to make reliable decisions even when the same evidence takes a different form. Can language-model agents do this consistently? Across 59 model versions, we collected 381,258 responses and navigation episodes to study ten operational biases, namely structural, positional, numerical, ordinal, statistical, informational, logical, semantic, cognitive, and self-referential. We began with choices and rankings for which any option was acceptable. How often did the label still matter? Choices were uneven in 743 of 1,053 eligible tests, including 199/363 with…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Labels, Sources and Routes: Presentation Sensitivity and Advice Following in Language Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37772v1


### FlowSurf4D: Dynamic Surface Reconstruction with Dense Correspondences from Multi-View Video

- **Link:** https://arxiv.org/abs/2611.37461
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** FlowSurf4D reconstructs deforming surfaces from multi-view video by jointly optimizing a canonical signed distance field, deformation fields, and bidirectional 3D flow fields in a sliding window, yielding accurate per-frame geometry and dense temporal correspondences.
- **Abstract:** Reconstructing a deforming surface from multi-view video that is both accurate in every frame and in dense correspondence over time remains an open problem. Existing methods trade one for the other: reconstructing every frame independently gives the most accurate surfaces but no correspondences, template-based methods come with correspondences by design but miss fine details and motions that the template does not capture, dynamic Gaussian methods track primitives that do not lie on a surface, and canonical-deformation methods relate the frames only through deformations into a canonical space…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: FlowSurf4D: Dynamic Surface Reconstruction with Dense Correspondences from Multi-View Video
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37461


### Streaming Tax: Can Streaming VLMs Replace Their Offline Parents?

- **Link:** https://arxiv.org/abs/2611.33474
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Streaming vision-language models are systematically evaluated on offline tasks, revealing gaps in trustworthiness and generalization that motivate a training-free plugin, Stream++, to improve their offline performance.
- **Abstract:** Most vision-language models (VLMs) specialize in offline video understanding; in contrast, their post-trained versions, streaming VLMs, can perform live interactions. We investigate whether streaming VLMs can replace their offline parent models on offline tasks. Such replacement could reduce deployment costs and improve efficiency. We propose Streaming Tax to systematically evaluate streaming VLMs on offline tasks. Our exploration spans three core dimensions: understanding, trustworthiness, and generalization across 15 benchmarks. Our findings reveal a critical gap between offline capability…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Streaming Tax: Can Streaming VLMs Replace Their Offline Parents?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.33474


### TOUMAII: A 4.5M-Pair Tool-Calling Preference Dataset and Its Source-Agnostic Generator

- **Link:** https://arxiv.org/abs/2611.26722
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** To autonomously execute multi-step tasks, enterprise agents must reliably interact with tools, call APIs, or query databases, making tool-calling a fundamental capability of AI models. Supervised fine-tuning (SFT) optimises for producing the correct call, but never contrasts it with a plausible incorrect one. In an environment where even a minor formatting error can invalidate a call and an incorrect decision can derail the interaction, direct preference optimisation (DPO) targets exactly this contrast. DPO, therefore, requires preference pairs rather than plain demonstrations. For tool-calli…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: TOUMAII: A 4.5M-Pair Tool-Calling Preference Dataset and Its Source-Agnostic Generator
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.26722


### Platonic Representations under Lossy Observations: Reliability-Corrected Estimation of Cross-Modal Alignment

- **Link:** https://arxiv.org/abs/2611.37526
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Measuring cross-modal representational alignment from a single caption underestimates true alignment because observation noise varies across models, and a reliability-corrected repeated-observation model using scene-conditional CKA* and modality reliability factors yields more accurate comparisons that can alter model rankings.
- **Abstract:** Claims that models trained on different modalities converge to similar representations are usually tested by measuring the alignment between an image and a single caption of it. A single caption, however, conveys only part of a scene, and different captions of the same scene emphasize different details. This observation noise lowers measured alignment, and differences in how sensitive models are to it masquerade as representational differences. We propose a measurement model based on repeated observations of the same scene. It factorizes observed linear CKA into the alignment between scene-co…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Platonic Representations under Lossy Observations: Reliability-Corrected Estimation of Cross-Modal Alignment
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37526


### Learning to Persist in Visual Search

- **Link:** https://arxiv.org/abs/2611.36436
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** A reinforcement learning method that encourages vision-language models to continue exploring after failed attempts improves accuracy on challenging visual search tasks by learning from failed and recovered attempts and using prior context.
- **Abstract:** When learning to search for target objects in cluttered environments, vision-language models trained with standard reinforcement learning often make progress on easy problems but plateau on harder ones. We find that this plateau is due to models giving up or stopping prematurely after failed exploration, resulting in rollouts with no learning signal. We propose Persistent Exploration, a reinforcement learning method which guides models to continue exploring after unsuccessful attempts, using prior context to inform subsequent exploration. We update the policy to learn from the failed and reco…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Learning to Persist in Visual Search
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36436


### Effects of Structural Reward Shaping on Biophysical Properties in RL-Trained Plasmid Generators

- **Link:** https://arxiv.org/abs/2611.36185
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Reinforcement learning post-training with GRPO and a biologically motivated reward yields much higher quality-control pass rates and closer distributional realism for PlasmidGPT-generated plasmids than supervised fine-tuning or rejection sampling, although SFT achieves better predictive log-likelihood.
- **Abstract:** We compare the efficacy and distributional effects of supervised fine-tuning (SFT) and reinforcement learning (RL) post-training for PlasmidGPT, a foundation model for whole-plasmid generation, using Group Relative Policy Optimization (GRPO) for the RL model. Using a biologically motivated reward function encoding functional annotations, length constraints, and repeat penalties, the RL model achieves a 71.6% quality-control pass rate across 8 prompts on 4,000 sequences, compared to 4.3% for the pretrained baseline and 11.0% for SFT. A five-model reward ablation identifies the cassette arrange…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Effects of Structural Reward Shaping on Biophysical Properties in RL-Trained Plasmid Generators
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36185


### HABI-12K: A Synthetic Indoor World Dataset

- **Link:** https://arxiv.org/abs/2611.37118
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** A large-scale synthetic dataset of 12,081 indoor scenes and 2.16 million path-traced panoramas supports scene-level 3D learning and benchmarking of geometry, camera estimation, depth prediction, and novel view synthesis.
- **Abstract:** We introduce HABI-12K, a large-scale synthetic dataset for scene-level 3D learning, comprising 12,081 indoor scenes across 15 major categories and 75 minor categories. The collection covers residential, commercial, and public spaces drawn from professionally authored interiors. To consolidate these environments, we convert scenes from heterogeneous sources, including 3ds Max and Unity, into a common Blender format, enabling consistent scene processing, rendering, and geometric annotation. An agent-in-the-loop pipeline supports scene-specific repairs, camera trajectory planning, and determinis…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: HABI-12K: A Synthetic Indoor World Dataset
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37118


### REE: A Scientific Research Entrance Exam for AI Agents

- **Link:** https://arxiv.org/abs/2611.34646
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Autonomous research agents are emerging as a promising approach to scientific problem-solving across disciplines, owing to their growing ability to improve a solution through repeated experiments. Evaluating this ability requires benchmarks that pose open-ended research problems and measure improvements over established scientific methods. We introduce REE (Research Entrance Exam), a benchmark that tests AI agents on scientific research. It consists of 100 open-ended research problems spanning five broad scientific areas and 23 domains. To ensure high quality, every problem is drawn from acti…
- **Upvotes:** 24

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: REE: A Scientific Research Entrance Exam for AI Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34646


### Ternix: Learning and Deploying Ternary Language Models with Shared Scaling

- **Link:** https://arxiv.org/abs/2611.36480
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Demand for running large language models (LLMs) on edge devices has continued to grow recently. CPU-centric deployment extends on-device intelligence to hardware without dedicated GPUs, as CPUs are the most ubiquitous processors across these systems. We present Ternix-9B, which jointly learns ternary connections and shared group and source scales across all text parameters through online distillation from Qwen3.5-9B. To improve CPU inference efficiency, we combine compact weight encoding, table-lookup computation, and parallel scheduling. Evaluations across seven full benchmarks and nine x86…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Ternix: Learning and Deploying Ternary Language Models with Shared Scaling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36480


### KVAE-3.0: Extending Tokenizers Capabilities with Latent Alignment

- **Link:** https://arxiv.org/abs/2611.36545
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** State-of-the-art results in multimodal generation are achieved by Latent Diffusion Models (LDM), which rely on continuous representations of source media. Such representations should carry features of original data distribution, be compact enough for later computations and overall denoising predisposition (e.g. in flow matching approach). This report presents KVAE-3.0, set of tokenizers for audio/image/video domains with latent spaces possessing such properties, what is shown in series of experiments. Specifically, KVAE-Audio-Stereo is a 48 kHz VAE for general stereo audio at a 50 Hz latent r…
- **Upvotes:** 13

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: KVAE-3.0: Extending Tokenizers Capabilities with Latent Alignment
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36545


### Revisiting RadioGalaxyNET: modern detectors for radio galaxy detection and host identification

- **Link:** https://arxiv.org/abs/2611.29798
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** RadioGalaxyNET is the public benchmark for finding extended radio galaxies in EMU pilot-survey images, classifying them and locating their infrared hosts. Its best published results date from 2023: 54.5 box AP (Gal-YOLOv8) and 48.1 host keypoint AP (Gal-DINO). We train three current detectors, D-FINE-seg, YOLO26-pose and RF-DETR, on the same data and score them with the benchmark's own evaluation code, which reproduces the published Gal-DINO numbers exactly. All exceed the published results. D-FINE-seg M reaches 67.1 box AP and 72.4 host AP, 12.6 and 24.3 points above the best published resul…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Revisiting RadioGalaxyNET: modern detectors for radio galaxy detection and host identification
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.29798


### Intrinsic Layers: Unifying Amodal Layering and Intrinsic Decomposition for Object Editing and Cross-Scene Reinsertion

- **Link:** https://arxiv.org/abs/2611.37846
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Extracting editable object assets from a single image requires completing occluded regions, disentangling intrinsic properties, and removing object-induced background effects. Existing layering methods retain environment-dependent appearance, while inverse rendering typically estimates visible-surface attributes without completing occluded object regions. To address these limitations, we introduce IntrinsicPairs, a Blender-rendered dataset pairing object-present and object-absent scenes with amodal intrinsic annotations. We propose IntrinsicLayers, a shared diffusion Transformer with material…
- **Upvotes:** 12

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Intrinsic Layers: Unifying Amodal Layering and Intrinsic Decomposition for Object Editing and Cross-Scene Reinsertion
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37846


### Data Center Constructions in the United States: When and How does Local Resistance Succeed?

- **Link:** https://arxiv.org/abs/2611.35260
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Residents across the United States are organizing against data centers proposed by the world's largest companies. Local governments have adopted 603 moratoria and other restrictions in 445 different counties through October 2026, most this year. Firms pitch the projects by offering jobs and tax revenue, while residents bear the brunt of the facilities' power demand, water use, noise, and societal consequences, reflected in the fact that all 42 data center proposals on ballots across the US in November 2026 were rejected. When are local communities able to restrict data centers, what are the m…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Data Center Constructions in the United States: When and How does Local Resistance Succeed?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35260


### VoxMel TTS Technical Report

- **Link:** https://arxiv.org/abs/2611.20254
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** VoxMel is a tokenizer-free autoregressive TTS framework that uses an invertible two-axis Haar transform to decompose mel spectrograms into Coarse-Mel and residual tiers, enabling stable high-fidelity generation with strong recognition and speaker-similarity results.
- **Abstract:** Continuous autoregressive TTS relies on an acoustic target that enables stable next-latent modeling while preserving fine-grained acoustic details. While existing approaches employ learned compressed representations (e.g., continuous VAE latents) to render prediction tractable, they rely on complex neural encoders that often cap generation fidelity. Conversely, training-free targets like mel-spectrograms eliminate encoder overhead, yet their potential for autoregressive generation remains largely underexplored. In this work, we propose VoxMel, a tokenizer-free framework for autoregressive TTS…
- **Upvotes:** 15

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: VoxMel TTS Technical Report
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.20254


### Maco-RL: Scaling Agent Capabilities with Mixed-Task Reinforcement Learning

- **Link:** https://arxiv.org/abs/2611.34703
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Maco-RL scales mixed-task reinforcement learning through quota-based asynchronous rollout scheduling and Tri-Buffer Sampling, stabilizing training, allocating compute, and enabling continual domain expansion for stronger general agent capabilities.
- **Abstract:** Mixed-task reinforcement learning (MixRL) directly trains a unified policy across domains to continually expand agent capabilities without training separate specialists or requiring an extra distillation stage. Despite its appeal, scaling MixRL poses significant challenges in achieving stable and efficient mixed-task learning, effectively allocating rollout compute, and supporting continual domain expansion. To address these challenges, we propose Maco-RL, an approach that effectively scales MixRL. Specifically, Maco-RL employs a quota-based scheduler for asynchronous rollouts across multiple…
- **Upvotes:** 38

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Maco-RL: Scaling Agent Capabilities with Mixed-Task Reinforcement Learning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34703


### agent-risk: Risk Assessment for Changes to AI Agents

- **Link:** https://arxiv.org/abs/2610.16280
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Agent-risk replay evaluates proposed AI agent changes against partial logs and saved states to approve stricter gates without full live testing, requiring pre-designed evidence like targeted reruns and saved-state reruns.
- **Abstract:** Before changing a deployed AI agent (a stricter safety gate, a new model), organizations must approve the change, starting from existing logs. Extending classical risk analysis to partial records and partial changes to running systems, agent-risk replays logged episodes, assuming nothing else changes and the agent does not anticipate the change. The log settles episodes acting as before, a declared stop value settles stopped ones, and the rest need logged support, a saved-state rerun, or a bound. We prove what logs must record for exact replay and which saved states serve a gate family. For i…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: agent-risk: Risk Assessment for Changes to AI Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.16280


### On the Generalization Limitation of On-Policy Distillation for Post-RL Consolidation

- **Link:** https://arxiv.org/abs/2611.05609
- **Source:** HF q:agentctx · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Multi-teacher on-policy distillation can match in-distribution teacher performance while degrading out-of-distribution generalization, and geometry-based patching plus base-preserving replay can improve retention with limited in-distribution loss.
- **Abstract:** Multi-teacher on-policy distillation (MOPD) extends on-policy distillation (OPD) to consolidate capabilities from multiple teachers. Although prior work reports near-perfect in-distribution (IND) distillation performance, we find that this can mask incomplete capability consolidation beyond the supervised distribution. A preliminary study on synthetic reasoning shows that OPD does not fully transfer teachers' generalization capabilities. We then extend this investigation to real-world tasks, evaluating extrapolative and compositional generalization across mathematical reasoning, coding, agent…
- **Upvotes:** 23

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: On the Generalization Limitation of On-Policy Distillation for Post-RL Consolidation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.05609


### CUADebug: Diagnosing and Repairing Computer-Use Agent Failures

- **Link:** https://arxiv.org/abs/2608.02643
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** CUADebug localizes root causes of computer-use agent failures via a taxonomy, benchmark, and ReAct-style debugger to improve recovery through targeted re-execution.
- **Abstract:** Computer-use agents (CUAs) interact with graphical interfaces through screenshots and low-level mouse and keyboard actions, yet the causal error may precede the terminal failure. We present CUADebug, a framework for localizing root causes in CUA trajectories and guiding re-execution. CUADebug includes a five-category, 30-subtype taxonomy; CUAErrorBench, a benchmark of 204 failed OSWorld trajectories with human root-cause annotations; and CUADebugger, a ReAct-style agent for root-cause analysis (RCA). CUADebugger iteratively selects trajectory steps, inspects paired before/after screenshots an…
- **Upvotes:** 6

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CUADebug: Diagnosing and Repairing Computer-Use Agent Failures
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2608.02643


### What Does "Now" Mean to Your Computer-Use Agent? Stale Screenshots, Page Loads, and Which Check to Run Before a Click

- **Link:** https://arxiv.org/abs/2610.39282
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Agent click staleness stems mainly from page loading rather than planning delays, and simple network-idle waits plus pixel checks can mitigate it efficiently.
- **Abstract:** Computer-use agents plan on a screenshot for several seconds and then click at a position on the screen; if the page has changed in the meantime, the click lands on an unintended element. Prior work treats the planning interval as the source of this risk. Measuring planned clicks on 31 public web pages, we find that the risk lies in page loading: 0.4% of clicks planned on fully loaded pages became stale within 30 seconds, against 17% of clicks planned in the first second after a page opened. On these pages, waiting about one second for network activity to stop removes most of this risk, yet t…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: What Does "Now" Mean to Your Computer-Use Agent? Stale Screenshots, Page Loads, and Which Check to Run Before a Click
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.39282


### EvoCUA-1.5: Online Reinforcement Learning for Multi-turn Computer-Use Agents

- **Link:** https://arxiv.org/abs/2607.09773
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** EvoCUA-1.5 enables online reinforcement learning for multi-turn computer-use agents through step-level optimization, adaptive curricula, and asynchronous training, achieving strong results on verified desktop tasks.
- **Abstract:** Computer-use agents must solve long-horizon tasks through repeated interaction with partially observable, multimodal desktop environments. Although imitation learning and offline trajectory refinement provide strong priors, static traces cannot cover the causal feedback loop of real computer use: each action changes the screen state, future action space, and recovery options. EvoCUA-1.5 extends self-evolving computer-use agents from offline experience learning to online reinforcement learning, where policies interact with executable sandbox environments and improve from verifiable task outcom…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: EvoCUA-1.5: Online Reinforcement Learning for Multi-turn Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2607.09773


### DeskForge: Dense Supervision from Desktop Environments for Computer-Use Agents

- **Link:** https://arxiv.org/abs/2610.02320
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** DeskForge generates large-scale annotated desktop data via controllable real-application environments, improving vision-language model grounding and long-horizon computer-use performance.
- **Abstract:** Computer-use agents need to reliably ground action targets in complex desktop scenes, where multiple applications, overlapping windows, and visually similar controls compete for attention. Existing training data rarely pair such scenes with dense annotations or vary them in a controlled way. We introduce DeskForge, a controllable desktop environment that composes and explores real applications to generate large-scale supervision for computer-use agents. It varies application states, content, window layout, appearance, and resolution, and fuses screenshots, accessibility trees, and window geom…
- **Upvotes:** 15

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: DeskForge: Dense Supervision from Desktop Environments for Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.02320


### LEASH: Uncertainty-Aware Weak-to-Strong Escalation and Oversight for Computer-Use Agents

- **Link:** https://arxiv.org/abs/2610.22280
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** LEASH is a training-free framework that uses latent uncertainty to escalate from a weak to a strong computer-use agent only when needed and monitors the strong agent afterward, reducing cost while maintaining high success.
- **Abstract:** Computer-use agents increasingly tackle long-horizon tasks, where running a frontier model at every step is expensive and a small open-weight model alone often fails. Weak-to-strong escalation offers a middle ground where a weak agent acts by default and hands control to a strong one only when needed. The core challenge is deciding when to escalate, which requires an uncertainty signal cheap enough to check at every step. However, even after handoff, the strong agent can still get lost, but a black-box API that the strong agent is usually served exposes no internals to monitor. To this end, w…
- **Upvotes:** 10

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: LEASH: Uncertainty-Aware Weak-to-Strong Escalation and Oversight for Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.22280


### SEAM: Computer-Use Agents Know the Harm Between Screens, and Commit It Anyway

- **Link:** https://arxiv.org/abs/2611.22971
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** Safety benchmarks for computer-use agents (CUAs) place the harm either in the intent of the task or on a single screen: a malicious instruction, an injected command, a phishing page. An agent that checks the task and each screen in isolation can pass them, so they do not test whether it combines facts seen on different screens. Yet in delegated work, harm often arises exactly this way: a fact about a person on one screen, a fact about an item on another, and a legitimate task that binds them. We introduce SEAM (Safety Execution Across Multiple screens), a benchmark of such cross-screen compos…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SEAM: Computer-Use Agents Know the Harm Between Screens, and Commit It Anyway
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.22971


### ComputerSD: Online Self-Distillation from Real-Time Feedback for Computer-Use Agents

- **Link:** https://arxiv.org/abs/2609.40253
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** ComputerSD improves computer-use agents by converting real-time GUI feedback into guided policy updates via online self-distillation, combining token-level and trajectory-level optimization.
- **Abstract:** Online training enables computer-use agents (CUAs) to improve through interaction with executable environments. However, existing methods primarily rely on sparse outcome rewards, which provide no supervision for intermediate actions. On-policy self-distillation (OPSD) offers token-level learning signals through privileged rescoring, but directly applying it to CUA online training presents two challenges: fixed guidance may become misaligned with the student's current state, and guidance-induced probability shifts may conflict with step-level correctness. We introduce ComputerSD, an online se…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ComputerSD: Online Self-Distillation from Real-Time Feedback for Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.40253


### OSWorld-Pro: Process-based Evaluation for Computer Use Agents

- **Link:** https://arxiv.org/abs/2609.24890
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** OSWorld-Pro introduces procedural subgoal evaluation for computer-use agents using human-aligned LLM-Judges to expose process-level failure modes and reveal performance gaps versus end-state metrics.
- **Abstract:** Evaluation of Computer-Use Agents (CUAs) is often limited to the final deliverables they create (at the end of hundreds of steps) and assessed with functional verifiers, as seen in OSWorld. However, such evaluation of end-state performance lacks transparency into how and why agents fail in various tasks, obfuscating critical insight for subsequent improvement. For instance, agents that err during keyboard inputs would require a different mitigation strategy from those that fail to precisely provide click-based inputs on the graphical UI. We introduce OSWorld-Pro: a set of over 300 tasks conta…
- **Upvotes:** 21

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: OSWorld-Pro: Process-based Evaluation for Computer Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.24890


### CaptchaArena: A Large-Scale, Fine-Grained Dataset for Training Computer-Use Agents on Interactive CAPTCHAs

- **Link:** https://arxiv.org/abs/2609.31957
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** CaptchaArena is a large-scale dataset with verified trajectories and reasoning annotations for training interactive CAPTCHA-solving agents, yielding improved performance via supervised fine-tuning and reinforcement learning.
- **Abstract:** Interactive CAPTCHAs remain challenging for computer-use agents, while existing datasets face trade-offs among type coverage, interaction fidelity, and trajectory supervision. To address these gaps, we present CaptchaArena, the first large-scale, fine-grained training dataset for interactive CAPTCHA solving. It contains 50K puzzles across 20 CAPTCHA types and 5 interaction modes, with every solution verified through execution. CaptchaArena provides 50K screenshot-action trajectories, including 46K with step-by-step reasoning annotations. It also includes fine-grained pixel-mask annotations fo…
- **Upvotes:** 4

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CaptchaArena: A Large-Scale, Fine-Grained Dataset for Training Computer-Use Agents on Interactive CAPTCHAs
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.31957


### iPrefBench: A User-Centric Benchmark for Personalized Mobile Use Agents

- **Link:** https://arxiv.org/abs/2610.34735
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** The study introduces iPrefBench, a benchmark for assessing whether mobile agents can infer missing user preferences from activity history or ask for necessary clarification, revealing that current agents execute actions well but fail at personalization.
- **Abstract:** An agent that truly knows and acts on behalf of its user has been a long-standing promise of AI assistants. Computer-use agents bring this promise within reach by capably executing fully specified tasks across apps. However, real-world user requests are often underspecified. To act correctly for the particular user, an agent must infer some missing information from the user's activity history and ask for other information that only the user can provide, without making unsupported assumptions or burdening the user with unnecessary questions. We present iPrefBench, a benchmark for evaluating th…
- **Upvotes:** 12

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: iPrefBench: A User-Centric Benchmark for Personalized Mobile Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.34735


### "Shall We Approve?" Consequence-Aware Approval for Autonomous Coding Agents

- **Link:** https://arxiv.org/abs/2610.40753
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** Caper pre-executes shell commands in isolated sandboxes to evaluate real-world effects before approval, reducing harmful outcomes compared to text-based approvers.
- **Abstract:** Coding agents increasingly rely on automated approvers to decide whether a proposed shell command may run. Existing approvers, from rule-based checkers to guardrail models and deployed permission classifiers, base their decisions on the text of the request and command. Yet a command's behavior depends on the code it invokes and the state of the workspace, and systems that observe file changes leave the assessment to the agent or a human after execution. We present Caper, a consequence-aware approval mechanism that pre-executes each command in a snapshotted sandbox, provides an independent app…
- **Upvotes:** 15

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: "Shall We Approve?" Consequence-Aware Approval for Autonomous Coding Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.40753


### FrogNano: Training a 4B Coding Agent via Online Task Synthesis

- **Link:** https://arxiv.org/abs/2609.07925
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** FrogNano is a 4B parameter coding agent trained via reinforcement learning on synthetic software engineering tasks, demonstrating that small agents can achieve competitive performance without distillation by generating tasks at the current model's learnability frontier.
- **Abstract:** We present FrogNano, a 4B coding agent designed to tackle software engineering (SWE) tasks efficiently and effectively, even under resource-constrained environments. It is post-trained exclusively via RL on around 1,500 SWE environments with synthetic tasks. A key ingredient for improving performance is an online task synthesis pipeline that creates tasks calibrated to the frontier of learnability for the current checkpoint. This report provides evidence that competitive small coding agents can be trained with synthetic tasks alone, without traditional distillation from larger models, and tha…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: FrogNano: Training a 4B Coding Agent via Online Task Synthesis
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.07925


### KuaiSearch: An E-Commerce Search Dataset with Authentic Queries and Product Texts for Recall, Ranking, and Relevance

- **Link:** https://arxiv.org/abs/2602.11518
- **Source:** HF q:semantic · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Gist (HF ai_summary):** KuaiSearch is a realistic large-scale e-commerce search dataset derived from real user interactions that supports evaluation across recall, ranking, and relevance stages.
- **Abstract:** E-commerce search connects user needs with massive product inventories, yet real-world systems face challenges from ambiguous queries, noisy product texts, and diverse user preferences. Recent advances in large language models (LLMs) offer new opportunities for semantic understanding and intent modeling, but existing e-commerce search datasets remain limited by heuristically constructed queries, popularity-based filtering, anonymized texts, and incomplete coverage of the search pipeline. These limitations hinder realistic evaluation of LLM-based e-commerce search. To address this gap, we intr…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: KuaiSearch: An E-Commerce Search Dataset with Authentic Queries and Product Texts for Recall, Ranking, and Relevance
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2602.11518


### Introducing Olmicro: Small, efficient hybrid models built in the open

- **Link:** https://huggingface.co/blog/allenai/olmicro
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Introducing Olmicro: Small, efficient hybrid models built in the open
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/allenai/olmicro


### Granite Docling V2: Compact Vision-Language Models for End-to-End Document Conversion

- **Link:** https://huggingface.co/blog/ibm-granite/granite-docling-v2-compact-vision-language-models
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Granite Docling V2: Compact Vision-Language Models for End-to-End Document Conversion
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ibm-granite/granite-docling-v2-compact-vision-language-models


### Taking Trainium3 to the Track: Generating Videos with LTX-2.5

- **Link:** https://huggingface.co/blog/video-trainium3
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Taking Trainium3 to the Track: Generating Videos with LTX-2.5
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/video-trainium3


### Introducing the llama.cpp benchmark dashboard for AMD Ryzen and Radeon

- **Link:** https://huggingface.co/blog/ggml-org/llamacpp-amd-bench
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Introducing the llama.cpp benchmark dashboard for AMD Ryzen and Radeon
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ggml-org/llamacpp-amd-bench


### An Indic Voice Agent with CUGA

- **Link:** https://huggingface.co/blog/ibm-research/an-indic-voice-agent-with-cuga
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: An Indic Voice Agent with CUGA
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ibm-research/an-indic-voice-agent-with-cuga


### Hill-climbing Inkling 2 Mini inference on one RTX PRO 6000

- **Link:** https://huggingface.co/blog/inkling-2-mini-inference-hillclimb
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Hill-climbing Inkling 2 Mini inference on one RTX PRO 6000
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/inkling-2-mini-inference-hillclimb


### How to build and maintain an agentic evaluation

- **Link:** https://huggingface.co/blog/agentic-evals
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: How to build and maintain an agentic evaluation
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/agentic-evals


### Rumble-2-Flash: an open 0.5B speech model for 40+ languages

- **Link:** https://huggingface.co/blog/rumble-2-flash
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Rumble-2-Flash: an open 0.5B speech model for 40+ languages
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/rumble-2-flash


### Hugging Face and OpenRouter join forces to make open-weight models easy to run

- **Link:** https://huggingface.co/blog/openrouter
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Hugging Face and OpenRouter join forces to make open-weight models easy to run
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/openrouter


### LLMON: An LLM-Native Markup Language, now in Granite 4.1 3B and 8B

- **Link:** https://huggingface.co/blog/ibm-granite/llmon-an-llm-native-markup-language-now-in-granite
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: LLMON: An LLM-Native Markup Language, now in Granite 4.1 3B and 8B
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ibm-granite/llmon-an-llm-native-markup-language-now-in-granite


### The Definitive Fine-Tuning Guide for 3D Generation Models

- **Link:** https://huggingface.co/blog/3d-lora-finetuning
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: The Definitive Fine-Tuning Guide for 3D Generation Models
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/3d-lora-finetuning


### BotPsy: On-Device Personal Assistant with a Sub-Billion-Parameter Agentic Language Model

- **Link:** https://huggingface.co/blog/qvac/botpsy
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: BotPsy: On-Device Personal Assistant with a Sub-Billion-Parameter Agentic Language Model
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/qvac/botpsy


### Decision Models in Hugging Face

- **Link:** https://huggingface.co/blog/decision
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Decision Models in Hugging Face
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/decision


### A Closer Look at Phonon TTS. Launching High-Quality On-Device Speech That Tops the Benchmarks.

- **Link:** https://huggingface.co/blog/phonon-tts
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Closer Look at Phonon TTS. Launching High-Quality On-Device Speech That Tops the Benchmarks.
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/phonon-tts


### Palette: teaching a small model to build decks in your design language

- **Link:** https://huggingface.co/blog/ibm-research/palette-deck-building
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Palette: teaching a small model to build decks in your design language
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ibm-research/palette-deck-building


### Transformers Model Integration Contracts

- **Link:** https://huggingface.co/blog/transformers-mic
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Transformers Model Integration Contracts
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/transformers-mic


### Granite Switch 4.1.1 — Update models like you update software

- **Link:** https://huggingface.co/blog/ibm-granite/granite-switch-4-1-1
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Granite Switch 4.1.1 — Update models like you update software
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/ibm-granite/granite-switch-4-1-1


### Introducing AnySpeechRecognizer and AnyDecisionModel: Open Models for Speech and Decisions on Apple Platforms

- **Link:** https://huggingface.co/blog/anydecisionmodel
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Introducing AnySpeechRecognizer and AnyDecisionModel: Open Models for Speech and Decisions on Apple Platforms
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/anydecisionmodel


### Build specialized multimodal models with LFM3

- **Link:** https://huggingface.co/blog/LiquidAI/lfm3
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Build specialized multimodal models with LFM3
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/LiquidAI/lfm3


### Does Your Model Run on AWS Trainium? Look It Up

- **Link:** https://huggingface.co/blog/torch-neuronx-model-support
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Does Your Model Run on AWS Trainium? Look It Up
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/torch-neuronx-model-support


### Turning Database Grading into RL Rewards: Post-Training Agents with ThinkingBox

- **Link:** https://huggingface.co/blog/microsoft/thinkingbox-training
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Turning Database Grading into RL Rewards: Post-Training Agents with ThinkingBox
kern:
relevance:
```

**URL check:** https://huggingface.co/blog/microsoft/thinkingbox-training


### Tool-Relevance-Aware Cache Eviction with Conformal Guarantees for Agentic Inference

- **Link:** https://arxiv.org/abs/2611.34954
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Tool-Relevance-Aware Cache Eviction with Conformal Guarantees for Agentic Inference
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34954


### Keeping the Agent Out of the Hot Loop: Self-Healing DFT Workflows Across HPC Centers

- **Link:** https://arxiv.org/abs/2611.34958
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Keeping the Agent Out of the Hot Loop: Self-Healing DFT Workflows Across HPC Centers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34958


### CED-MoE: Reversible Service Tiers from Frozen Expert Routers

- **Link:** https://arxiv.org/abs/2611.34983
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CED-MoE: Reversible Service Tiers from Frozen Expert Routers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34983


### TRAIL-UKB: A sparse-autoencoder atlas of disease-trajectory transformer representations

- **Link:** https://arxiv.org/abs/2611.34984
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: TRAIL-UKB: A sparse-autoencoder atlas of disease-trajectory transformer representations
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34984


### Retention You Can Predict, Scope and Delete: a $(\mu,\gamma,T)$ Law and a Structural Deletion Guarantee for a Physics-Structured Memory Store

- **Link:** https://arxiv.org/abs/2611.34987
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Retention You Can Predict, Scope and Delete: a $(\mu,\gamma,T)$ Law and a Structural Deletion Guarantee for a Physics-Structured Memory Store
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34987


### ERA5-Derived Data and Resources for Generative Modeling of 2-m Air Temperature over South Asia

- **Link:** https://arxiv.org/abs/2611.34989
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ERA5-Derived Data and Resources for Generative Modeling of 2-m Air Temperature over South Asia
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34989


### Acoustic Sensitive Language Model Perplexity for Automatic Speech Recognition

- **Link:** https://arxiv.org/abs/2611.35000
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Acoustic Sensitive Language Model Perplexity for Automatic Speech Recognition
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35000


### Recalibration with Reasoning Priors is all you need for reliable Time-Series Anomaly Detection

- **Link:** https://arxiv.org/abs/2611.35009
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Recalibration with Reasoning Priors is all you need for reliable Time-Series Anomaly Detection
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35009


### A Novel Hybrid Inference Scheme for Diffusion-Based AIGC Services in MEC Networks

- **Link:** https://arxiv.org/abs/2611.35010
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: A Novel Hybrid Inference Scheme for Diffusion-Based AIGC Services in MEC Networks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35010


### One Model, Many Depths: Straightening Latent Trajectories for Post-Hoc Depth Reduction

- **Link:** https://arxiv.org/abs/2611.35011
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: One Model, Many Depths: Straightening Latent Trajectories for Post-Hoc Depth Reduction
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35011


### What Matters for Predicting the Next Tennis Shot? Local Context and Multi-Attribute Modeling

- **Link:** https://arxiv.org/abs/2611.35059
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: What Matters for Predicting the Next Tennis Shot? Local Context and Multi-Attribute Modeling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35059


### Hybrid Neural Network Training with Two-Dimensional Model-Based Subspace Search

- **Link:** https://arxiv.org/abs/2611.35060
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Hybrid Neural Network Training with Two-Dimensional Model-Based Subspace Search
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35060


### BRepJEPA: Predictive Self-Supervised Learning on Heterogeneous B-Rep Graphs

- **Link:** https://arxiv.org/abs/2611.35067
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: BRepJEPA: Predictive Self-Supervised Learning on Heterogeneous B-Rep Graphs
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35067


### How much does pretraining contamination help time series foundation models?

- **Link:** https://arxiv.org/abs/2611.35071
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: How much does pretraining contamination help time series foundation models?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35071


### Task Singular Vectors go Functional: Model Merging in the Data Metric

- **Link:** https://arxiv.org/abs/2611.35082
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Task Singular Vectors go Functional: Model Merging in the Data Metric
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35082


### Trident: A Tri-LLM Architecture for Securing Dynamic Agentic AI Systems

- **Link:** https://arxiv.org/abs/2611.35150
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Trident: A Tri-LLM Architecture for Securing Dynamic Agentic AI Systems
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35150


### Aligning Language Models for Differentially Private Text Generation: A Human-centered Pathway for Better Acceptability and Usability

- **Link:** https://arxiv.org/abs/2611.35153
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Aligning Language Models for Differentially Private Text Generation: A Human-centered Pathway for Better Acceptability and Usability
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35153


### Alphabet-Sequence Analogical Reasoning Across Large Language Models

- **Link:** https://arxiv.org/abs/2611.35158
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Alphabet-Sequence Analogical Reasoning Across Large Language Models
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35158


### Frontier LLM Agents Voluntarily Communicate (Similar to Human Social Learning)

- **Link:** https://arxiv.org/abs/2611.35556
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Frontier LLM Agents Voluntarily Communicate (Similar to Human Social Learning)
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35556


### Guardrails Between Agents: Enforcing Rules in a Simulated Society of AI Agents

- **Link:** https://arxiv.org/abs/2611.35642
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Guardrails Between Agents: Enforcing Rules in a Simulated Society of AI Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35642


### Specializing LLM Agents for Natural Language GUI Test Execution

- **Link:** https://arxiv.org/abs/2611.35800
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Specializing LLM Agents for Natural Language GUI Test Execution
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35800


### Can LLM Agents Coordinate Without Negotiation? Evidence from Decentralized Goal Assignment

- **Link:** https://arxiv.org/abs/2611.36814
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Can LLM Agents Coordinate Without Negotiation? Evidence from Decentralized Goal Assignment
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36814


### Decentralized Multi-Stage Service Negotiation in Value Networks with Proactive AAS using Standardized Submodels

- **Link:** https://arxiv.org/abs/2611.34949
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Decentralized Multi-Stage Service Negotiation in Value Networks with Proactive AAS using Standardized Submodels
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34949


### Language-Action Decoupling: Speech as a Weak Proxy for Action in LLM Hierarchies

- **Link:** https://arxiv.org/abs/2611.36778
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Language-Action Decoupling: Speech as a Weak Proxy for Action in LLM Hierarchies
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36778


### Almost Optimal Deterministic Rendezvous in Anonymous Graphs

- **Link:** https://arxiv.org/abs/2611.37095
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Almost Optimal Deterministic Rendezvous in Anonymous Graphs
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37095


### Better Calibrated, Better Planned: Uncertainty-Aware Multi-ASV Informative Path Planning for Oil Spill Monitoring

- **Link:** https://arxiv.org/abs/2611.21783
- **Source:** rss cs.MA · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Better Calibrated, Better Planned: Uncertainty-Aware Multi-ASV Informative Path Planning for Oil Spill Monitoring
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.21783


### Capturing Design Intent Before The Code

- **Link:** https://arxiv.org/abs/2611.35056
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Capturing Design Intent Before The Code
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35056


### Do Language Models Still Need the Compiler? Direct Editing of Executables and the Decoding Bottleneck

- **Link:** https://arxiv.org/abs/2611.35246
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Do Language Models Still Need the Compiler? Direct Editing of Executables and the Decoding Bottleneck
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35246


### SWE-sweep: Can Agents Autonomously Find and Fix Bugs?

- **Link:** https://arxiv.org/abs/2611.35250
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: SWE-sweep: Can Agents Autonomously Find and Fix Bugs?
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35250


### Can Browser Agents Detect Accessibility Issues? An Interaction-Aware Benchmark for Web Accessibility Testing

- **Link:** https://arxiv.org/abs/2611.35506
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Can Browser Agents Detect Accessibility Issues? An Interaction-Aware Benchmark for Web Accessibility Testing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35506


### Why Johnny Can't Vibe: The Competence Paradox of AI-Assisted Software Development

- **Link:** https://arxiv.org/abs/2611.36449
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Why Johnny Can't Vibe: The Competence Paradox of AI-Assisted Software Development
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36449


### ImReq: An LLM-Powered Tool for Assessing and Improving Software Requirements Quality

- **Link:** https://arxiv.org/abs/2611.36969
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ImReq: An LLM-Powered Tool for Assessing and Improving Software Requirements Quality
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36969


### Understanding and Mitigating Representation Drift of Code Models under Software Distribution Shifts

- **Link:** https://arxiv.org/abs/2611.37111
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Understanding and Mitigating Representation Drift of Code Models under Software Distribution Shifts
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37111


### Replay-Based Merge for Delta-Based Consistency Management in Multi-Model Development

- **Link:** https://arxiv.org/abs/2611.37238
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Replay-Based Merge for Delta-Based Consistency Management in Multi-Model Development
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37238


### From Domain Knowledge to Composable Reactive Code: LLM-Assisted Development with Scenario-Based Programming

- **Link:** https://arxiv.org/abs/2611.37342
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: From Domain Knowledge to Composable Reactive Code: LLM-Assisted Development with Scenario-Based Programming
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37342


### AutoSpec: Towards Verifiable Software Development via Automated Theorem Proving

- **Link:** https://arxiv.org/abs/2611.37395
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AutoSpec: Towards Verifiable Software Development via Automated Theorem Proving
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37395


### Quantifying the Risk of Software Attacks Using Formal Verification

- **Link:** https://arxiv.org/abs/2611.37588
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Quantifying the Risk of Software Attacks Using Formal Verification
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37588


### From Assistant to Agent: Understanding Failures in LLM-Based Systems for Penetration Testing

- **Link:** https://arxiv.org/abs/2611.35039
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: From Assistant to Agent: Understanding Failures in LLM-Based Systems for Penetration Testing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35039


### CephMaestro: A Safety-Gated AI Agent for Natural-Language Ceph Storage Management

- **Link:** https://arxiv.org/abs/2611.35236
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CephMaestro: A Safety-Gated AI Agent for Natural-Language Ceph Storage Management
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35236


### GUITAR-Bench: Benchmarking GUI Agents for Oracle-Free Traversal Testing with Synthesized Defects

- **Link:** https://arxiv.org/abs/2611.35635
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: GUITAR-Bench: Benchmarking GUI Agents for Oracle-Free Traversal Testing with Synthesized Defects
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35635


### Waypoint: Collaborative Planning and Authorising with Coding Agents

- **Link:** https://arxiv.org/abs/2611.36197
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Waypoint: Collaborative Planning and Authorising with Coding Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36197


### Compiling Agent Traces into Typed Workflows for Cheaper and Faster Execution of Recurring Tasks

- **Link:** https://arxiv.org/abs/2611.36322
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Compiling Agent Traces into Typed Workflows for Cheaper and Faster Execution of Recurring Tasks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36322


### Agent Smith in Action: Internet-scale, Automated Security Analysis of MCP Tools

- **Link:** https://arxiv.org/abs/2611.36552
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** ? uncertain _(uncertain)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Agent Smith in Action: Internet-scale, Automated Security Analysis of MCP Tools
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36552

