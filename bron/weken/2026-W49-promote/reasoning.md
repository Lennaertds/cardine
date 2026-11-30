# Promote drafts — 2026-W49 — Reasoning

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Rectifying Latent Dynamics inside Looped Transformers

- **Link:** https://arxiv.org/abs/2611.37814v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Reasoning _(kw)_
- **Abstract:** Looped transformers iteratively refine token representations in the hidden space, providing a promising way for latent reasoning. However, the test-time scaling of looped transformers is limited by the overthinking issue: the performance first peaks and then drops with the growth of loop iterations. We analyse the latent dynamics and identify two potential causes for this phenomenon: 1) an excessively large update in the first loop directly leads tokens into the wrong space; 2) the persistent and stochastic late-stage drift pushes the tokens from right to wrong. To address these issues, we pr…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Rectifying Latent Dynamics inside Looped Transformers
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37814v1


### GUI-JEV: Grounded Action Selection for Fast GUI Automation

- **Link:** https://arxiv.org/abs/2611.35786
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Reasoning _(kw)_
- **Gist (HF ai_summary):** A GUI agent framework predicts executable action blocks directly from screenshots using grounded visual pointing and specialized prediction heads, improving benchmark accuracy and step latency for everyday interface tasks.
- **Abstract:** Everyday type-free workflows, such as organizing files and adjusting settings, require interface understanding, progress tracking, and constraint-aware decisions. Strong GUI agents often rely on explicit reasoning for these decisions, adding decoding latency at each interaction. Yet type-free GUI execution uses fixed operation types and structured parameters. GUI-JEV turns this structured interface into single-pass grounded control, predicting executable action blocks without generating explicit reasoning traces. A shared visual pointer with within-patch offset refinement grounds targets dire…
- **Upvotes:** 10

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: GUI-JEV: Grounded Action Selection for Fast GUI Automation
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35786


### RT-J: Large-Scale Pretraining of Relational Transformers for Context-Efficient Predictions

- **Link:** https://arxiv.org/abs/2610.17867
- **Source:** HF q:context · **triage:** keep
- **Theme (proposed):** Reasoning _(kw)_
- **Gist (HF ai_summary):** RT-J is a compact relational foundation model that achieves accurate predictions with minimal in-context examples by pretraining on a large database collection with long-context random-walk retrieval and test-time scaling.
- **Abstract:** Foundation models for tables and relational databases are increasingly used for predictive tasks across various scientific and industrial domains. However, adapting existing models to unseen datasets requires tens of thousands of examples. Here we introduce RT-J, an 85M-parameter relational foundation model (RFM) that makes accurate predictions even with hundreds of in-context examples or fewer. To achieve this, we first assemble the Join, a large collection of 639 web-crawled databases with 6,023 LLM-generated forecasting tasks. We pretrain with long contexts of up to 8,192 database cells, u…
- **Upvotes:** 14

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: RT-J: Large-Scale Pretraining of Relational Transformers for Context-Efficient Predictions
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.17867

