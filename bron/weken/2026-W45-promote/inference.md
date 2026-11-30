# Promote drafts — 2026-W45 — Inference

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W45`.
### LoopVQ: Sub 1-bit KV Cache Quantization for Looped Transformers

- **Link:** https://arxiv.org/abs/2611.05304
- **Source:** HF day · **triage:** keep
- **Theme (proposed):** Inference _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Inference
title: LoopVQ: Sub 1-bit KV Cache Quantization for Looped Transformers
kern: LoopVQ kwantiseert de KV-cache van looped transformers naar minder dan 1 bit per component. Zo daalt het geheugenverbruik van de cache tijdens inferentie bij herhaalde verwerkingsstappen. Dit is gericht op verwerkingsmodellen met een herhaalde, lange context.
relevance: Relevant voor geheugen- en kostoptimalisatie van inferentie met lange of herhaalde context, passend bij LLM-inferentie in het project.
```

**URL check:** https://arxiv.org/abs/2611.05304


### FreeToken: Efficient Edge-Native MoE Serving with Bandwidth-Adaptive Execution

- **Link:** https://arxiv.org/abs/2608.16157
- **Source:** HF trending · **triage:** keep
- **Theme (proposed):** Inference _(kw)_
- **Gist (HF ai_summary):** FreeToken is an edge-native Mixture-of-Experts serving system that dynamically maps computation and model state onto heterogeneous local hardware to run large open-weight models on personal machines.
- **Abstract:** Frontier open-weight models are increasingly available, but serving them still largely assumes datacenter infrastructure. We present FreeToken, an edge-native MoE serving system that treats a personal machine not as a small GPU, but as a unified, elastic inference platform. FreeToken co-designs the full serving stack, including model layout and loading, expert residency, CPU--GPU execution, agentic state reuse, and runtime memory management, around two realities of local AI: agent workloads continuously change their execution pattern, and edge hardware exposes heterogeneous resources whose ba…
- **Upvotes:** 110

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Inference
title: FreeToken: Efficient Edge-Native MoE Serving with Bandwidth-Adaptive Execution
kern: FreeToken is een edge-native MoE-serving-systeem dat laadplanning en expert-residentie dynamisch uitspreidt over CPU en GPU van een lokale machine. Het is afgestemd op veranderlijke agent-workloads en heterogene bandbreedte. Zo draaien grote open-weight-modellen lokaal op persoonlijke machines.
relevance: Direct relevant voor efficiënte lokale inferentie en agent-workloads, bruikbaar voor tooling en kostoptimalisatie in het project.
```

**URL check:** https://arxiv.org/abs/2608.16157
