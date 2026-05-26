---
name: acd-commit-validator
description: Validate staged changes against ACD rules before a commit is finalized. Runs as a pre-commit hook or on demand. Produces a structured PASS/FAIL report with specific violations.
when_to_use: Use before every commit in an ACD-governed project. Automatically discovered and invoked by acd-session (Step 4.5). Also use on demand to check staged changes. Trigger phrases: "acd-commit-validator", "validate staged changes", "check commit", "run ACD validation".
allowed-tools: Bash Read
---

# Skill: acd-commit-validator

Validate staged changes against ACD rules before a commit is finalized. Designed to run as a pre-commit hook or on demand. Produces a structured PASS/FAIL report with specific violations.

## When to use this skill

Use this skill:
- **As a pre-commit hook**: automatically on every `git commit` to gate non-compliant commits.
- **On demand**: when you want to verify staged changes before committing.

Do NOT use this skill to validate already-merged PRs or to audit historical commits.

## Hook installation

When invoked in a project that does not yet have ACD hooks installed, the agent MUST detect this and offer to install them.

**Detection**: check for `scripts/acd-validate.sh`, `scripts/acd-validate-msg.sh`, or `.pre-commit-config.yaml` containing `acd-commit-validator`.

**If none exist, offer to install**:
> "This project does not have ACD hooks installed. Do you want me to create `scripts/acd-validate.sh`, `scripts/acd-validate-msg.sh`, and `.pre-commit-config.yaml`?"

**AI CLI detection** (before generating scripts):
1. Check: `command -v claude` (Claude Code), `command -v gemini` (Gemini CLI), `command -v ai` (fallback)
2. None found → stop, tell user to install an AI CLI or set `ACD_AI_BIN`
3. One found → use automatically
4. Multiple found → ask user which to use

Invocation patterns:
| CLI | Pattern |
|---|---|
| `claude` | `echo "$PROMPT" \| claude --print --allowedTools "Bash,Read,Glob,Grep"` |
| `gemini` | `echo "$PROMPT" \| gemini --prompt -` |

See the full script templates in the `.claude/skills/acd-commit-validator/SKILL.md` in the source repository.

## Instructions

### Step 0: Collect staged changes

```bash
git diff --cached --name-only    # list of staged files
git diff --cached --stat         # summary
git diff --cached                # full diff
```

Classify into: **Production files**, **Test files**, **Feature files**, **Spec files**.

### Step 1: Artifact Consistency checks

**AC-1** — For every production file staged, at least one `.feature` file must also be staged OR an existing `.feature` file covers the changed behavior.

**AC-2** — For every staged `.feature` file, the `@constraints` block must exist and `governed_by` must list at least one document.

**AC-3** — Every file path listed under `governed_by` in any staged `.feature` file must exist in the repository.

**AC-4** — Every scenario mapping to a staged production file must have `@status:implemented` and `@changed:YYYY-MM-DD` in the staged `.feature` file.

### Step 2: Unified Delivery checks

**UD-1** — If production files are staged, at least one test file must also be staged.

**UD-2** — Commit message must contain: `ACD-session:` line, `Artifacts:` line, `Scenarios:` line.

**UD-3** — If committing directly to `main`, `master`, or a protected branch, warn (non-blocking).

### Step 3: Traceability checks

**TR-1** — For each staged production file, verify there is at least one scenario in a `.feature` file semantically linked to it. If no link can be inferred, flag it.

**TR-2** — If any staged commit message contains `[WIP-ACD]`, warn (non-blocking).

### Step 4: Expert validation (optional, dynamic)

Discover any installed `*-acd-expert` skills. Invoke each one with the staged diff as context. Collect `EX-<domain>: PASS / FAIL / WARN` results. Expert FAILs block the commit. Expert WARNs do not block.

Add `[skip-experts]` to commit message body to skip all expert validation with justification.

### Step 5: Produce validation report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ACD Commit Validator
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Staged files: <count> production, <count> test, <count> feature, <count> spec

Artifact Consistency
  AC-1 Feature coverage     [PASS|FAIL] <detail>
  AC-2 @constraints block   [PASS|FAIL] <detail>
  AC-3 governed_by exists   [PASS|FAIL] <detail>
  AC-4 Scenario status      [PASS|FAIL] <detail>

Unified Delivery
  UD-1 Tests present        [PASS|FAIL] <detail>
  UD-2 Commit message       [PASS|FAIL] <detail>
  UD-3 Branch protection    [PASS|WARN]  <detail>

Traceability
  TR-1 Orphan code          [PASS|FAIL] <detail>
  TR-2 WIP-ACD marker       [PASS|WARN]  <detail>

Expert Validation                        ← omit section if no experts installed
  EX-<domain>   [PASS|FAIL|WARN] <detail>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ACD-VALIDATION: PASS   ← exit 0
ACD-VALIDATION: FAIL   ← exit 1 (lists all violations)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Step 6: On failure, guide the fix

For each FAIL violation, output a one-line actionable fix. Do not auto-fix violations.

## Validation scope

| Check | Blocks commit |
|---|---|
| AC-1 Feature coverage | Yes (use `[skip-AC-1]` for infra-only) |
| AC-2 @constraints | Yes |
| AC-3 governed_by exists | Yes |
| AC-4 Scenario status | Yes |
| UD-1 Tests present | Yes (use `[skip-UD-1]` for doc-only) |
| UD-2 Commit message | Yes |
| UD-3 Branch protection | No (warn) |
| TR-1 Orphan code | Yes (use `[skip-TR-1]` with justification) |
| TR-2 WIP-ACD marker | No (warn) |
| EX-* Expert validation | Yes if FAIL (use `[skip-experts]`) |

## Expert Skill Interface

Any skill named `*-acd-expert` is automatically discovered and invoked. Expert skill must:
- Receive staged diff as input
- Return: `EX-<domain>: [PASS|FAIL|WARN]`, `Checks:`, `Detail:`, `Violations:`, `Fixes:`
- Declare in `SKILL.md`: `## Expert domain`, `## Global constraints validated`, `## Scope: Global`

## References

- `cliplin-acd/tdrs/acd-agent-delivery-contract.md`
- `cliplin-acd/tdrs/acd-session-workflow.md`
- `cliplin-acd/tdrs/acd-pipeline-gates.md`
- `cliplin-acd/skills/acd-session/SKILL.md`
