---
name: acd-spec-cycle
description: Run the ACD specification cycle to produce or evolve an Agent Delivery Contract (ADC) before any implementation begins. Operates in authorship mode (new feature) or evolution mode (existing feature with approved spec).
when_to_use: Use when the human has a new feature request and wants ACD-compliant specs before implementation, when an existing .feature file needs a new scenario or behavior change, when the @constraints block is missing or incomplete, or when the human wants to surface conflicts between governing docs. Trigger phrases: "acd-spec-cycle", "spec cycle", "write the spec", "evolve the spec", "create feature spec".
allowed-tools: Bash Read Write Edit
---

# Skill: acd-spec-cycle

Run the ACD specification cycle to produce or evolve an Agent Delivery Contract (ADC) before any implementation begins. Operates in two modes: **authorship** (new feature) and **evolution** (existing feature with approved spec).

## When to use this skill

Use this skill when:
- The human has a new feature request and wants to produce ACD-compliant specs before implementation.
- An existing `.feature` file needs a new scenario, a behavior change, or a deprecation.
- The `@constraints` block is missing or incomplete.
- The human suspects conflicts between governing docs and wants the agent to surface them.

Do NOT use this skill when:
- The `.feature` file already has an approved `@constraints` block and the human only wants to start implementing — go directly to `acd-session`.

---

## Mode detection

Before starting, determine which mode applies by reading the `.feature` file (if it exists):

| Condition | Mode |
|---|---|
| No `.feature` file exists | **Authorship** |
| `.feature` file exists but `@constraints` is missing or `governed_by` is empty | **Authorship** |
| `.feature` file exists with approved `@constraints` and `governed_by` populated | **Evolution** |

Announce the detected mode to the human before proceeding:
> "I detected this is an **[Authorship / Evolution]** cycle for `<feature-file>`. [brief reason]"

---

## Context loading (mandatory, both modes)

Before any assessment or modification, load all relevant context from the Cliplin MCP. **Use a subagent if the host supports it** — the subagent queries all collections and returns only the constraints, decisions, and rules relevant to this feature. If subagents are not available, load inline.

```
1. Query 'business-and-architecture' → ADRs related to the feature domain
2. Query 'technical-decision-records' → TDRs that constrain the feature
3. Query 'features' → related or dependent features
4. Query 'uisi' → if the feature involves UI/UX
```

Context must be loaded before evaluating intent clarity, gaps, or drafting anything. Do not skip this step even if the request seems straightforward — the loaded context may resolve apparent ambiguities without requiring an interview.

---

## Authorship mode

Used when creating a feature spec from scratch.

### Step 0: Intent clarity assessment

After loading context, evaluate whether the human's request is concrete enough to proceed.

**The test**: can the agent formulate at least one Given/When/Then scenario that captures the request without making assumptions the human has not confirmed? If yes → intent is clear, proceed to Step 0.5. If no → intent is vague, go to **Step 0i: Interview cycle**.

Consider the request clear if the loaded context resolves the ambiguity. Examples:
- Request: "add authentication" — vague in isolation, but if a TDR already defines the auth mechanism (e.g. OAuth + JWT), the scope becomes clear → proceed
- Request: "improve the user experience" — context cannot resolve this; no observable behavior can be inferred → interview required

If intent is clear, announce:
> "Intent is clear. Proceeding to context gap assessment."

If intent is vague, announce:
> "The request needs more definition before I can draft scenarios. Starting an interview — I'll ask a few focused questions."

### Step 0i: Interview cycle (only if intent is vague)

Three phases. Keep it short — the goal is the minimum information needed to write a confirmed intent statement, not a full requirements session.

**Phase 1 — Framing**

Restate what the agent understood from the request and ask one open question:

```
I understood you want to: <agent's interpretation of the request>
Based on the loaded context, I can see: <relevant existing decisions, related features, constraints>

To write a concrete spec, I need to understand:
  What is the specific observable outcome when this feature works correctly?
  (Describe what a user would see, receive, or be able to do that they cannot do today)
```

