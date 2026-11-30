# Promote drafts — 2026-W49 — Vision, docs & perception

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### ADEPT: Expert-Guided Policy Learning for Visual Game Agents via Action-Focused Step-Level Supervision

- **Link:** https://arxiv.org/abs/2611.37849v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Abstract:** Training visual game agents that map multimodal observations directly to native keyboard-and-mouse actions is challenging: offline imitation suffers from costly data collection, diluted action supervision, and poor generalization to unseen states, whereas online reinforcement learning struggles with sparse terminal rewards over long horizons. We propose Apprentice, a three-stage framework that trains a unified visual game agent across diverse games, leveraging lightweight programmatic experts that read internal game states during training as both offline demonstrators and online step-level ju…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ADEPT: Expert-Guided Policy Learning for Visual Game Agents via Action-Focused Step-Level Supervision
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37849v1


### Entity3R: An End-to-End Entity-Aware Geometric Foundation Model

- **Link:** https://arxiv.org/abs/2611.35909
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Abstract:** Class-agnostic 3D entity understanding aims to recover open-world entity identities with basic scene geometry from multi-view images or videos. Recent state-of-the-art methods built on instance-grounded geometric foundation models rely on hyperparameter-sensitive clustering to decode objects, which makes entity mask inference unreliable and costly. They also inherit the low native resolution of geometry transformers, limiting fine-grained entity perception. We present Entity3R, an end-to-end, entity-aware 3D/4D geometric foundation model. Entity3R extracts high-resolution geometry-instance re…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Entity3R: An End-to-End Entity-Aware Geometric Foundation Model
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35909


### VASP: Visual-anchored Agent for Scientific Poster Generation

- **Link:** https://arxiv.org/abs/2611.36048
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Abstract:** Scientific poster generation condenses a paper into a single page, where visual evidence must remain legible and clearly support the paper's central claims. Existing approaches exhibit two mismatches: a layout mismatch, in which text arrangements or templates constrain visual evidence regardless of its scientific importance, and an execution mismatch, in which models estimate geometry that programs can compute directly. Consequently, key evidence can be compressed or incompletely extracted, while refinement focused on space utilization leaves its association with the claims it supports unchec…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: VASP: Visual-anchored Agent for Scientific Poster Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36048


### High-Fidelity Image Matting with Pixel-Space Diffusion Transformers

- **Link:** https://arxiv.org/abs/2611.34929
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Abstract:** Diffusion models have shown strong potential for image matting by transferring generative priors learned from large-scale pretraining. However, existing approaches largely rely on latent diffusion models, whose compressed representations and VAE-based reconstruction introduce a mismatch with the high-frequency precision required for matting. We present PixelMatte, a framework that adapts pretrained pixel-space diffusion transformers for high-fidelity image matting. We show that strong image-conditioned matting capabilities can be acquired even from a pure text-to-image model without paired im…
- **Upvotes:** 22

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: High-Fidelity Image Matting with Pixel-Space Diffusion Transformers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34929


### Same Seed, Different Picture? Deciding Early at Low Resolution for Seed-Faithful Few-Step Flow Sampling

- **Link:** https://arxiv.org/abs/2611.30728
- **Source:** HF week · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** A training-free sampler improves few-step text-to-image generation by deciding composition at low resolution before rendering full-resolution details, achieving faster and more faithful outputs.
- **Abstract:** Few-step samplers make large text-to-image flow models fast, but from the same noise they no longer generate the image of the standard 50-step sampler. Subjects, attributes and layout change, not just fine detail. We trace this loss of seed fidelity to the start of sampling. The coarse part of the initial noise decides coarse structure first, while the noise level is still above 0.9. Few-step samplers cross this range in their first steps, which account for 25-52% of their distance to the 50-step reference. Because this decision is coarse, a half-resolution run from the same coarse noise can…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Same Seed, Different Picture? Deciding Early at Low Resolution for Seed-Faithful Few-Step Flow Sampling
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.30728


### MammoClaw: Towards Skill-Evolving Agent Harness for Breast Cancer Mammography Analysis

