---
tdr: "1.0"
id: "acd-session-workflow"
title: "ACD Small-Batch Session Workflow"
summary: "Rules for structuring agent sessions as small, atomic batches. Applies to Claude Code and other AI agents implementing changes in the repository."
---

# rules

## Session definition

An **ACD session** is a unit of agent work that:

- Begins with a complete ADC (all artifacts approved by the human).
- Ends with an atomic commit and an open PR.
- Does not cross feature boundaries: one session = one feature or one specific scenario.

## Session start rules

Before writing any code, the agent MUST:

1. **Verify pipeline status**: Confirm the main CI pipeline is green. If it is red, apply `acd-pipeline-gates.md` before continuing.
2. **Verify the complete ADC**: The `.feature` file exists, has the `@constraints` block with `governed_by` populated, and the human has approved the scenarios.
3. **Load relevant context**: Use the Cliplin MCP to load related TDRs, ADRs, and features before writing code.
4. **Declare the scope**: Explicitly tell the human which scenarios will be implemented in this session.

## Session size rules

- One session implements **a maximum of 3 scenarios** from the `.feature` file.
- If the feature has more scenarios, split into multiple sequential sessions.
- If implementing a scenario requires changes to more than 5 production files, the agent MUST alert the human and propose splitting the scenario.
- The session context (files read + code generated) must fit within a context window without losing coherence.

## Session modes

A session operates in one of two modes, determined by the status tags of the in-scope scenarios:

- **Authorship session**: all in-scope scenarios are `@status:new` or `@status:pending` — new behavior is being added.
- **Evolution session**: at least one in-scope scenario is `@status:modified` — existing behavior is being changed.

The agent MUST announce the detected mode before writing any code.

## Session execution rules

During the session, the agent:

- Implements **domain logic first**, writing tests alongside the logic (TDD).
- Does not mix implementation of different features in the same session.
- If it detects that a TDR or ADR needs to change, MUST pause and inform the human before continuing.
- If it detects an undocumented gap in the `@constraints` block, MUST add it to the block and request human confirmation.
- Does not access production external systems (databases, real APIs) during implementation.

### Additional rules for authorship sessions

- Writes the failing test first, then implements domain logic to make it pass.
- Does not touch infrastructure adapters unless the scenario explicitly requires it.

### Additional rules for evolution sessions

- Reads the existing implementation of the scenario before writing anything.
- Updates the existing test first so it fails against the old implementation, then updates the logic.
- Runs the full test suite after each scenario — not just the updated test. Any regression in a `@status:implemented` scenario outside the delta is a blocking issue: stop and report to the human.
- Does not touch scenarios outside the delta, even if refactoring them would be cleaner.

## Escalation trigger rules

Before writing any code, the agent MUST read the `escalation_triggers` list in the `@constraints` block.

If any trigger condition is encountered during implementation:

1. STOP immediately — do not implement a default or make an autonomous assumption.
2. Report the trigger to the human: describe the situation concretely and present the available options.
3. Resume only after the human provides an explicit decision.

If a new condition arises that is not in `escalation_triggers` but would be unsafe to decide autonomously, treat it as an implicit trigger: stop, report, and add it to `escalation_triggers` after the human decides.

## Session close rules

Upon completing implementation, the agent MUST:

1. **Update the `.feature` file**: Change `@status:new` or `@status:pending` to `@status:implemented`, add `@changed:YYYY-MM-DD`.
2. **Verify all tests pass** locally before opening the PR.
3. **Open a PR** — never push directly to main.
4. **Describe the PR** with: which scenarios it implements, which ADC artifacts it includes, and which gaps/conflicts it resolved.
5. **Never merge the PR** — that is the responsibility of the human or an authorized validation system.

## Context window rules

- If the agent detects it is approaching the context limit, MUST close the session with what it has (partial commit with a note) and start a new session.
- Do not force completeness at the cost of context coherence.
- Partial commits MUST be marked with `[WIP-ACD]` in the message and MUST NOT open a PR until the session is complete.

## Commit message format

```
<type>(<scope>): <short description>

ACD-session: <scenario or feature name>
Artifacts: <list of ADC artifacts included in this commit>
Scenarios: <@status:implemented for covered scenarios>
```

Example:
```
feat(auth): implement OAuth login flow

ACD-session: User login with OAuth provider
Artifacts: docs/features/auth.feature, docs/tdrs/oauth-rules.md
Scenarios: @status:implemented - "Login with Google", "Login with GitHub"
```

code_refs:
  - "cliplin-acd/tdrs/acd-agent-delivery-contract.md"
  - "cliplin-acd/tdrs/acd-pipeline-gates.md"
  - "cliplin-acd/skills/acd-session/SKILL.md"
