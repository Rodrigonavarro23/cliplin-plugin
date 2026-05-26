---
name: cliplin-reverse-engineer
description: Reverse-engineer a project and guide the user to create Cliplin specs (feature files, ADRs, TDRs, business docs) from existing code, documentation, and project signals.
when_to_use: Use when a project has no specs yet (or incomplete specs) and you want to infer feature files and governing docs from existing source code. Supports resuming interrupted sessions via .cliplin/.re-progress.yaml. Trigger phrases: "reverse engineer", "generate specs from code", "run cliplin-reverse-engineer", or targeting a specific module (e.g. "reverse engineer src/payments").
argument-hint: "[module-path]"
allowed-tools: Bash Read
---

# Skill: cliplin-reverse-engineer

Reverse-engineer a project and guide the user to create Cliplin specs (feature files, ADRs, TDRs, business docs) from existing code, documentation, and project signals.

---

## Before you start — startup check

1. Check whether `.cliplin/.re-progress.yaml` exists at the project root.
2. If it exists and `modules_pending` is non-empty, present:
   ```
   Found an in-progress reverse-engineering session from <generated_at>:
     Completed: <modules_completed>
     Current:   <current_module> (Phase <current_phase>)
     Pending:   <modules_pending>

   Options:
     [C] Continue from where it left off
     [R] Restart from the beginning
     [M] Jump to a specific module
   ```
   - **[C]**: reload context queries against Cliplin MCP, then resume.
   - **[R]**: delete `.cliplin/.re-progress.yaml` and start fresh.
   - **[M]**: ask which module; proceed to Phase 1 for it.

3. If the file is **malformed**: emit a warning and proceed as fresh scan. Do NOT delete.
4. If the file does not exist: fresh scan.

If user targets a specific module (e.g. "reverse engineer src/payments"), go to **Module targeting**.

---

## Step 1 — Scan the project

**Always scan (when present):**
- Source: non-binary files under `src/`, `lib/`, `app/`, `pkg/`, `internal/`, `cmd/`. If none exist, scan from root excluding hidden dirs, `vendor/`, `node_modules/`, `dist/`, `build/`, `.git/`.
- Manifests: `package.json`, `pyproject.toml`, `setup.py`, `Cargo.toml`, `go.mod`, `pom.xml`, `build.gradle`, `composer.json`.
- Docs: `README.*`, `CHANGELOG.*`, `docs/**/*.md`, diagram files.
- Existing Cliplin specs: `docs/features/**/*.feature`, `docs/adrs/**/*.md`, `docs/tdrs/**/*.md`, `docs/business/**/*.md`, `docs/ts4/**/*.ts4`.
- Test files: **file names and describe/it/test block headings only**. Do NOT read full test bodies.

**Optional:** `git log --oneline -50`. Skip silently if git unavailable.

**Never scan:** binaries, `vendor/`, `node_modules/`, `.git/`, `dist/`, `build/`, `__pycache__/`, `.venv/`, files >500 KB.

**Empty project guard**: if no files found, emit message and exit. Do NOT create `.cliplin/.re-progress.yaml`.

---

## Step 2 — Detect top-level modules

1. For each source root, list immediate subdirectories as candidate modules.
2. Include if it contains at least one: source file, README, test file, or manifest reference.
3. If no subdirectories, treat the entire root as one module named after the project.
4. Cross-reference with existing feature files: if `governed_by` references a module path, mark `has_existing_specs: true`.

---

## Step 3 — Present the process plan

```
Detected N top-level modules:
  1. <module_name> (<path>) — <inferred_domain>  [coverage: existing | partial | none]
  2. ...

I will process each module one at a time:
  Phase 1 — Findings report
  Phase 2 — Guided spec drafting

Shall I start with module 1 (<module_name>)?
```

Do NOT proceed until the user confirms. Write `.cliplin/.re-progress.yaml` now.

---

## Step 4 — Per-module: Phase 1 (Findings report)

```
## Module: <module_name>

### Detected domain concepts
  - <entity>: <brief description>

### Inferred use cases
  - <use_case>: <trigger> → <outcome>

### Existing coverage
  Feature files: <list or "none">
  ADRs:          <list or "none">
  TDRs:          <list or "none">
  Business docs: <list or "none">

### Findings
  [MISSING-FEATURE]      <name>: No feature file covers this behavior
  [MISSING-TDR]          <area>: No TDR documents this technical constraint
  [MISSING-ADR]          <decision>: No ADR records this architectural choice
  [MISSING-BUSINESS-DOC] <concept>: No business doc defines this domain concept
  [PARTIAL-SPEC]         <file>: Spec exists but lacks @constraints or governed_by

### Context signals beyond code
  - <intent from README, CHANGELOG, git history, test descriptions>
```

After the report, ask to proceed to Phase 2. Update `.cliplin/.re-progress.yaml`: set `current_phase: 2`.

---

## Step 5 — Per-module: Phase 2 (Guided spec drafting)

For each finding, in sequence:
1. Announce finding type and name.
2. Propose draft document marked `[AGENT PROPOSAL — awaiting human approval]`.
3. Wait for human confirmation, rejection, or modification.
4. After approval: instruct user to write the file and run `cliplin reindex <path>`.

After all findings: ask to move to next module. Update `.cliplin/.re-progress.yaml`.

---

## Step 6 — Completion

When all modules are done: delete `.cliplin/.re-progress.yaml`.

---

## Module targeting

1. If progress file exists: find module by name/path. One match → Phase 1. Multiple → ask. No match → list available.
2. No progress file: targeted scan. Create `.cliplin/.re-progress.yaml` with `modules_total: 1`.
3. After completing targeted module, ask to continue with full project scan.

---

## Tracking file format

```yaml
# cliplin-reverse-engineer progress — delete when complete
generated_at: "<ISO 8601 UTC>"
modules_total: <N>
modules_completed: [<module_name>, ...]
modules_pending: [<module_name>, ...]
current_module: <module_name>
current_phase: <1|2>
invocation_target: "<module_name or null>"
context_references:
  - collection: technical-decision-records
    query: "<last MCP query string used>"
  - collection: features
    query: "<last MCP query string used>"
  - collection: business-and-architecture
    query: "<last MCP query string used>"
```

Do NOT commit this file.
