# ADR-001: Agentic Continuous Delivery (ACD) as a Cliplin Extension

## Status
Accepted

## Context

As AI agents (Claude Code, Cursor, etc.) generate changes faster than humans can review them, the risk of technical debt accumulation and specification drift increases dramatically. Cliplin already enforces a spec-first model that lays the foundation for safe agentic work, but it does not formalize delivery contracts or agent autonomy boundaries.

**Agentic CD (ACD)** extends Continuous Delivery by adding constraints and artifacts specifically for AI-agent-generated changes. Its core premise:

> "An agent-generated change must meet or exceed the same quality bar as a human-generated change."

ACD addresses three problems that traditional CD does not cover:

1. **Asymmetric velocity** — Agents generate changes faster than humans can review them.
2. **Missing implicit context** — Agents lack organizational norms and undocumented historical decisions.
3. **Tests pass, behavior wrong** — Agent code can pass all tests while still violating the original intent.

## Decision

Adopt ACD as a governance layer on top of the existing Cliplin flow. ACD does not replace any Cliplin artifact — it reuses them and adds:

1. The **formal authorship cycle** (Human↔Agent spec cycle)
2. The **Unified Delivery rule** (all artifacts in the same commit/PR)
3. The **Separation of Concerns rule** (the agent does not promote its own changes)
4. The **Pipeline Health Gate** (if the pipeline fails, the agent may only repair it)

### ACD → Cliplin Mapping

| ACD Artifact | Owner | Cliplin Equivalent |
|---|---|---|
| Intent Description | Human | `Feature:` description block in the `.feature` file — human-authored, agent may not rewrite |
| User-Facing Behavior | Human | BDD scenarios in the `.feature` file (`docs/features/`) |
| Feature Description | Human | TDRs + ADRs referenced in `@constraints.governed_by` |
| Acceptance Criteria | Human | Concrete BDD scenarios with observable Given/When/Then outcomes |
| System Constraints | Project | Global TDRs validated by `*-acd-expert` skills on every commit |

Cliplin provides the artifact stack. ACD provides the authorship cycle and delivery gates.

### The Spec Cycle

Every ADC is authored through the `acd-spec-cycle` skill before implementation begins. The cycle operates in two modes:

**Authorship mode** (no `.feature` file or `@constraints` incomplete):

```
0.  Load context from Cliplin MCP (mandatory, always first)
0.  Assess intent clarity after context load
    → If vague: run interview cycle (framing → deep-dive → synthesis + confirmation)
0.5 Assess foundational context gaps (missing TDRs/ADRs)
    → If gaps: resolve with human before proceeding
1.  Human drafts (or agent proposes) scenarios
2.  Agent critiques — gaps, conflicts, ambiguities
3.  Human decides on each critique item
4.  Agent refines + writes @constraints block (governed_by, conflicts, gaps, escalation_triggers)
```

**Evolution mode** (`.feature` file with approved `@constraints` exists):

```
0.  Load context + read baseline
1.  Human defines the delta (new / modified / deprecated scenarios)
2.  Agent critiques the delta only — baseline is trusted
3.  Human decides on delta critique items
4.  Agent applies delta + updates @constraints only where delta requires it
```

Only after the final step of either mode may the agent begin implementation. See `cliplin-acd/skills/acd-spec-cycle/SKILL.md`.

### The 8 ACD Principles Applied to Cliplin

| ACD Principle | Application in Cliplin |
|---|---|
| Explicit Intent | `Feature:` description block is human-authored; agent cannot rewrite it |
| Delivery Artifacts | ADRs, TDRs, features versioned in the repo |
| Unified Delivery | Full ADC (feature + TDR + ADR) in the same PR as the code |
| Behavior Independence | `.feature` separated from implementation |
| Artifact Consistency | `@constraints` block links all artifacts: `governed_by`, `conflicts`, `gaps`, `escalation_triggers` |
| Constraint Compliance | TDRs/ADRs as mandatory contracts; global constraints validated by `*-acd-expert` skills |
| Separation of Concerns | Agent opens PRs; never merges or deploys |
| Pipeline Health First | If tests are red, agent only repairs the pipeline |
| Escalation Triggers | Conditions where the agent must stop and ask rather than decide autonomously, defined per feature in `@constraints` |

### Non-Negotiable Prerequisites

Before applying ACD, the project must have:

- [ ] CI with daily trunk integration
- [ ] Automated tests with sufficient coverage
- [ ] Single-command build
- [ ] Deterministic pipeline
- [ ] Single production pathway
- [ ] Infrastructure/pipeline/configuration as code
- [ ] Code review without blocking (not a days-long gate)

## Consequences

### Positive
- Agent changes traceable to human-owned specifications
- Agent operates within explicit contracts (ADC)
- Agent-generated code quality matches human-generated quality
- Reduces drift between specs and code in long agent sessions

### Negative
- Requires discipline in the authorship cycle (Human→Agent→Human→Agent)
- Adds intentional friction: the agent cannot proceed without complete artifacts

## Notes
- Index in the `business-and-architecture` collection
- See `cliplin-acd/tdrs/acd-agent-delivery-contract.md` for delivery contract rules
- See `cliplin-acd/tdrs/acd-pipeline-gates.md` for pipeline health and separation of concerns
- Source: https://beyond.minimumcd.org/docs/agentic-cd/
