# Promote drafts — 2026-W49 — Inference

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Exploring the Potential of Multi-objective Optimization for Single-task Model Learning

- **Link:** https://arxiv.org/abs/2611.37884v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Inference _(kw)_
- **Abstract:** Single-task neural networks are often trained on a weighted sum of several criteria. Generative models balance reconstruction against latent regularization, self-supervised segmentation combines spatial and biological constraints, and reinforcement learning rewards aggregate several properties of one output. Even cross-entropy decomposes into class-conditional risks. The weighted sum of objectives reduces the objective-wise gradients to a single vector, so an update that minimizes the total objectives can maximize at least one of objectives. In this paper, we study when established multi-obje…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Exploring the Potential of Multi-objective Optimization for Single-task Model Learning
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37884v1


### Reconsolidatable Streaming 3D Reconstruction

- **Link:** https://arxiv.org/abs/2611.36099
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Inference _(kw)_
- **Gist (HF ai_summary):** A streaming reconstruction model can correct accumulated drift by periodically reprocessing selected keyframes with bidirectional attention and updating its KV cache, avoiding offline refinement.
- **Abstract:** In this work, we enhance LingBot-Map with a reconsolidation mechanism, yielding LingBot-Map 2.0. Underlying this design is the observation that popular streaming reconstruction systems process each frame in a single pass, which often causes errors to accumulate over time. Instead, we adopt a hierarchical strategy in which the lower layers inherit the streaming capability of LingBot-Map, while the upper layers can switch between a streaming mode and a reconsolidation mode. The two modes share identical weights and differ only in the use of causal versus bidirectional attention. As a result, re…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Reconsolidatable Streaming 3D Reconstruction
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.36099


### Letting Models Manage Their Own Context: Where We Stand

- **Link:** https://arxiv.org/abs/2611.34147
- **Source:** HF q:context · **triage:** keep
- **Theme (proposed):** Inference _(kw)_
- **Gist (HF ai_summary):** Model-driven context management through a context API improves accuracy and token efficiency over harness-triggered compaction, while reusing KV caches after edits reduces prefill compute.
- **Abstract:** Agent harnesses today manage context on the model's behalf: when the window fills, the harness triggers a compaction that summarizes the history. We study the alternative, model-driven context management, in which the model itself decides when and what to compact through a context API. We gave models control over their own context in \nooa, NVIDIA's open source agent harness, and compared the two strategies on document research and machine learning engineering across context budgets from 8K to 512K tokens. Models that use the context API effectively reach higher accuracy, often with fewer inp…
- **Upvotes:** 18

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Letting Models Manage Their Own Context: Where We Stand
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.34147

