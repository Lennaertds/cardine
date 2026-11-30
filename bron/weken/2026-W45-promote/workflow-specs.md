# Promote drafts — 2026-W45 — Workflow & Specs

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W45`.
### SWE-Trail: History-Guided Trajectory Collection for Coding Agent Training

- **Link:** https://arxiv.org/abs/2611.02074
- **Source:** HF day · **triage:** keep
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

