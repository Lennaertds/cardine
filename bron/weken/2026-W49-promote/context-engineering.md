# Promote drafts — 2026-W49 — Context Engineering

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### A Mutual Information Perspective on Combining Sample-Wise and Feature-Wise Contrastive Learning

- **Link:** https://arxiv.org/abs/2611.37018
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** A combined sample-wise and feature-wise contrastive learning objective, guided by mutual information analysis and feature standardization, improves image representation learning and cross-modal retrieval over individual objectives and existing self-supervised methods.
- **Abstract:** Contrastive representation learning typically contrasts corresponding samples across two views, as in InfoNCE. However, the mutual information bound of sample-wise InfoNCE is limited by the number of negative samples and does not explicitly discourage redundancy across features. To address these issues, we study sample-wise and feature-wise contrastive learning through a common mutual information formulation to understand how to combine them. Our analysis of the feature axis reveals an additional penalty arising from the dependence and non-exchangeability of feature channels and motivates fea…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: A Mutual Information Perspective on Combining Sample-Wise and Feature-Wise Contrastive Learning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37018


### VideoNPC: Agentic Navigation with Multimodal Memory and Predictive Control for Long-Video Understanding

- **Link:** https://arxiv.org/abs/2611.35465
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** VideoNPC combines a multimodal navigational memory with model predictive retrieval control to improve long-video question answering through uncertainty-aware receding-horizon planning.
- **Abstract:** Agentic long-video understanding requires an agent to locate sparse, temporally distributed evidence to answer complex questions. Despite advances, existing video agents commonly rely on text-centric, flat memories and select actions myopically, without evaluating whether an action can reduce uncertainty in subsequent retrieval steps before executing it. In this paper, we propose VideoNPC, an agentic Navigation framework that includes a multimodal navigational memory with Predictive Control for long-video understanding. To organize long videos for relational navigation, the memory consists of…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: VideoNPC: Agentic Navigation with Multimodal Memory and Predictive Control for Long-Video Understanding
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35465


### DMTP: A Better First Token for Block Drafting via MTP

- **Link:** https://arxiv.org/abs/2611.37561
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** DMTP cooperatively combines native multi-token prediction with parallel DFlash drafting to improve speculative decoding accuracy and throughput for large language model inference.
- **Abstract:** Speculative decoding accelerates Large Language Model (LLM) inference by verifying lightweight draft proposals in parallel. Parallel block drafters such as DFlash generate multiple candidates in a single pass, yet strict left-to-right verification discards the entire block whenever the first candidate is rejected. Conversely, native Multi-Token Prediction (MTP) modules trained alongside the target model offer strong first-token accuracy and out-of-distribution generalization, but incur serial latency when extended across multiple steps. To address these limitations, we introduce DMTP, a coope…
- **Upvotes:** 12

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: DMTP: A Better First Token for Block Drafting via MTP
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37561


### G-Skill: Graph-Grounded Skill Evolution for Agentic Reinforcement Learning

- **Link:** https://arxiv.org/abs/2611.36935
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** G-Skill represents accumulated experience as task-specific state-transition graphs to construct and evolve reusable skills for large language model agents, improving exploration and generalization in agentic reinforcement learning.
- **Abstract:** Equipping large language model agents with reusable skills improves exploration and generalization in agentic reinforcement learning. However, existing skill-learning methods typically distill trajectories into isolated skills via costly language-model generation and update the bank only by adding or removing whole skills, leaving cross-trajectory experience underutilized and local flaws hard to revise. We propose G-Skill, a graph-grounded skill evolution framework that represents accumulated experience as persistent task-specific state-transition graphs rather than standalone skills. Through…
- **Upvotes:** 3

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: G-Skill: Graph-Grounded Skill Evolution for Agentic Reinforcement Learning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36935


### More Informed Teachers, Less Reliable Supervision: An Empirical Analysis of Privileged On-Policy Distillation for Retrieval-Augmented Generation

