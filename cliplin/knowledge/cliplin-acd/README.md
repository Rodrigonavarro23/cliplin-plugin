# cliplin-acd

A Cliplin knowledge package that adapts **Agentic Continuous Delivery (ACD)** for the Cliplin framework. It provides the governance layer, delivery contracts, and skills needed to use AI agents safely in a Cliplin-managed repository.

## What is ACD?

ACD extends Continuous Delivery with constraints and artifacts for AI-agent-generated changes. Its core premise:

> "An agent-generated change must meet or exceed the same quality bar as a human-generated change."

Original documentation: https://beyond.minimumcd.org/docs/agentic-cd/

## How this adaptation works

Cliplin already enforces a spec-first model with its own artifact types (feature files, TDRs, ADRs, UISI). This package does not replace those artifacts — it maps ACD concepts onto them and adds the authorship cycle, delivery gates, and validation skills on top.

### ACD → Cliplin mapping

| ACD Concept | Cliplin Equivalent |
|---|---|
| Intent Description | `Feature:` description block in the `.feature` file — human-authored |
| User-Facing Behavior | BDD scenarios in `.feature` files (`docs/features/`) |
| Feature Description (constraints) | TDRs + ADRs referenced in `@constraints.governed_by` |
| Acceptance Criteria | Concrete Given/When/Then scenarios with observable outcomes |
| System Constraints | Global TDRs validated by `*-acd-expert` skills on every commit |
| Agent Delivery Contract (ADC) | `.feature` file with complete `@constraints` block |
| Authorship cycle | `acd-spec-cycle` skill |
| Implementation session | `acd-session` skill |
| Pipeline enforcement | `acd-commit-validator` skill + `*-acd-expert` expert skills |

## Package contents

```
cliplin-acd/
├── adrs/
│   └── 001-acd-framework.md          # Decision to adopt ACD; full Cliplin mapping
└── tdrs/
    ├── acd-agent-delivery-contract.md # ADC artifact rules, @constraints format
    ├── acd-session-workflow.md        # Session rules: authorship, evolution, escalation
    └── acd-pipeline-gates.md          # Pipeline health gate, expert skill contract
```

Skills are provided by the Cliplin plugin (see `plugin/cliplin/skills/`):
- `acd-spec-cycle` — Specification cycle (authorship + evolution modes)
- `acd-session` — Implementation session skill
- `acd-commit-validator` — Pre-commit validation + expert skill discovery

## Index into context store

```bash
cliplin reindex --directory .cliplin/knowledge/cliplin-acd
```

Collections:
- ADRs → `business-and-architecture`
- TDRs → `technical-decision-records`

## Expert skills

Expert skills extend commit validation with domain-specific global constraint checks. Any skill named `*-acd-expert` is automatically discovered by `acd-commit-validator`. To add a new domain:

1. Create a skill following the naming convention: `<domain>-acd-expert`
2. Declare `## Expert domain`, `## Global constraints validated`, and `## Scope: Global` in its `SKILL.md`
3. Install the skill — the validator picks it up automatically on the next commit

## Non-Negotiable Prerequisites

Before applying ACD, the project must have:

- [ ] CI with daily trunk integration
- [ ] Automated tests with sufficient coverage
- [ ] Single-command build
- [ ] Deterministic pipeline
- [ ] Single production pathway
- [ ] Infrastructure/pipeline/configuration as code
- [ ] Code review without blocking

## References

- ACD original spec: https://beyond.minimumcd.org/docs/agentic-cd/
- Cliplin framework: see `docs/business/framework.md` in your project
