# Promote drafts — 2026-W46 — Context Engineering

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W46`.
### GRAC: Graph-Based Retrieval-Augmented Captioning for Surgical Scene Description

- **Link:** https://arxiv.org/abs/2611.09866v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: GRAC: Graph-Based Retrieval-Augmented Captioning for Surgical Scene Description
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.09866v1


### Compaction, decay and reinforcement in a two-tier conversational memory: a paired evaluation against retrieval-augmented generation

- **Link:** https://arxiv.org/abs/2611.09807v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Compaction, decay and reinforcement in a two-tier conversational memory: a paired evaluation against retrieval-augmented generation
kern: "Onderzoekt hoe conversatieherinnering over twee lagen comprimeert, vervalt en wordt versterkt, en vergelijkt dit paarsgewijs met retrieval-augmented generation. Rapporteert hoe beide aanpakken relevante gesprekscontext bewaren en opnieuw gebruiken."
relevance: "Relevant voor hoe context wordt samengeperst en opgeroepen in agenten versus opgehaald via RAG."
```

**URL check:** https://arxiv.org/abs/2611.09807v1


### Assessing the Impact of Retrieval-Augmented Generation on Algorithmic Problem-Solving

- **Link:** https://arxiv.org/abs/2611.09791v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Assessing the Impact of Retrieval-Augmented Generation on Algorithmic Problem-Solving
kern: "Evalueert de impact van retrieval-augmented generation op algoritmisch probleemoplossen, waarbij opgehaalde kennis wordt toegevoegd aan programmeeropgaven. Geeft inzicht in wanneer RAG de oplossingskwaliteit van codeertaaks verbetert of hindert."
relevance: "Levert bewijs voor wanneer retrieval-context codingsagenten helpt, direct relevant voor RAG en codebase-indexering."
```

**URL check:** https://arxiv.org/abs/2611.09791v1


### Are These Programmers Ripe Enough to Eat? Evaluating How LLMs Handle Lexical Knowledge Conflicts in Translation

- **Link:** https://arxiv.org/abs/2611.09785v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Are These Programmers Ripe Enough to Eat? Evaluating How LLMs Handle Lexical Knowledge Conflicts in Translation
kern: "Evalueert hoe LLM's met lexicale kennisdrempels omgaan bij vertaling, waar conflicterende betekenissen uit geheugen en context moeten worden gewogen. Toetst waar geparameterde kennis botst met de gegeven context."
relevance: "Verduidelijkt wanneer opgehaalde versus geparameterde kennis botsen, relevant voor lexicale zoek en contextinjectie."
```

**URL check:** https://arxiv.org/abs/2611.09785v1


### Signed but Steerable: Measuring and Closing the Text-Vector Integrity Gap in Offline Retrieval-Augmented Generation

- **Link:** https://arxiv.org/abs/2611.06498
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Signed but Steerable: Measuring and Closing the Text-Vector Integrity Gap in Offline Retrieval-Augmented Generation
kern: "Meet en sluit de kloof tussen opgeslagen tekst en zijn vectorrepresentatie in offline RAG-pijplijnen. Biedt een stuurbaar mechanisme om de tekst-vectorintegriteit te herstellen."
relevance: "Direct relevant voor het betrouwbaar combineren van lexicale en semantische zoekresultaten in indexering."
```

**URL check:** https://arxiv.org/abs/2611.06498


### Reducing Representational Interference in Retrieval Embeddings with Trainable Prefix Tokens

- **Link:** https://arxiv.org/abs/2611.07298
- **Source:** HF daily · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: Reducing Representational Interference in Retrieval Embeddings with Trainable Prefix Tokens
kern: "Stelt trainbare prefixtokens voor die representatieve interferentie in retrieval-embeddings verminderen. Daardoor worden embeddings beter gescheiden en stabieler voor zoekdoeleinden."
relevance: "Verbetert embeddingkwaliteit voor semantische codezoek en RAG in het project."
```

**URL check:** https://arxiv.org/abs/2611.07298


### SQLite is Enough. Lexical, Semantic, and Hybrid Search with scrydb

- **Link:** https://arxiv.org/abs/2608.24060
- **Source:** HF q:index · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** This work introduces scrydb, a Python library that enables lexical, semantic, and hybrid search within SQLite. For lexical search, scrydb leverages SQLite's full-text search extension FTS5. Semantic search builds on sqlite-vec, a SQLite extension for vector search. Furthermore, the library allows users to rerank and fuse retrieval results to combine both lexical and semantic approaches, providing a lightweight solution for downstream tasks in information retrieval (IR) or agentic search. We evaluate scrydb on various IR benchmark datasets and demonstrate its effectiveness in text retrieval ba…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: SQLite is Enough. Lexical, Semantic, and Hybrid Search with scrydb
kern: "Introduceert scrydb, een Pythonbibliotheek die lexicaal, semantisch en hybride zoeken binnen SQLite combineert met FTS5 en sqlite-vec, inclusief rerank en fusie. Evalueert de lichtgewicht aanpak op IR-benchmarks."
relevance: "Levert een lichtgewicht referentie voor hybride lexicale/semantische zoekindexen, relevant voor codebase-indexering."
```

**URL check:** https://arxiv.org/abs/2608.24060


### MUSE: A Theory-Harnessed Story Engine for Vibe Narrativizing

- **Link:** https://arxiv.org/abs/2609.15188
- **Source:** HF q:context · **triage:** keep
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


### Embedding Consistent Recurrent Neural Networks in Finite Element Simulations for Path-Dependent Damage Prediction

- **Link:** https://arxiv.org/abs/2611.08494
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: Embedding Consistent Recurrent Neural Networks in Finite Element Simulations for Path-Dependent Damage Prediction
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.08494


### FERN: Cross-Benchmark Table Retrieval for Text-to-SQL with Frozen Retrievers and Learned Ranking

- **Link:** https://arxiv.org/abs/2611.14477v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Context Engineering _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Context Engineering
title: FERN: Cross-Benchmark Table Retrieval for Text-to-SQL with Frozen Retrievers and Learned Ranking
kern: "Presenteert FERN, dat tabellenretrieval voor text-to-SQL over benchmarks heen aanpakt met bevroren retrievers en een geleerde ranking. Richt zich op cross-benchmark generalisatie van tabelselectie."
relevance: "Relevant voor retrieval en ranking van gestructureerde broncontext in agent-gedreven zoek."
```

**URL check:** https://arxiv.org/abs/2611.14477v1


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
kern: "Beschrijft training van multi-vector-embeddingmodellen met bewustzijn van token pooling, zodat gebundelde tokens betere representaties opleveren. Richt op efficiëntere en effectievere embeddings voor zoek en ranking."
relevance: "Relevant voor token-/kostenoptimalisatie en queryrepresentatie in semantische codezoek."
```

**URL check:** https://huggingface.co/blog/token-pooling
