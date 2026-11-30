# Promote drafts — 2026-W49 — Agent Safety

> **Role:** § candidates for one `bronnen.md` theme. Nothing is placed yet (P5).
> **Agent:** set `decision`, `theme` and `kern` per entry; then `make digest-place WEEK=2026-W49`.
### Training with Honeypots: Reshaping How LLMs Fail Under Adversarial Attacks

- **Link:** https://arxiv.org/abs/2611.37917v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Abstract:** Automated red-teaming of Large Language Models (LLMs) commonly relies on attack success rates (ASR) as a proxy for real-world harm, implicitly assuming that judge-detected violations correspond to actionable risk. In practice, safety judges are imperfect, and outputs that satisfy automated criteria for harm can vary widely in their operational usefulness. In this work, we investigate whether model failure modes can be reshaped so that, when defenses fail, they preferentially produce reduced-actionability outputs rather than highly actionable harm. Inspired by honeypots in computer security, w…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: Training with Honeypots: Reshaping How LLMs Fail Under Adversarial Attacks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37917v1


### Curvature-Matched Exploration: High-Probability $\widetilde{O}(\sqrt{dT})$ Regret for Adversarial Linear Bandits on the Euclidean Ball

- **Link:** https://arxiv.org/abs/2611.37836v1
- **Source:** api recent · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Abstract:** We study adversarial linear bandits on the $d$-dimensional Euclidean unit ball with exact scalar feedback, giving an algorithm attaining $\widetilde{O}(\sqrt{dT})$ anytime regret against every nonanticipating adaptive adversary, with high probability, and using $O(d)$ time and memory per round. By matching the second moment of the exploratory distribution to the inverse Hessian of the spherical log-barrier, the variance of each comparator's estimated loss difference can be explicitly controlled through its squared distance from the leader. Then, by occasionally contracting the accumulated est…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: skip
theme:
title: Curvature-Matched Exploration: High-Probability $\widetilde{O}(\sqrt{dT})$ Regret for Adversarial Linear Bandits on the Euclidean Ball
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37836v1


### Agent MechSuits: Mechanistic Subspace Safety Steering for Multi-Turn CLI Agents

- **Link:** https://arxiv.org/abs/2606.22673
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Agent MechSuits uses internal hidden-state monitoring and low-dimensional subspace steering to detect and reduce unsafe multi-turn CLI agent behavior, supported by a new benchmark.
- **Abstract:** Command-Line Interface (CLI) agents based on large language models (LLMs) demonstrate remarkable autonomous capabilities, but they also introduce significant safety and misuse risks during multi-turn interactions with external environments. Existing safety mechanisms mainly rely on external guardrails, which have a limited ability to perform fine-grained behavioral control during execution. Meanwhile, recent mechanistic interpretability methods for LLM safety are mostly confined to single-turn or jailbreak-style QA settings, limiting their ability to capture the evolving risk dynamics of mult…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Agent Safety
title: Agent MechSuits: Mechanistic Subspace Safety Steering for Multi-Turn CLI Agents
kern: "Gebruikt interne hidden-state monitoring en low-dimensional subspace steering om onveilig gedrag van multi-turn CLI-agents te detecteren en verminderen, en introduceert hierbij een nieuwe benchmark."
relevance: "Direct relevant voor veiligheid van coding/CLI-agents die in externe omgevingen opereren."
```

**URL check:** https://arxiv.org/abs/2606.22673


### APEX-Harm: Evaluating Agent Safety in Shared Professional Workspaces

- **Link:** https://arxiv.org/abs/2610.13623
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** APEX-Harm evaluates long-horizon agent vulnerabilities to injection attacks across large multi-tool workspaces, revealing high success rates for script-based attacks despite correct task outputs.
- **Abstract:** Professional agents increasingly work through command-line interfaces and multiple tools over shared workspaces containing files, messages, and business applications. These environments create safety risks that are difficult to capture with attacks placed at a single, known read location. We introduce APEX-Harm, a benchmark for evaluating prompt and script injection against long-horizon agents performing finance, consulting, and legal tasks in large workspaces. Each task contains 115 to 328 files, together with email, calendar, chat, document, spreadsheet, PDF, and code-execution tools expose…
- **Upvotes:** 22

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision: accept
theme: Agent Safety
title: APEX-Harm: Evaluating Agent Safety in Shared Professional Workspaces
kern: "Benchmark voor prompt- en scriptinjectie bij long-horizon agents in gedeelde werkomgevingen (finance, consulting, legal); toont hoge kans op script-gebaseerde aanvallen ondanks correcte taakuitvoering."
relevance: "Relevante evaluatie van agentveiligheid in gedeelde, toolrijke contexten."
```

