# ICM Bridge — wat Cardine kan leren van icm-architect

> **Rol:** Transfer-analyse tussen icm-architect (Van Clief & McDermott, arXiv:2603.16021) en Cardine's standaard/kit. Wat nemen we over, wat doen we anders, wat is niet van toepassing.
> **Niet hier:** de profielen zelf ([standard/profielen.md](../standard/profielen.md)), de skeleton ([standard/skelet.md](../standard/skelet.md)), de per-file referentie ([standard/per-file.md](../standard/per-file.md)).

**Bron:** [§473 ICM: Interpretable Context Methodology](../bron/bronnen.md#§473-icm-interpretable-context-methodology)

---

## Samenvatting van icm-architect

icm-architect is een **agent skill** die ICM-workspaces bouwt: mapstructuren als agentarchitectuur. Genummerde mappen dragen volgorde, hierarchie draagt context-scoping, platte markdown-bestanden dragen status. Eén agent die de juiste bestanden op het juiste moment leest, vervangt een multi-agent framework. Een mens kan elke map openen en zien wat de status is, omdat status gewoon bestanden zijn.

Drie primitieven: **sequence** (genummerde stappen), **shelf** (gelijkvormige bestanden), **catalog** (klein routerbestand). Vijf vormen: Pipeline, Record library, Knowledge bundle, Context map, System map.

---

## Wat we direct kunnen overnemen

### 1. De vijflaagse contexthierarchie met token-budgetten

icm-architect heeft een expliciete gelaagde context met gemeten token-grenzen per laag:

| Laag | icm-bestand | Token budget | Cardine equivalent | Match |
|------|-------------|-------------|-------------------|-------|
| L0 | `AGENTS.md` | 300–800 tokens | `AGENTS.md` (35–70 lijnen ~ 400–800 tokens) | ✅ Sterk |
| L1 | root `CONTEXT.md` | 200–500 tokens | `docs/INDEX.md` + `context/CONTEXT.md` | ⚠️ Verdeeld over twee bestanden |
| L2 | stage `CONTEXT.md` | 200–500 tokens | Geen equivalent | ❌ **Missend** |
| L3 | `_shared/`, references | 500–2k tokens | `docs/` per thema | ⚠️ Grover ingedeeld |
| L4 | `output/`, artifacts | varieert | `data/`, `deliverables/` | ⚠️ Minder expliciet |

**Conclusie:** Cardine mist **L2 — een contract per werkeenheid**. De stage-contracten uit icm (Inputs/Process/Outputs/Check) zijn het grootste gemis.

### 2. Het contract-formaat (CONTEXT.md)

icm's stage-contract is een universeel patroon dat zowel mens als agent leest:

```markdown
# 02_script — turn research into a script

One job: write the script from the research output.

## Inputs
- Working (this run): `../01_research/output/research.md`
- Reference (every run): `../../_shared/voice.md`

Do NOT load: other stages' references, the whole `_shared/` folder.

## Process
1. If an input is missing or empty, stop and say which.
2. Draft to the structure in structure.md, in the tone of voice.md.

## Outputs
- `script_draft.md` -> `output/`

## Check
A person reads the draft aloud and confirms the argument order survived from research.
```

**Wat we overnemen:**
- Vaste secties: Inputs (split working/reference), Process, Outputs, Check
- Expliciete "Do NOT load" — voorkomt context rot door eager agents
- Eén check per stage — geen vaag "review"
- Commando's als step beschrijvingen (run from root, noem python)

### 3. Factory vs product

icm scheidt **factory** (stable references: voice, rules, schemas, templates — same every run) van **product** (per-run artifacts: outputs, drafts). Cardine heeft dit deels in `data/raw` vs `data/processed` vs `data/reference`, maar niet voor documentatie en code.

**Wat we overnemen:** Het onderscheid tussen "wat configureer je eenmalig" (factory) en "wat maak je elke keer" (product) expliciet maken in profielen.

### 4. De catalogus houdt geen boeken

icm's vuistregel: routing bestanden wijzen naar alles en slaan bijna niets op. Als een routing bestand groeit, absorbeert het lading — verplaats de lading naar een shelf. Cardine's `AGENTS.md` doet dit al (~35–70 lijnen, alleen routing), maar het principe staat nergens expliciet.

### 5. Elke stap eindigt bij een check

Niet "review" maar een concrete, enkelvoudige actie: "een mens leest het hardop voor", `python _tools/links.py` bevestigt dat alle links werken. Een check die geen mens is, schrijft `check.md` met `pass` of `fail: <why>`. Cardine heeft `make check` op repo-niveau, maar geen checks per werkstap.

---

## Wat we anders doen (bewust)

| Aspect | icm-architect | Cardine | Waarom anders |
|--------|---------------|---------|---------------|
| **Doel** | Kenniswerkprocessen (content, research, org-mapping) | Softwareprojecten (apps, libraries, research met code) | Cardine is een kit voor code, icm is een skill voor werkstromen |
| **Entry file** | `AGENTS.md` met routing table van ~60 lijnen | `AGENTS.md` ~35–70 lijnen + `docs/INDEX.md` | Cardine splitst agent-routing en mens-documentatie al |
| **Stage nummering** | Fysieke mappen `01_`, `02_` in de workspace | Geen — taken via `work/specs/` en BACKLOG | Cardine projecten zijn geen lineaire pipelines maar vaak parallelle features |
| **Shelf principe** | Gelijke bestanden uit één template | Per bestandstype een vast plek in de skeleton | Cardine's skeleton is vaste boom ipv. dynamische shelves |
| **Templates** | Kopie van een template bij nieuwe entry | `make spec` kopieert een spec-template | Deels hetzelfde, maar Cardine heeft geen universeel "copy template" patroon voor alle bestandstypes |
| **Scripts in workspace** | `_tools/` met links.py, viz.py, index.py, quotes.py | `scripts/` in de repo root | Zelfde idee, andere naam |

---

## Overlap met Ventje's eigen notities

Deze thema's kwamen los van icm naar boven in dezelfde ontwerpsessie. Ze overlappen met de brug-kandidaten maar vragen een eigen uitwerking.

### Augmentation, not automation

icm's check-per-step patroon dwingt *augmentatie* af: elke stage eindigt bij een menselijke check, geen enkele pipeline is volledig autonoom. Cardine moet hetzelfde principe hanteren: AI *undertakes the tedious* (Karpathy), maar de mens blijft beslissen op kritieke punten. Dit is nu impliciet in P18 (eerst afstemmen, dan bouwen) en P19 (mens is eindverantwoordelijke), maar verdient een expliciete formulering in de profielen — per profiel verschilt waar de menselijke checks zitten.

### Inline code comments voor het waarom, docs voor het geheel

Het *waarom* van een functie of attribuut hoort in een code-comment naast de code, niet in een doc ver weg. Agent en developer lezen allebei code — comments zijn altijd in context. Docs blijven voor het overzicht (architectuur, dataflow, pipeline-volgorde). Dit is P6 (documenteer wél wat niet afleidbaar is) in de praktijk: het waarom is niet afleidbaar, dus vlakbij de code opschrijven.

### Eén structuur, twee lezers

icm's stelling: de structuur *is* de documentatie. Eén mapstructuur dient zowel agent (die genummerde mappen als sequentie leest) als mens (die dezelfde mappen als fases leest). Cardine moet niet aparte agent-geoptimaliseerde en mens-geoptimaliseerde layouts maken — dat verdubbelt de onderhoudslast en laat de structuur altijd achterlopen. De 5-laagse hierarchie in deze bridge laat per laag zien hoe die beide lezers bedient.

---

## Wat niet van toepassing is

- **Restructure mode:** Cardine's bestaand-project bootstrap is anders gericht (bestaande codebase in kit-vorm gieten vs. ICM-structuur opleggen)
- **Knowledge bundle uit bronnen:** Cardine heeft `bron/` en `docs/research/` — een eigen patroon dat dichter bij de code staat
- **Context map / System map:** Organisatie-grafieken zijn niet Cardine's domein (tenzij een project het nodig heeft, dan via `docs/architecture/`)

---

## Brug-kandidaten: wat verandert er in standard/kit?

### Korte termijn (nu doen)

1. **Contract-formaat toevoegen aan `sjablonen/`** — een `stage-CONTEXT.md` template voor werkstappen met Inputs/Process/Outputs/Check secties, zoals icm's stage contract. Niet verplicht, maar beschikbaar voor projecten die gestructureerde workflows willen.
2. **Factory/product uitleg in `standard/profielen.md`** — per profiel aangeven wat "factory" (eenmalig instellen) vs "product" (per run nieuw) is. Bijv. `app`-profiel: `docs/context/`, `docs/rules/`, `docs/architecture/` zijn factory; `work/` is product.
3. **"Do NOT load" regel in `standard/per-file.md`** voor `AGENTS.md`: een sectie "Wat laadt de agent **niet** automatisch" — expliciet maken wat de agent niet moet slurpen icm. huidige "opt-in → INDEX/make help".

### Middellange termijn (volgende iteratie)

4. **Stage-contracten in kit** — een optionele module `stages/` die een pipeline-structuur aanmaakt (`01_<name>/`, `02_<name>/`) met contracten. Voor projecten die een vaste volgorde hebben (research-pipeline, data-pipeline, deployment-pipeline).
5. **Check per stap** — `make check` op repo-niveau uitbreiden met per-stap checks die een script of kleine model kan draaien. De check schrijft `pass`/`fail` naar een bestand.
6. **Template-kopie patroon** — een generiek `make new-item TYPE=<type> NAME=<name>` dat een template kopieert icm. icm's "copy, don't start blank". Nu alleen voor specs via `make spec`.

### Lange termijn (onderzoek)

7. **Agent personalities per laag** — niet in icm, maar voortbouwend op het idee dat elke laag (L0–L4) een eigen agent personality kan krijgen in de eerste prompt. Dit is Cardine-eigen onderzoek.
8. **Communicatie-window tussen laag-agents** — als elke laag een eigen agent heeft, hoe wisselen ze status uit? Via bestanden (zoals icm's `output/` en `check.md`) of via een gedeeld context-bestand?

### Niet in icm, wel in Ventje's eigen onderzoek

9. **"Augmentation instead of automation" als profiel-kenmerk** — per profiel vastleggen waar de menselijke checks zitten en wat de agent *mag* doen zonder toestemming. Dit is de praktische vertaling van P18/P19 naar profiel-specifieke regels.
10. **Inline code comments voor het waarom** — een `sjablonen/`-richtlijn voor hoe en wanneer code-comments te schrijven (waarom, niet wat). Koppel aan P6 en de per-stack uitleg in stacks.md.
11. **Eén structuur, twee lezers — vastleggen in standaard** — de skeleton (skelet.md) en per-file (per-file.md) expliciet maken voor zowel agent als mens, met een kolom "wat de agent eruit haalt" naast "wat de mens eruit haalt". Dit formaliseert het uitgangspunt uit principes.md (twee lezers, één waarheid) in de standaard zelf.

---

## Bronnen

- [§473 ICM: Interpretable Context Methodology](../bron/bronnen.md#§473-icm-interpretable-context-methodology) — het paper achter icm-architect
- [§460 Andrej Karpathy's nanochat](../bron/bronnen.md#§460-andrej-karpathys-nanochat) — lightweight codebase philosophy
- [§461 Harness-Zero](../bron/bronnen.md#§461-harness-zero-harness-distillation-via-agent-as-harness) — harness distillation
- [P29 Projectstructuur uit templates](../bron/principes.md#p29--projectstructuur-wordt-gekozen-uit-templates-niet-op-maat-gesneden) — nieuw principe over profielkeuze