- **Link:** https://arxiv.org/abs/2611.36826
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** A more informed teacher in on-policy distillation can yield less useful supervision because the student is updated on its own sampled tokens, and aligning the supervised answer sequence is critical for effective learning.
- **Abstract:** On-policy distillation (OPD) trains a student by asking a teacher to score the student's own generated response. Privileged OPD additionally gives the teacher gold answers or supporting evidence, with the natural expectation that more information yields better supervision. Unlike supervised fine-tuning, however, OPD updates the student's sampled tokens rather than the teacher's answer. We uncover a counterintuitive phenomenon: a more informed teacher can produce less useful OPD supervision. Across three complete development sets and three seeds, adding gold evidence does not reliably improve…
- **Upvotes:** 30

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: More Informed Teachers, Less Reliable Supervision: An Empirical Analysis of Privileged On-Policy Distillation for Retrieval-Augmented Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36826


### Bathys: Advancing Deep Search Agents

- **Link:** https://arxiv.org/abs/2611.32660
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** Bathys 9B and 27B deep search agents are trained through verifiable question synthesis, supervised fine-tuning, Kahneman-Tversky Optimization, and Compaction-Managed Group Sequence Policy Optimization to improve evidence-grounded search and achieve strong BrowseComp results.
- **Abstract:** Deep search is a critical capability for agents tackling complex, open-ended tasks, where solving a problem requires iterative information gathering, query reformulation, and evidence-based verification rather than a single retrieval step. To address these requirements, we present Bathys 9B and 27B deep search agents built around a training framework that spans verifiable question synthesis, post-training, and online reinforcement learning (RL) under context compression. Our high-quality data construction ensures both search depth and reliability: each clue is reformulated as an indirect refe…
- **Upvotes:** 9

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Loop Engineering
title: Bathys: Advancing Deep Search Agents
kern: "Bathys 9B en 27B zijn deep-search agenten getraind met verifieerbare vraag-synthese, supervised fine-tuning, Kahneman-Tversky-optimalisatie en online reinforcement learning onder contextcompressie; ze verfijnen zoekqueries iteratief en valideren bewijs."
relevance: "Relevant voor zoekagenten, iteratieve informatiegaring en contextcompressie in agent-harnesses."
```

**URL check:** https://arxiv.org/abs/2611.32660


### EponaX: Recipes for Training and Deploying World-Action Models in the Real World

- **Link:** https://arxiv.org/abs/2611.35081
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** World-action models promise to turn predictive scene representations directly into driving decisions. Deploying these models on real vehicles requires processing multi-camera context and long-horizon dynamics within the onboard computation budget. The planner must also retrieve the right evidence as its trajectory hypothesis evolves. We introduce EponaX, which scales world-action modeling by rethinking how driving evidence is represented and converted into action. Our approach preserves fine-grained visual evidence, compresses calibrated surround observations into a compact multi-view represe…
- **Upvotes:** 105

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: EponaX: Recipes for Training and Deploying World-Action Models in the Real World
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35081


### HarnessMM: Recursive Self-Improvement for Harness Token Efficiency

- **Link:** https://arxiv.org/abs/2610.32813
- **Source:** HF q:harness · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** HarnessMinusMinus (HarnessMM) is a research project on improving the efficiency of agent harnesses, the software coordinating model reasoning, tool execution, and feedback. This technical report consolidates its shared framework, implementations, and empirical studies across coding, tool-based, and visual-agent settings. Agent harnesses often invoke reasoning after each tool result, even when earlier calls have already determined subsequent actions. HarnessMM addresses this overhead through guarded decision reuse and recursive self-improvement (RSI). RSI refines author prompts, context settin…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Harness Engineering
title: HarnessMM: Recursive Self-Improvement for Harness Token Efficiency
kern: "HarnessMinusMinus verlaagt tokenkosten in agent-harnesses via guarded decision reuse en recursieve zelfverbetering die prompts en contextinstellingen verfijnt."
relevance: "Rechtstreeks relevant voor agent-harness-efficiëntie en token-/kostenoptimalisatie."
```

**URL check:** https://arxiv.org/abs/2610.32813


### MUSE: A Theory-Harnessed Story Engine for Vibe Narrativizing