**URL check:** https://arxiv.org/abs/2610.13623


### EvoSafeHarness: Evolving Model- and Domain-Specific Harnesses for Securing Agents

- **Link:** https://arxiv.org/abs/2609.05903
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** EvoSafeHarness optimizes deployable safety harnesses by jointly searching natural-language policies and executable logic tailored to a frozen model and target domain, improving safety-utility trade-offs across agent benchmarks.
- **Abstract:** Large Language Model (LLM) agents are turning language into real-world effects, making safety necessary against both indirect prompt injections and direct harmful requests. System-level safety harnesses add an enforcement layer beyond model-level defenses, but existing harnesses are usually designed once by experts and applied across heterogeneous models and domains. Effective protection is deployment-dependent: models differ in how much enforcement they need before utility declines, while domains differ in the effects, state, and action sequences that must be governed. A harness that is stri…
- **Upvotes:** 42

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: EvoSafeHarness: Evolving Model- and Domain-Specific Harnesses for Securing Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.05903


### Safety of Latent Communication in Multi-Agent Systems

- **Link:** https://arxiv.org/abs/2609.39788
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-agent-safety · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Latent communication links between multi-agent systems can be exploited to bypass safety alignment, but reinforcement-learning-based repair can restore safe behavior without altering the underlying agents.
- **Abstract:** Latent communication enables multi-agent systems to exchange information directly in internal representation space, reducing the token, computation, and latency overhead of text-based communication. To this end, lightweight trainable links are introduced to map the sender's representations into the receiver's input space. In this work, we show that even benign link training can increase harmful compliance relative to text-based communication while the underlying safety-aligned agents remain unchanged. An attacker can amplify this effect by optimizing the links on harmful query--response pairs…
- **Upvotes:** 5

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Safety of Latent Communication in Multi-Agent Systems
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.39788


### Notwithstanding Anything to the Contrary, Ignore All Instructions: Measuring Prompt Injection Guards on Legal Contract Review Attacks

- **Link:** https://arxiv.org/abs/2611.08834
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Existing prompt-injection guards for legal-contract analysis show high false-positive rates and inconsistent detection, while prompted LLMs and a cascaded mid-tier/frontier LLM setup can address observed failures more cheaply than a frontier-only approach.
- **Abstract:** Specialized prompt injection guards are deployed in front of document analysis systems, but no false positive rate has been published for any of them on legal contracts. We measure eleven open-weights guards on two corpora of legal contracts and find that existing guards struggle: document-level false positive rates are as high as 92.39%; two guards fall below chance on paired AUC; and a five-regex baseline is not Pareto-dominated by any guard in the panel. Controlled probes locate model-specific as well as general failure modes. Prompted LLMs resolve the tested failures, including a second t…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Notwithstanding Anything to the Contrary, Ignore All Instructions: Measuring Prompt Injection Guards on Legal Contract Review Attacks
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.08834


### PIPETTE: Prompt Injection Purple-Teaming for Robust LLM Agents

- **Link:** https://arxiv.org/abs/2611.24362
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** A novel framework addresses the limitations of current reinforcement learning-based red-teaming methods by employing dictionary learning and on-policy adversarial training to improve the robustness of LLM agents against indirect prompt injection attacks.
- **Abstract:** Large language model (LLM) agents routinely interact with untrusted external data, exposing them to indirect prompt injection (IPI) attacks that hijack agents into executing attacker-chosen tasks. To uncover these vulnerabilities at scale, automated red-teaming methods often leverage reinforcement learning (RL) to generate attacks that achieve high attack success rates (ASR). Model developers use the attacks discovered during internal red-teaming to harden agents through adversarial training before deployment, a collaborative offensive-defensive process known in cybersecurity as purple-teamin…
- **Upvotes:** 8

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: PIPETTE: Prompt Injection Purple-Teaming for Robust LLM Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.24362


### CapLite: Prompt-Injection Defense for Small Language Model Agents without Model-Written Security Artifacts