- **Link:** https://arxiv.org/abs/2609.31789
- **Source:** HF q:harness · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** MammoClaw is a training-free agent framework using frozen multimodal language models and mammography-specific tools to iteratively gather evidence, with self-evolving skills improving tool use and performance on breast imaging tasks.
- **Abstract:** In this work, we explore MammoClaw, a training-free agent framework that leverages frozen MLLMs for mammography analysis. To support agentic investigation, we equip the agent with lightweight mammography-specific tools for targeted image analysis, including ROI, paired-view, and contralateral-breast examination. MammoClaw iteratively gathers evidence through these tools, while skill evolution enables non-parametric adaptation by transforming failed trajectories into reusable guidance for later runs. We evaluate the framework on BI-RADS assessment and breast density estimation tasks. In our ex…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MammoClaw: Towards Skill-Evolving Agent Harness for Breast Cancer Mammography Analysis
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.31789


### WeVisDoc: From Coverage to Capability for Robust End-to-End Document Parsing

- **Link:** https://arxiv.org/abs/2609.20423
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** A two-stage data-centric framework improves document parsing robustness by broadening training coverage and using diagnostic probes to guide targeted data construction and token budget reallocation.
- **Abstract:** Document parsing converts document images into structured content and requires reliable performance across diverse layouts and acquisition conditions. Yet training corpora are biased toward common document types and clean digital pages, while expanding coverage alone does not specify how to address a parser's remaining weaknesses. We present WeVisDoc, a two-stage data-centric framework for robust end-to-end document parsing. Stage I broadens semantic, structural, and appearance coverage through heterogeneous data and structure-preserving degradation synthesis. Stage II uses a held-out probe t…
- **Upvotes:** 16

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: WeVisDoc: From Coverage to Capability for Robust End-to-End Document Parsing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.20423


### ParseBench-2: Severity-Aware Evaluation of Document Parsing

- **Link:** https://arxiv.org/abs/2611.17400
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** A method for deriving document-parsing metrics from human severity policies produces a benchmark whose metrics align more closely with expert judgments and penalize few benign variations while evaluating vision-language and document parsing systems.
- **Abstract:** Document-parsing metrics can give high scores to outputs that change important facts and penalize changes that preserve meaning. People can often judge these consequences more easily than they can design a metric to measure them. We introduce a method for developing parsing metrics from severity policies that specify how each error type should affect the score. We express these policies through test scenarios that specify how a metric should behave. We then optimize the metric implementations against these fixed expectations, using coding agents to refine comparison rules, error detectors and…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: ParseBench-2: Severity-Aware Evaluation of Document Parsing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.17400


### AmbiHTMLBench: A Benchmark for HTML-based Visually Rich Document parsing

- **Link:** https://arxiv.org/abs/2611.06449
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** HTML is shown to better preserve layout-sensitive document structure than Markdown, and a new benchmark evaluates multimodal systems on document-to-HTML reconstruction using objective and human-aligned metrics, with task-specific fine-tuning improving a small expert model.
- **Abstract:** Traditional document parsing systems use Markdown as their output representation, which is effective for linear text but does not fully preserve fine-grained spatial structure, table geometry, visual hierarchy, or rendering semantics. We show that HTML is advantageous for heterogeneous and layout-sensitive documents whose representations must remain editable, inspectable, and reusable, and introduce AmbiHTMLBench to systematically study this setting. In this benchmark, given a real-world document, a model must recover executable HTML that preserves its content, organization, and visual appear…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AmbiHTMLBench: A Benchmark for HTML-based Visually Rich Document parsing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.06449


### Jina-OCR-v1: Efficient Document Parsing with Speculative Decoding and Dense Verifiable Rewards

- **Link:** https://arxiv.org/abs/2609.03181
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** Jina-OCR-v1 is an efficient end-to-end document parsing model that uses a compressed vision encoder, sparse mixture-of-experts decoder, and recursive speculative decoding to achieve high accuracy and fast inference on low-budget GPUs.
- **Abstract:** We present Jina-OCR-v1, an end-to-end document parsing model built to serve on low-budget GPUs. It combines the compressed-vision encoder and the 3B mixture-of-experts decoder of DeepSeek-OCR, which activates about 570M parameters per token, with a FastMTP speculative decoding head that shares a single draft block recursively across K=3 prediction steps. Greedy verification makes decoding lossless. Post-training combines instruction alignment, robustness fine-tuning on difficult documents, and GRPO under dense verifiable rewards: deterministic formula, table, and structural checks that award…
- **Upvotes:** 13

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Jina-OCR-v1: Efficient Document Parsing with Speculative Decoding and Dense Verifiable Rewards
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.03181


### P2TPO: Structure-Aligned Page-to-Token Credit Assignment for Full-Page Document Parsing