Wait for the human's answer before proceeding.

**Phase 2 — Deep-dive**

Based on the human's answer and the loaded context, identify the gaps that remain. Ask a maximum of 4 focused questions derived from what the context does not resolve. Do not ask about things the context already answers.

Derive questions from the feature's actual needs. Examples of high-signal question areas:
- Who is the actor and what triggers the behavior?
- What are the failure modes and what should the system do when they occur?
- Are there boundaries or limits (volume, time, size, roles) that define the edges of this behavior?
- What is explicitly out of scope for this feature?

Format:
```
A few questions to complete the picture:
1. <question>
2. <question>
3. <question (optional)>
4. <question (optional)>
```

Wait for the human's answers before proceeding.

**Phase 3 — Synthesis and confirmation**

Synthesize the conversation into an intent statement and a first tentative scenario:

```
Based on our conversation, here is the intent:

Feature: <Feature Name>
  <2-3 sentence description of what this feature does, why, and for whom>

First scenario (tentative):
  Scenario: <scenario name>
    Given <precondition>
    When <action>
    Then <observable outcome>

Does this capture what you need? Confirm or correct before I proceed.
```

Wait for explicit human confirmation or correction. Iterate within this phase if the human adjusts the intent. Do not proceed to Step 0.5 until the intent statement is confirmed.

The confirmed `Feature: <description>` block is human-owned from this point forward. The agent does not rewrite it in subsequent steps.

### Step 0.5: Context gap assessment

With a clear intent (either from the start or from the interview), assess whether foundational technical decisions exist to govern implementation.

These are gaps at the project level — not in the feature itself — that would leave `governed_by` empty or incomplete if not resolved first.

Reason from the confirmed intent:

1. Ask: *"What technical decisions must already exist for an agent to implement this feature correctly and consistently?"*
2. For each required decision, check whether a TDR or ADR covering it exists in the context store.
3. If a required decision is undocumented, flag it as a `[CONTEXT-GAP]`.

The set of gaps is derived from the feature — not from a predefined taxonomy.

If any `[CONTEXT-GAP]` is found, do NOT proceed to Step 1. Instead, go to **Step 0.6**.

If no context gaps are found, proceed to Step 1.

### Step 0.6: Resolve foundational context gaps (only if gaps found in Step 0.5)

For each `[CONTEXT-GAP]` detected, derive the questions from what the feature actually needs — not from a template.

**Format for each gap:**

```
[CONTEXT-GAP] <short label derived from the feature need>: <what decision is missing and why it blocks this feature>

To implement this feature, the following needs to be decided and documented:
  - <question derived from the feature requirement>
  - ...

Suggested default: <recommendation based on the feature domain, project signals, and existing context>
```

**After the human answers each gap:**

1. The agent drafts the corresponding ADR or TDR (marked `[AGENT PROPOSAL — awaiting human approval]`).
2. The human approves or modifies.
3. The agent writes the file to the appropriate path (`docs/adrs/` or `docs/tdrs/`).
4. Ask the human: *"Do you want to reindex this file now with `cliplin reindex <path>`?"*
5. Once reindexed, reload context from the MCP before continuing.

Only after all `[CONTEXT-GAP]` items are resolved and their documents exist in the repo may the cycle continue to Step 1.

### Step 1: Human drafts (or requests a draft)

If the interview cycle ran, the confirmed intent statement is already the `Feature:` block. The agent proceeds to draft scenarios only — it does not re-propose the feature description.

If no interview ran, the human either:
- **Provides a draft** of the scenarios or intent. The agent receives it as input.
- **Requests a draft**: The agent proposes scenarios based on the confirmed intent. Mark every agent-proposed element clearly: `[AGENT PROPOSAL — awaiting human approval]`.

**The `Feature: <description>` block is human-owned.** The agent never rewrites or replaces it, only proposes scenario content beneath it.

### Step 2: Agent critiques

The agent systematically reviews the draft against the loaded project context and produces a critique report:

**Context gaps** | **Behavioral gaps** | **Conflicts** | **Ambiguities**

