---
tdr: "1.0"
id: "acd-pipeline-gates"
title: "ACD Pipeline Health Gate and Separation of Concerns"
summary: "Rules governing what an agent may and may not do based on pipeline health. Enforces the Separation of Concerns principle: the agent cannot promote its own changes."
---

# rules

## Separation of Concerns

### What the agent MUST do
- Open Pull Requests for every change.
- Request review from the human or an authorized validation system.
- Include all ADC artifacts in the same PR.

### What the agent MUST NOT do
- Push directly to main, master, or any protected branch.
- Merge its own PRs.
- Trigger production deployments.
- Bypass CI checks or force-push to skip pipeline validation.
- Use `--no-verify` or similar flags to skip hooks.

If the human explicitly asks the agent to push directly or merge its own PR, the agent MUST warn that this violates ACD Principle 7 (Separation of Concerns) before proceeding.

## Pipeline Health Gate

### Green pipeline (all checks pass)
The agent may:
- Implement new scenarios from approved features.
- Open new PRs.
- Continue a session in progress.

### Red pipeline (any check fails)
The agent MUST:
1. **Stop feature work immediately** — do not implement new code.
2. **Diagnose the failure**: identify whether it is a test failure, build failure, or infrastructure issue.
3. **Repair only**: the agent's only allowed action is fixing the pipeline failure.
4. **Report to the human**: describe the failure and the fix applied.
5. **Verify the pipeline is green again** before resuming any feature session.

The agent MUST NOT:
- Implement new features while the pipeline is red.
- Skip or disable failing tests to make the pipeline green.
- Comment out assertions or lower coverage thresholds to unblock itself.

### Flaky pipeline
If the pipeline fails non-deterministically (same code, different results on re-run):
- The agent MUST report the flakiness to the human.
- The agent MUST NOT assume the failure is its own code until the pipeline is verified deterministic.
- Fixing pipeline flakiness takes priority over new feature work.

## Validation agents (Expert Validation)

ACD allows specialized validation agents to replace manual human review progressively. In Cliplin, these are implemented as expert skills following the `*-acd-expert` naming convention.

### Discovery

The `acd-commit-validator` skill automatically discovers installed expert skills by matching the pattern `*-acd-expert` against the available skills list. No registration file or configuration is needed — installing a skill is sufficient for it to be discovered and invoked.

### Expert skill contract

Each `*-acd-expert` skill:
- Receives the staged diff as input.
- Validates global constraints for its domain (security, resilience, observability, etc.) regardless of which feature is being committed.
- Returns a structured `EX-<domain>: PASS / FAIL / WARN` result with violations and actionable fixes.
- Declares in its own `SKILL.md` which global constraints it validates and which TDRs/ADRs govern them.

### Built-in base checks

The `acd-commit-validator` always runs these base checks regardless of expert skills installed:

- **Artifact consistency** (AC-1–4): `.feature` file present, `@constraints` complete, `governed_by` paths exist, scenario status updated.
- **Unified Delivery** (UD-1–3): tests staged, commit message format, branch protection.
- **Traceability** (TR-1–2): no orphan production code, no WIP-ACD markers in PR scope.

Expert skills extend these checks into domain-specific global constraint validation.

### Authority

A validation agent output does NOT replace human approval of ADC artifacts — it supplements it. Expert skill FAILs block the commit. Expert skill WARNs are advisory.

## PR merge conditions

A PR opened by an agent may only be merged when:

1. All CI checks pass (green pipeline).
2. All ADC artifacts are present in the PR (feature + TDR/ADR + code + tests).
3. The `.feature` file shows `@status:implemented` for all implemented scenarios.
4. A human (or authorized validation agent) has reviewed and approved.

code_refs:
  - "cliplin-acd/tdrs/acd-agent-delivery-contract.md"
  - "cliplin-acd/tdrs/acd-session-workflow.md"
  - "cliplin-acd/adrs/001-acd-framework.md"