- **Link:** https://arxiv.org/abs/2610.21979
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** Page-to-Token Policy Optimization improves full-page document parsing by aligning reference elements and redistributing credit across spans to capture local quality differences that page-level scoring misses.
- **Abstract:** End-to-end full-page document parsing must preserve the content and structure of heterogeneous elements, yet otherwise accurate outputs can contain local errors and omissions. A single page-level advantage does not explicitly identify which elements differ in quality across sampled outputs or where their errors occur. We introduce Page-to-Token Policy Optimization (P2TPO), a structure-aligned credit-assignment framework that operates on full-page policy trajectories. Reference-element alignment first associates block-level quality contrasts with generated spans. Unified Anchor Pricing (UAP) i…
- **Upvotes:** 7

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: P2TPO: Structure-Aligned Page-to-Token Credit Assignment for Full-Page Document Parsing
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.21979


### Read, Parse, Describe: Unified Document Parsing with Visual Element Description Generation

- **Link:** https://arxiv.org/abs/2610.20335
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** A unified dataset and a plug-and-play spatial enhancer are proposed for jointly parsing documents and describing visual elements, showing that current systems still struggle to recover reading order and visual semantics together.
- **Abstract:** Document understanding systems are typically evaluated as separate components via layout analysis, optical text recognition, reading-order prediction, and image captioning. This separation leaves scientific figures, captions, and visual semantics weakly connected, and fails to measure whether a model can produce a single page-level parse that is both structurally faithful and semantically accessible. We introduce Read-Parse-Describe, a unified dataset for document parsing with visual element description generation. Given a page image, models are required to output an ordered list of layout el…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Read, Parse, Describe: Unified Document Parsing with Visual Element Description Generation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.20335


### KoViDoRe: A Benchmark for Korean Visual Document Retrieval

- **Link:** https://arxiv.org/abs/2608.20840
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** KoViDoRe is a Korean visual document retrieval benchmark with multi-page evidence aggregation, revealing current model limitations and providing a companion training dataset.
- **Abstract:** Recent advances in multimodal retrieval have improved the ability to retrieve information from visually rich documents such as PDFs and reports. However, existing benchmarks remain largely centered on English and provide limited coverage of Korean visual documents with complex structures. Furthermore, most existing Korean resources primarily evaluate single-page retrieval, failing to capture realistic scenarios that require evidence aggregation across multiple pages. To address these gaps, we introduce KoViDoRe, a benchmark for Korean visual document retrieval. The dataset is constructed from…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: KoViDoRe: A Benchmark for Korean Visual Document Retrieval
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2608.20840


### Xiaomi-OCR-0 Technical Report

- **Link:** https://arxiv.org/abs/2609.36136
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Gist (HF ai_summary):** Xiaomi-OCR-0 is a compact vision-language model that unifies document parsing and OCR understanding through automated data synthesis, progressive training with text anchoring and reinforcement learning, and achieves state-of-the-art results on multiple benchmarks.
- **Abstract:** Compact OCR-specific vision-language models achieve strong document parsing performance, but often rely on costly supervision and focus primarily on visual-text reconstruction. We introduce Xiaomi-OCR-0, a unified 0.8B model for document parsing and OCR-centric understanding. We build an approximately 170M-sample OCR-centric corpus using an automated data engine that combines expert consensus, render-based verification, and targeted synthesis. Starting from Qwen3.5-0.8B, our progressive training recipe combines Q-Mask-based text anchoring, continued pretraining, and mixed-task reinforcement l…
- **Upvotes:** 14

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Xiaomi-OCR-0 Technical Report
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.36136


### Unlimited OCR Works 2

- **Link:** https://arxiv.org/abs/2610.39308
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-document-parsing · **triage:** keep
- **Theme (proposed):** Vision, docs & perception _(kw)_
- **Abstract:** Unlimited OCR ushers the era of long-horizon parsing, substantially mitigating the growth of working memory as document lengthens. However, as document length scales to hundreds of pages, the visual context grows substantially, sharply increasing the computational cost of each decoding step and limiting the scalability of ultra-long document parsing. Inspired by human book transcription via localized focus without re-scanning preceding pages, we introduce Unlimited OCR 2, a document parsing model that looks only at what it transcribes. Building on Unlimited OCR, we upgrade all the decoder att…
- **Upvotes:** 2

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Unlimited OCR Works 2
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.39308