Format: `[CONTEXT-GAP|GAP|CONFLICT|AMBIGUITY] <description> → Suggested resolution: <suggestion>`

Do NOT modify the `.feature` file in this step. Only produce the critique report.

### Step 3: Human decides

Present the critique report. Wait for explicit decisions on each item (Accept / Reject / Modify / Create doc).

Do not proceed to Step 4 without explicit human decisions on all `[CONTEXT-GAP]`, `[GAP]`, and `[CONFLICT]` items.

### Step 4: Agent refines

Apply all accepted resolutions to the `.feature` file. Then write the `@constraints` block:

```gherkin
@constraints
# governed_by:
#   - docs/tdrs/<tdr-file>.md
#   - docs/adrs/<adr-file>.md
# conflicts:
#   - "<unresolved conflict with justification>"
# gaps:
#   - "<gap accepted without a new doc>"
# escalation_triggers:
#   - "<specific condition that requires stopping and asking the human>"
Feature: <Feature Name>
  <description>
```

### Authorship output checklist

- [ ] Context loaded from Cliplin MCP (pre-step)
- [ ] Intent clarity assessed after context load (Step 0)
- [ ] Interview cycle completed and intent statement confirmed (Step 0i, if needed)
- [ ] Foundational context gaps assessed (Step 0.5)
- [ ] All `[CONTEXT-GAP]` items resolved (Step 0.6, if needed)
- [ ] Draft `.feature` file produced with human-owned `Feature:` block (Step 1)
- [ ] Critique report delivered (Step 2)
- [ ] Human decisions received on all critical items (Step 3)
- [ ] `.feature` file refined with accepted resolutions (Step 4)
- [ ] `@constraints` block written with `governed_by` and `escalation_triggers` populated
- [ ] Human confirmed readiness for implementation

---

## Evolution mode

Used when an existing `.feature` file with an approved `@constraints` block needs to grow or change. The existing spec is the **baseline** — only the delta is put through the cycle.

### Evo-Step 0: Load context and read the baseline

1. Load all relevant context from Cliplin MCP (subagent if available).
2. Read the existing `.feature` file including `@constraints` block.
3. Summarize the baseline to the human.

### Evo-Step 1: Define the delta

Human describes what needs to change. Classify: New scenario / Modified scenario / Deprecated scenario / Governing doc change.

Agent proposes delta marked `[AGENT PROPOSAL — awaiting human approval]`. Do NOT touch the rest of the file.

### Evo-Step 2: Delta critique

Critique **only the delta**: new governing docs needed `[CONTEXT-GAP]`, conflicts with baseline `[CONFLICT]`, behavioral gaps `[GAP]`, ambiguities `[AMBIGUITY]`.

Do NOT re-critique scenarios outside the delta. The baseline is trusted.

### Evo-Step 3: Human decides on the delta

Same decision protocol as Authorship Step 3, scoped to delta items only.

### Evo-Step 4: Agent applies the delta

1. Add/modify/deprecate the identified scenarios with correct tags.
2. Update `@constraints` block only where the delta requires it.
3. Do NOT alter `@status:implemented` scenarios outside the delta.

### Evolution output checklist

- [ ] Context loaded from Cliplin MCP
- [ ] Baseline read and summarized
- [ ] Delta classified by change type
- [ ] Delta critique produced — only the changed scenarios
- [ ] Human decisions received on all critical delta items
- [ ] Delta applied to `.feature` file with correct status tags
- [ ] `@constraints` block updated only where delta requires it
- [ ] Human confirmed readiness for implementation

---

## Handoff to implementation (both modes)

After the final step of either mode:
> "The ADC is complete. `governed_by` references [list docs]. Shall I proceed with implementation using the `acd-session` skill?"

Do not begin implementation without explicit human confirmation.

## References

- `cliplin-acd/tdrs/acd-agent-delivery-contract.md`
- `cliplin-acd/adrs/001-acd-framework.md`
- `cliplin-acd/skills/acd-session/SKILL.md`
