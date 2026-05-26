---
name: cliplin-context-audit
description: Analyse the context health of a Cliplin project. Scans feature files for @constraints coverage, detects context drift (governed_by references pointing to missing files), finds dead documentation, and computes a context score from 0 to 100.
when_to_use: Use when you want to audit whether feature specs are properly governed, find orphaned docs, or get a numeric health score before starting a feature cycle. Trigger phrases: "context audit", "context health", "context score", "run cliplin-context-audit".
allowed-tools: Bash Read
---

# Skill: cliplin-context-audit

Analyse the context health of a Cliplin project and output a single JSON object to stdout.

## Instructions

1. **Scan `docs/features/`** for all `.feature` files. If the directory does not exist, treat `features_total` as 0 and proceed to output.

2. **Parse `@constraints` blocks** from each feature file.
   - A `@constraints` block begins with the line `@constraints` (before `Feature:`) and continues with YAML comment lines (`# key: value / list`).
   - Parse to extract `governed_by`, `gaps`, and `conflicts` lists.
   - Also scan for scenario-level `@constraints` blocks and include their entries.
   - If a block is malformed, skip it and continue.

3. **Compute each output field**:

   ### features_total
   Count of `.feature` files in `docs/features/`.

   ### features_with_constraints
   Count of `.feature` files with a `@constraints` block with a **non-empty** `governed_by` list.

   ### gaps
   All entries from every `# gaps:` list across all `@constraints` blocks. Deduplicated by case-insensitive trim.

   ### conflicts
   All entries from every `# conflicts:` list. Deduplicated.

   ### context_drift
   For each entry in every `governed_by` list, check if the referenced file exists. If not, add:
   `"<feature-file> references <governed_by_path> which does not exist"`

   ### dead_documentation
   Every `.md` and `.ts4` file under `docs/adrs/`, `docs/tdrs/`, and `docs/business/` not referenced in any `governed_by`. Do NOT include `.feature` files.

   ### context_score
   Start at **100**. Deductions (apply each category cap before summing):

   | Issue | Per item | Cap |
   |---|---|---|
   | Feature missing `@constraints` / empty `governed_by` | `floor(40 / max(features_total, 1))` | 40 |
   | Unique gap | 2 | 20 |
   | Unique conflict | 5 | 20 |
   | context_drift item | 3 | 15 |
   | dead_documentation item | 1 | 10 |

   Clamp result: minimum 0, maximum 100.

4. **Output a single JSON object to stdout**. No prose, no markdown fences.

5. **Exit with code 0 always**.

## Output JSON schema

```json
{
  "generated_at": "<ISO 8601 UTC>",
  "project_root": "<absolute path>",
  "context_score": 100,
  "features_total": 0,
  "features_with_constraints": 0,
  "gaps": [],
  "conflicts": [],
  "context_drift": [],
  "dead_documentation": []
}
```

No additional fields. No `risk` label. No `pass`/`fail`. The consumer decides based on raw numbers.
