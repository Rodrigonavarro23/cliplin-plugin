---
name: acd-session
description: Run a single ACD-compliant implementation session — atomic, small-batch, traceable to an approved Agent Delivery Contract.
when_to_use: Use when the ADC is complete (.feature file with approved @constraints block exists), the CI pipeline is green, and the human has confirmed which scenarios to implement. Do NOT use when the ADC is incomplete (run acd-spec-cycle first) or when the pipeline is red. Trigger phrases: "acd-session", "implement the feature", "start implementation session".
allowed-tools: Bash Read Write Edit
---

# Skill: acd-session

Run a single ACD-compliant implementation session: atomic, small-batch, traceable to an approved Agent Delivery Contract.

## When to use this skill

Use this skill when:
- The ADC is complete (`.feature` file with approved `@constraints` block exists).
- The CI pipeline is green.
- The human has confirmed which scenarios to implement in this session.

Do NOT use this skill when:
- The ADC is incomplete — run `acd-spec-cycle` first.
- The pipeline is red — run pipeline repair first (`acd-pipeline-gates.md`).
- The session would span more than 3 scenarios or more than one feature.

## Instructions

### Step 0: Pre-session checklist

Before writing any code, detect the session mode and verify the checklist.

**Detect session mode** by reading the scenarios in scope:
- If all in-scope scenarios are `@status:new` or `@status:pending` → **Authorship session**
- If any in-scope scenario is `@status:modified` → **Evolution session**

Report mode and checklist to the human:

```
Session mode: Authorship / Evolution
[ ] Pipeline status: green / red (if red → STOP, run pipeline repair)
[ ] ADC complete: .feature file exists with @constraints block
[ ] governed_by populated: [list the docs]
[ ] Scenarios in scope: [list max 3, with their current @status tag]
[ ] Context loaded from Cliplin MCP: TDRs, ADRs, related features
```

Do not proceed if any item is unchecked.

### Step 1: Load implementation context

**Use a subagent if the host supports it** — the subagent queries the MCP and returns only the constraints relevant to this session's scenarios. If subagents are not available, load inline.

```
1. Query 'technical-decision-records' → TDRs listed in governed_by
2. Query 'business-and-architecture' → ADRs listed in governed_by
3. Query 'features' → related features that may be affected
```

Re-read the full `@constraints` block. Note the `escalation_triggers` list — these conditions require stopping and asking the human.

### Step 2: Implement (TDD, domain-first)

For each scenario in scope (non-deprecated), apply the workflow that matches its status:

**For `@status:new` or `@status:pending` (authorship workflow):**

1. Write the failing test first.
2. Implement domain logic to make the test pass.
3. Do not touch infrastructure adapters unless the scenario explicitly requires it.
4. Verify: run the test suite locally after each scenario.

**For `@status:modified` (evolution workflow):**

1. Read the existing implementation for the scenario before writing anything.
2. Update the existing test first so it fails against the old implementation.
3. Update the domain logic to make the updated test pass.
4. Run the full test suite — any regression in a `@status:implemented` scenario outside the delta is a blocking issue: STOP and report to the human.
5. Do not touch scenarios outside the delta.

**Constraints during implementation (both workflows):**
- No imports from outside the domain layer in domain files.
- No access to real external systems.
- If a TDR rule blocks the implementation, STOP and report before finding a workaround.
- If an `escalation_trigger` condition is encountered, STOP immediately — report the trigger, describe the situation, present options. Resume only after an explicit human decision.
- If a new gap or conflict is detected, add it to `@constraints` and inform the human.

### Step 3: Update the feature file

For each implemented scenario, update its tags:

```gherkin
@status:implemented
@changed:YYYY-MM-DD
Scenario: <scenario name>
  Given ...
```

- Replace `@status:new`, `@status:pending`, or `@status:modified` with `@status:implemented`.
- Add `@changed` with today's date.
- Add `@reason` only if the implementation required a decision not obvious from the scenario.

### Step 4: Verify before committing

- [ ] All unit tests pass
- [ ] All BDD tests for in-scope scenarios pass
- [ ] No other tests regressed (mandatory for evolution sessions — run the full suite)
- [ ] The `.feature` file shows `@status:implemented` for all in-scope scenarios
- [ ] **Evolution only**: no `@status:implemented` scenario outside the delta changed behavior

If any check fails, fix it before committing. Do not commit red tests.

### Step 4.5: Run acd-commit-validator (blocking gate)

**This step is mandatory and blocks the commit. Do not proceed to Step 5 unless the validator returns `ACD-VALIDATION: PASS`.**

Stage all changes, then invoke the `acd-commit-validator` skill.

#### If `ACD-VALIDATION: FAIL` — feedback loop

Do NOT commit. For each FAIL violation, apply the corresponding fix, re-stage, and re-run the validator. Repeat until `ACD-VALIDATION: PASS`. If a violation cannot be resolved autonomously after one full iteration, STOP and report to the human.

WARNs (`UD-3`, `TR-2`) do not block the commit.

### Step 5: Commit and open PR

Commit all changes atomically using this format:

```
<type>(<scope>): <short description>

ACD-session: <scenario or feature name>
Artifacts: <comma-separated list of ADC files changed>
Scenarios: @status:implemented — "<scenario 1>", "<scenario 2>"
```

Then open a PR with: which scenarios this PR implements, which ADC artifacts are included, any gaps or conflicts resolved or added.

**Never merge the PR.** Leave it for human review or an authorized validation agent.

### Step 6: Post-session report

```
Session complete.
PR: <PR URL>
Scenarios implemented: <list>
Artifacts updated: <list>
Remaining scenarios: <list of scenarios not yet implemented in this feature>
Pipeline status: green / awaiting CI
Next session: ready / blocked by [reason]
```

## Context window management

If approaching the context limit mid-session:
1. Commit what is implemented so far with `[WIP-ACD]` prefix.
2. Do NOT open a PR for a WIP commit.
3. Report: "Context limit approaching. Partial commit made. Start a new session to continue."
4. The new session starts from Step 0 with a fresh context load.

## Output checklist

- [ ] Session mode detected and reported (Step 0)
- [ ] Pre-session checklist verified (Step 0)
- [ ] Context loaded from Cliplin MCP (Step 1)
- [ ] All in-scope scenarios implemented with correct workflow per status tag (Step 2)
- [ ] Evolution: full test suite run, no regressions (Step 2)
- [ ] `.feature` file updated with `@status:implemented` and `@changed` (Step 3)
- [ ] All tests pass locally (Step 4)
- [ ] `acd-commit-validator` returned `ACD-VALIDATION: PASS` (Step 4.5) ← **blocking gate**
- [ ] Feedback loop completed with zero FAIL violations before committing (Step 4.5)
- [ ] Atomic commit with ACD format message (Step 5)
- [ ] PR opened — NOT merged (Step 5)
- [ ] Post-session report delivered to human (Step 6)

## References

- `cliplin-acd/tdrs/acd-agent-delivery-contract.md`
- `cliplin-acd/tdrs/acd-session-workflow.md`
- `cliplin-acd/tdrs/acd-pipeline-gates.md`
- `cliplin-acd/skills/acd-spec-cycle/SKILL.md`