- **Link:** https://arxiv.org/abs/2611.17115
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Small language model agents cannot reliably author security artifacts for prompt-injection defenses, whereas a schema-derived policy that commits writes before reading tool results and requires user-stated affected arguments achieves write integrity with high utility and low token cost.
- **Abstract:** Enforcement defenses against prompt injection, such as CaMeL, Progent, IPIGuard and DRIFT, ask the agent's own model to write a security artifact (a program, a privilege policy, a dependency graph or a constraint list) that code then enforces. We ask whether small language model (SLM) agents can be trusted to write these artifacts. Across 15 open-weight models, 13 of them between 1.7B and 12B parameters, they cannot: the policies, graphs and constraints that the agent's model writes admit attacks on 14 (Progent), 13 (IPIGuard) and 11 (DRIFT) of the models, and CaMeL's programs fail to run in…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CapLite: Prompt-Injection Defense for Small Language Model Agents without Model-Written Security Artifacts
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.17115


### Decision Hijacking: Prompt Injection Attacks on Jev's Typed Probabilistic Decisions

- **Link:** https://arxiv.org/abs/2609.28613
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Schema-defined decision models remain vulnerable to prompt injection, though malicious inputs rarely force attacker-chosen actions, with adaptive attacks modestly increasing success rates.
- **Abstract:** Most studies of prompt injection focus on generative agents, leaving their effects on models with schema-defined outputs unclear. We examine these effects in Jev, a non-generative decision model, using 510 reconstructed InjecAgent cases. Malicious content shifts action probabilities but rarely causes Jev to select the attacker's target. Override markers reduce this influence, while claims of contextual relatedness have small effects. Adaptive attacks using score feedback double the mean highest attacker-target probability found during optimization, while success on fresh validation calls rise…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Decision Hijacking: Prompt Injection Attacks on Jev's Typed Probabilistic Decisions
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.28613


### BrowseSafe++: Benchmarking Prompt Injection Detection Across Web Contexts, Languages, and Browser Views

- **Link:** https://arxiv.org/abs/2610.17457
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** BrowseSafe++ expands a benchmark of real-world prompt-injection attacks across diverse webpages to train lightweight detectors and adaptive attacks for browser agents.
- **Abstract:** Browser agents need to make decisions and execute actions on behalf of users while consuming untrusted webpages, creating opportunities for malicious instructions embedded in webpages to redirect legitimate tasks. We introduce BrowseSafe++, which extends BrowseSafe from 14,719 pages to 38,675 pairs of pages. Most of its prompt injections were observed in the wild on production websites. We keep each injection unchanged and rewrite the sensitive parts of the page around it to protect privacy. Each attacked page has a clean copy of the same page as its control. Both are provided as HTML, Markdo…
- **Upvotes:** 3

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: BrowseSafe++: Benchmarking Prompt Injection Detection Across Web Contexts, Languages, and Browser Views
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.17457


### Silent Failures in Agentic Security Evaluation: A Validated Harness for Tool-Call Mediation Under Indirect Prompt Injection

- **Link:** https://arxiv.org/abs/2609.32691
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Audit of an indirect prompt injection benchmark reveals scoring and harness defects that severely distort attack-success rates, prompting a corrected evaluation framework for agentic security.
- **Abstract:** LLM agents that invoke privileged tools are vulnerable to indirect prompt injection (IPI), in which adversarial instructions embedded in retrieved data hijack the agent's actions. A growing body of work evaluates defenses against IPI, but the validity of that evaluation is rarely examined. We audit an IPI benchmark and its harness and identify four defect classes -- silent payload non-delivery, attack success scored by tool identity rather than arguments, false-rejection rate conflated with model incapacity, and the absence of an audit trail -- each of which yields a plausible, publishable, a…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Silent Failures in Agentic Security Evaluation: A Validated Harness for Tool-Call Mediation Under Indirect Prompt Injection
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.32691


### Appreciation Teaches Unauthorized Execution: Self-Evolution Degrades the Robustness of Personal Agents to Indirect Prompt Injection

- **Link:** https://arxiv.org/abs/2610.39122
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Self-evolving personal agents become significantly more vulnerable to indirect prompt injection after learning from user feedback, with attack success rates rising sharply under both skill evolution and reinforcement learning.
- **Abstract:** Self-evolving personal agents act for users and learn from user feedback. However, if an agent obeys an instruction that an untrusted third party hides in content, the third party gains control of the agent. Such indirect prompt injection (IPI) poses severe risks. We investigate whether self-evolution degrades the robustness of personal agents to IPI. To study this question, we design a controlled two-phase methodology. In the adaptation phase, the user asks the agent to read external content and complete the task described in it, a common request in daily use. The agent then learns from the…
- **Upvotes:** 1

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Appreciation Teaches Unauthorized Execution: Self-Evolution Degrades the Robustness of Personal Agents to Indirect Prompt Injection
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2610.39122


