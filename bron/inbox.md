# Inbox — nog geen vaste plek

## 2026-11-19 — Kit-profielen

Idee van Ventje: meerdere kit-"profielen" voor verschillende soorten projecten, i.p.v. één universele kit.

### Gewenste profielen

1. **App** (applicatie bouwen) — zoals huidige kit voor GymFreak, Caddie
2. **Research** (onderzoek + software) — Agent Engineering, Cardine
3. **Studie** (studieplanning bijhouden — kalender, deadlines) — nieuw
4. **Schoolwerk** (oefeningen DL/DB/Python/algo — basic scripts, Podman/Docker containers) — nieuw

### Opmerkingen

- "App" heeft geen onderverdeling nodig: projectspecifiek pas je in het project zelf aan
- Research heeft nú al modules `research`, `assignment`, `agent`
- Studie en Schoolwerk bestaan nog niet als profiel

## 2026-11-29 — Project structure research & agent personalities

Source for inspiration: [RinDig/icm-architect](https://github.com/RinDig/icm-architect.git) — een project-structuur om van te leren voor Cardine.

### Gedachten over projectstructuur

1. **Te veel folders/indexes kan erger zijn dan geen.** Een multi-folder workspace met te veel structuur verwart de agent of kost te veel tokens op basis taken.
2. **Agent personalities per laag** — een personality helpt de agent specifieke files vinden zonder te zoeken. Definieer de personality aan het begin van elke chat in de eerste prompt.
3. **Prompt templates** — copy-paste templates die je niet *hoeft* te volgen, maar zorgen dat je niks vergeet.
4. **Agent communication window** — agents appointed to different layers need a way to know what each other needs.
5. **Rules for what's NOT allowed** — AI chooses the easy way out; you need hard constraints on context (e.g., "don't touch this file", "don't refactor X").
6. **Documentation templates** — specific templates for pipelines, flows, architecture decisions. An agent that auto-generates flow diagrams from a pipeline spec.
7. **Consistent logging** — agent writes to logs consistently so nothing is forgotten.
8. **Auto-classification of important notes** — important rules/notes from chat should be classified and written to persistent storage without the user asking.

### Gewenste templates

- **Project structure templates** — multiple options with different trade-offs (factors: goals, environment, model, prompts, rules, token usage)
- **Agent personality templates** — per layer (frontend, backend, data, infra, etc.)
- **Documentation templates** — for pipelines, flows, architecture, boundaries/rules
- **First-prompt templates** — to set up the agent at the start of each session

## 2026-11-29 — Notes from icm-architect bridge discussion

### 1. Augmentation instead of automation
AI should *augment* the developer, not *automate* them away. The check-per-step pattern (icm) enforces this: every stage ends at a human check. Cardine should keep humans in the loop at decision points, not try to make fully autonomous pipelines.

### 2. Document process flows with numbered stages + visual
icm uses numbered folders (`01_`, `02_`) to encode pipeline order. Cardine could do the same in documentation: per pipeline or app component, a numbered document that doubles as a flow chart (Mermaid diagram). Visual for the developer, structure for the agent. Suggestion: `docs/architecture/pipelines/` met per pipeline een genummerd document + Mermaid flowchart.

### 3. More inline code comments, less separate docs
Put *why* explanations in code comments at function/attribute level, and link to connected code so the pipeline is traceable. Agents and developers both read code — comments are always in context, docs are not. Complement, not replace: architecture docs for the big picture, code comments for the local rationale. (Connects to P5/P6: documenteer niet wat afleidbaar is, documenteer wél wat niet afleidbaar is — het *waarom* is niet afleidbaar uit code.)

### 4. Code structure rules in project root or template
icm's invariants (one folder one job, numbering encodes order, etc.) are in SKILL.md and get copied into each workspace's AGENTS.md. Cardine should make project-structure rules explicit in the kit's AGENTS.md template or per-profile — not just in standard/skelet.md. The rules should be copyable, not just referenceable.

### 5. Better context organization: connect docs instead of one big file
`pipeline.md` with 1000+ lines is an anti-pattern. icm splits by stage: each stage has its own CONTEXT.md (200-500 tokens), linked together. Cardine should apply the same: document per topic/pipeline-stage, bind together with links, never one monolithic doc. This maps to the icm catalog/shelf pattern and keeps token usage per load predictable.

### 6. Token-efficient structure: everything above serves this
- Contracts per stage ipv. one big doc → ~500 tokens per load ipv. 2000+
- Agent personality in first prompt → no searching for relevant files
- Inline comments → no doc lookups for local rationale
- Links instead of copies → no duplicated facts clashing
- Factory/product split → no stale reference in every run

### 7. Does structure differ for agent vs human? YES.
icm's answer: the structure is the documentation — one structure serves both. Agent reads numbered folders as sequence; human reads the same folders as stages. Agent reads contracts as instructions; human reads them as specs. Cardine should aim for the same: **one structure, two readers**. Not separate agent-optimized and human-optimized layouts. The bridge table in icm-brug.md (5-layer hierarchy) shows how each layer serves both.

### 8. Explicit security and other hard rules in templates/rules
icm's invariants include guardrails ("don't over-structure", "know where ICM loses"). Cardine should have per-profile hard rules (security, data handling, never-touch paths) baked into the profile template's `RULES.md` and `AGENTS.md`, not as afterthoughts. P17 already covers this partially, but needs to be per-profile explicit (an `app` profile has different security rules than a `research` profile).

### Connections to bridge candidates (icm-brug.md)
- Points 2, 5 → short-term bridge: stage-CONTEXT.md template
- Point 6 → short-term bridge: factory/product in profielen.md
- Points 1, 3, 7 → not in bridge yet, add to medium/long term
- Point 8 → short-term bridge: explicit rules per profile