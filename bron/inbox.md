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