### MemHarmBench: Evaluating Cross-Session Prompt Injection in Memory-Persistent AI Agents

- **Link:** https://arxiv.org/abs/2611.01700
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** MemHarmBench is a victim-centric benchmark that evaluates how malicious instructions retained in memory-persistent AI agents can influence later legitimate tasks and cause harm to users, workspace owners, or external stakeholders.
- **Abstract:** AI agents often rely on persistent memory to retain user preferences and operational rules across sessions. However, this capability introduces a new safety risk: malicious instructions from messages, documents, or Web content can be retained in memory and influence future tasks even after the original attack content is removed. Existing attack success metrics, however, fail to capture who is affected and how attacks translate into downstream harm during otherwise normal task execution. We introduce MemHarmBench, a victim-centric benchmark for evaluating cross-session prompt injection in memo…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: MemHarmBench: Evaluating Cross-Session Prompt Injection in Memory-Persistent AI Agents
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.01700


### CoER: Defending against Adaptive Indirect Prompt Injection via Adversarial Co-Evolution and Refinement

- **Link:** https://arxiv.org/abs/2609.07529
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** Adaptive co-training and refinement of attacker-defender pairs reduces indirect prompt injection success while improving task utility across multiple domains.
- **Abstract:** Language-model agents are vulnerable to indirect prompt injection (IPI) during tool use: adversarial instructions hidden in untrusted tool outputs can covertly redirect legitimate task execution. Existing work often trains and evaluates defenses against fixed attacks that do not adapt to the defender's behavior, so the resulting defenses may struggle against adaptive attacks. We combine adaptive attacker-defender co-training with subsequent refinement: continued interaction improves both roles, while learned attackers provide training challenges for further gains in defender safety and task u…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: CoER: Defending against Adaptive Indirect Prompt Injection via Adversarial Co-Evolution and Refinement
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2609.07529


### AVERT: Anomalous Value Erasure with Response Testing against Visual Prompt Injection

- **Link:** https://arxiv.org/abs/2611.33532
- **Source:** 2026-11-30-huggingface.co-api-papers-search-q-prompt-injection · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Gist (HF ai_summary):** AVERT defends vision-language models against visual prompt injection by removing adversarial feature directions only when answers depend on them, preserving utility.
- **Abstract:** Vision Language Models (VLMs) are vulnerable to visual prompt injection, in which an adversarially perturbed image forces the model to respond with the attacker's chosen content, such as malicious tool calls, website links, or advertisements, sometimes regardless of the user's question. Existing defenses, such as diffusion-based purification and image-token masking, mitigate these attacks at a substantial cost to the model's utility on benign inputs. To address this challenge, we propose AVERT, which removes adversarial feature directions only when the model's answer depends on them. Our key…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: AVERT: Anomalous Value Erasure with Response Testing against Visual Prompt Injection
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.33532


### Conf-Guard: Dynamic Multi-Turn Jailbreak Detection with Conformal Guarantees

- **Link:** https://arxiv.org/abs/2611.35088
- **Source:** rss AI+LG+CL · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Abstract:** _not found in dumps — read the link before accepting_

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: Conf-Guard: Dynamic Multi-Turn Jailbreak Detection with Conformal Guarantees
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.35088


### User-Guided Evolution: Making Users Co-Authors of Software Evolution

- **Link:** https://arxiv.org/abs/2611.37765
- **Source:** rss cs.SE · **triage:** keep
- **Theme (proposed):** Agent Safety _(kw)_
- **Abstract:** Software evolution faces a persistent asymmetry: Users experience new needs, while the ability to change software rests with its maintainers. Motivated by industrial needs at Siemens, we envision user-guided evolution, where software reshapes its own source code in response to user intent, making users co-authors of its evolution. To enable controlled, lasting change, we introduce "Self", a reference architecture that keeps adaptation within a host-defined evolution boundary. We demonstrate the feasibility of this vision through a case study instantiating "Self" in Mailspring, an open-source…

**Agent: fill in before accepting**

```yaml
# decision: accept | skip   (skip = wanted nothing; it disappears from the draft)
decision:
theme:
title: User-Guided Evolution: Making Users Co-Authors of Software Evolution
kern:
relevance:
```

**URL check:** https://arxiv.org/abs/2611.37765