- **Link:** https://arxiv.org/abs/2609.15188
- **Source:** HF q:harness · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** MUSE is a theory-driven story engine that converts natural-language writing requirements into coherent narratives by organizing story knowledge as structured guidance and preserving decisions across planning, drafting, and revision.
- **Abstract:** LLMs can generate fluent prose. Story quality depends on how decisions about plot, character, and language work together across planning, drafting, and revision. Guiding these decisions presents two bottlenecks: the quality of story guidance and its sustained use. We formulate Vibe Narrativizing as the task of turning natural-language writing requirements into a finished story and present MUSE, a Theory-Harnessed Story Engine. MUSE organizes story knowledge as guidance for specific decisions and carries those decisions into subsequent creative work. Knowledge engineering develops Robert McKee…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: MUSE: A Theory-Harnessed Story Engine for Vibe Narrativizing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.15188


### From Interaction Traces to Persistent Skills: Online Evolution for Computer-Use Agents

- **Link:** https://arxiv.org/abs/2609.04869
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** An online framework converts agent interaction trajectories into a persistent, versioned skill library that improves fixed computer-use agents over time, though benefits vary by domain and repeated revisions do not ensure task recovery.
- **Abstract:** Computer-use agents can execute increasingly complex tasks in graphical interfaces, but their interaction experience is typically transient: procedural knowledge acquired from one rollout is not systematically retained, refined, and reused in later tasks. Existing skill libraries provide external procedural knowledge, yet their incremental value over the same agent operating without skills, as well as their longitudinal dynamics under repeated interaction, remain insufficiently characterized. We present an online skill-evolution framework that converts interaction trajectories and evaluator f…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: From Interaction Traces to Persistent Skills: Online Evolution for Computer-Use Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.04869


### Adaptation of Computer Use Agents to New Software with User Manuals

- **Link:** https://arxiv.org/abs/2610.23012
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-computer-use-agent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** MAGE leverages user manuals as scalable procedural knowledge to guide planning and policy adaptation for computer-use agents, reducing reliance on human-authored demonstrations and improving task success in unseen GUI applications.
- **Abstract:** Recent advances in multimodal foundation models have significantly improved the ability to operate real-world software through graphical user interfaces (GUIs) using visual observations and natural language instructions. However, maintaining strong performance on unseen applications remains challenging, as practical tasks often require long-horizon procedural knowledge and application-specific operation patterns. In addition, constructing executable tasks and collecting corresponding trajectories for training still heavily rely on human-annotated data, incurring substantial cost. In this pape…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: Adaptation of Computer Use Agents to New Software with User Manuals
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.23012


### UniCoRn: A Benchmark for Unified Compression and Reranking

- **Link:** https://arxiv.org/abs/2611.35302
- **Source:** HF q:repocontext · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** Reranking and context compression are complementary strategies for identifying relevant document context in retrieval-augmented generation. Despite recent methods that combine both, their joint evaluation remains limited. Existing benchmarks measure end-task accuracy in clean retrieval settings, revealing little about why methods fail or how compression interacts with reranking. We introduce UniCoRn, a three-tier benchmark for unified evaluation of compression and reranking. The first tier, unit testing, isolates compression failure modes under controlled, retrieval-free settings. The second-…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: UniCoRn: A Benchmark for Unified Compression and Reranking
kern: "UniCoRn is een drielaags benchmark voor compressie en reranking in retrieval-augmented generatie, inclusief unit-testen die compressiefalingswijzen isoleren in gecontroleerde settings."
relevance: "Biedt evaluatiemethodiek voor contextcompressie en reranking in codebase-indexering."
```

**URL check:** https://arxiv.org/abs/2611.35302


### ConTra: A Training Framework for Effective Contextual Retrieval via Prefix Generation

- **Link:** https://arxiv.org/abs/2611.34366
- **Source:** HF q:repocontext · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** Data management systems organize large text collections for tasks such as finding relevant studies and extracting contract clauses. Systems make long documents searchable by splitting them into independently indexed chunks. Chunking can separate text from its identifying details. The indexing challenge is to keep each chunk independently searchable while preserving the context needed to find and rank it. Existing methods either encode that context in chunk vectors or attach it as a text prefix. Context encoded only in vectors is unavailable to text rerankers. Prompted prefixes serve both vect…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: ConTra: A Training Framework for Effective Contextual Retrieval via Prefix Generation
kern: "ConTra is een trainingsraamwerk voor contextual retrieval dat context als tekstprefix aan geïndexeerde chunks toevoegt, zodat zowel vector- als tekstgebaseerde rerankers de context kunnen benutten."
relevance: "Direct relevant voor contextual retrieval en indexering van lange code/documenten."
```

**URL check:** https://arxiv.org/abs/2611.34366


### RPTune: Learned Context Curation for LLM Catalog Search

- **Link:** https://arxiv.org/abs/2610.00964
- **Source:** HF q:repocontext · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** RPTune improves small-business product search by combining learned catalog curation with LLM post-training guided by catalog-specific feedback.
- **Abstract:** For small merchant businesses (SMBs) whose catalogs fit within a long-context LLM, full-catalog prompting offers a compelling alternative to multi-stage retrieval designed primarily for large marketplaces with millions of items. However, fitting the full catalog into the context window does not ensure that the model can use it effectively, since LLMs do not exploit long contexts uniformly. We therefore study in-context catalog search through two complementary questions: (1) how to curate and present catalogs to the LLM, and (2) how to adapt the LLM for product selection on curated contexts. W…
- **Upvotes:** 14

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: RPTune: Learned Context Curation for LLM Catalog Search
kern: "RPTune bestudeert hoe catalogen voor lange-context-LLM's worden samengesteld en gepresenteerd, en past de LLM via post-training aan op gecureerde context."
relevance: "Relevante inzichten over context-curatie en in-context retrieval voor lange-documentzoekopdrachten."
```

**URL check:** https://arxiv.org/abs/2610.00964


### WebCoder: Scaling General Frontend Development with Artifact-Grounded Agentic Reinforcement Learning

- **Link:** https://arxiv.org/abs/2610.23104
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-sandbox-coding-agent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Gist (HF ai_summary):** WebCoder is a frontend development agent trained via artifact-grounded reinforcement learning that evaluates progress through executable artifacts and improves long-horizon task satisfaction.
- **Abstract:** Real-world frontend development requires agents to compose reproduction, generation, modification, and repair over an evolving application state. Learning a general policy for this process requires translating heterogeneous execution feedback into task-aligned rewards and effective credit assignment across long sequences of interdependent actions. We introduce WebCoder, a general frontend development agent trained with artifact-grounded agentic reinforcement learning. Our key idea is to assess diverse development activities through their effects on a shared executable artifact and its satisfa…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Loop Engineering
title: WebCoder: Scaling General Frontend Development with Artifact-Grounded Agentic Reinforcement Learning
kern: "WebCoder is een frontend-ontwikkelagent getraind met artifact-grounded agentische reinforcement learning, die voortgang beoordeelt via uitvoerbare artefacten en langhorizon-tevredenheid van taken."
relevance: "Relevant voor coderingsagenten en agentische RL over lange horizon."
```

**URL check:** https://arxiv.org/abs/2610.23104


### Token Pooling-Aware Training for Multi-Vector Embedding Models

- **Link:** https://huggingface.co/blog/token-pooling
- **Source:** HF blog · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Token Pooling-Aware Training for Multi-Vector Embedding Models
kern: "Training die rekening houdt met token pooling in multi-vector embedding-modellen, gericht op retrieverdichtheid en het aantal vectoren per document."
relevance: "Relevant voor semantische code search en efficiënte embedding-indexering."
```

**URL check:** https://huggingface.co/blog/token-pooling


### Memory Matters, but Retrieval Is Not Enough: An Empirical Study of Memory Systems

- **Link:** https://arxiv.org/abs/2611.35997
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Memory Matters, but Retrieval Is Not Enough: An Empirical Study of Memory Systems
kern: "Empirische studie naar memoriesystemen die aantoont dat alleen retrieval niet voldoende is voor effectief agent- en RAG-gebruik."
relevance: "Relevant voor RAG, context engineering en agentgeheugen bij codebase-interactie."
```

**URL check:** https://arxiv.org/abs/2611.35997


### "Not Used Elsewhere" Is Not "Unused" in a Lean Formalization of the Riemann Hypothesis: Reverse Lookup Against the Compiled Index, Based on Eduinformatics

- **Link:** https://arxiv.org/abs/2611.37167
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: "Not Used Elsewhere" Is Not "Unused" in a Lean Formalization of the Riemann Hypothesis: Reverse Lookup Against the Compiled Index, Based on Eduinformatics
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37167
