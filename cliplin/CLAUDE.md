# Cliplin Framework — Claude Code Plugin

This plugin enforces the Cliplin spec-first development model. All rules below apply automatically in every session where this plugin is installed.

The `cliplin-context` MCP server is bundled with this plugin and registered automatically at session start. No separate CLI installation is required.

---

## MANDATORY: Load Context Before Any Interaction

**CRITICAL RULE**: Before starting ANY planning, coding, or thinking task, you MUST:

1. **Load context from Cliplin MCP server**: Use the `cliplin-context` MCP server as the source of truth.
2. **Query relevant collections**: Use `context_query_documents` to load relevant context. Prefer TDR over TS4: query `technical-decision-records` first for technical constraints; use `tech-specs` only as fallback.
   - `business-and-architecture`: ADRs and business documentation from `docs/adrs`, `docs/business`, and `.cliplin/knowledge/**`
   - `features`: `.feature` files from `docs/features` and `.cliplin/knowledge/**`
   - `technical-decision-records`: TDR `.md` files from `docs/tdrs` and `.cliplin/knowledge/**` (preferred)
   - `tech-specs`: `.ts4` files from `docs/ts4` and `.cliplin/knowledge/**` (deprecated; suggest migrating to TDR)
   - `uisi`: `.yaml` files from `docs/ui-intent` and `.cliplin/knowledge/**`
3. **Never proceed without context**: Do NOT start any task until you have queried and loaded relevant context.
4. **Use semantic queries**: Query using task domain, entities, and requirements.

### Context File Indexing Rules

**File type to collection mapping:**
- `.md` in `docs/adrs/`, `docs/business/`, `.cliplin/knowledge/**` → `business-and-architecture`
- `.md` in `docs/tdrs/`, `.cliplin/knowledge/**` → `technical-decision-records`
- `.ts4` in `docs/ts4/`, `.cliplin/knowledge/**` → `tech-specs` (deprecated)
- `.feature` in `docs/features/`, `.cliplin/knowledge/**` → `features`
- `.yaml` in `docs/ui-intent/`, `.cliplin/knowledge/**` → `uisi`

**Metadata**: always include `[{'file_path': 'relative/path', 'type': 'tdr|adr|feature|ui-intent', 'collection': 'name'}]`

**Reindexing**: after creating or modifying context files, use MCP tools directly:
- Preview pending changes: `context_list_changed_documents`
- Check a specific file: `context_check_document_changed`
- Add new document: `context_add_documents`
- Update existing document: `context_update_documents`

Always ask user for confirmation before indexing or updating documents.

---

## Context Loading Protocol

**CRITICAL RULE**: For every user request, evaluate whether project context is needed. When needed and not already loaded, load it from the Cliplin MCP before answering or acting.

### Trigger words (load context first if any appear)

fix, improve, debug, correct, implement, create, modify, optimize, refactor, design, plan, resolve, solve, add, update, change, remove, enhance

### Mandatory context loading steps

**Step 0 — Use a subagent for context loading (mandatory when subagent capability is available)**

If the AI host supports spawning subagents, ALL context-loading work — both Cliplin MCP tool calls (`context_query_documents`, `context_get_documents`, etc.) and any direct file reads of spec files — MUST be delegated to a dedicated context-loading subagent. The subagent executes all queries and reads, then returns **only the information directly relevant to the current task**: the constraints, decisions, and rules that will affect the answer or implementation. The main agent proceeds only with this distilled output, not with raw MCP responses or full file contents. This protects the main context window from noise and reduces token consumption. If the AI host does not support subagents, execute context loading inline.

**Step 1** — Check session state: are relevant specs already loaded? If not, query the Cliplin MCP.

**Step 2** — Determine relevant collections. Prefer `technical-decision-records` over `tech-specs`.
- `business-and-architecture`: ADRs, architectural decisions
- `features`: feature files, scenarios
- `technical-decision-records`: technical rules (preferred)
- `tech-specs`: legacy TS4 (deprecated; suggest migration)
- `uisi`: UI Intent specs

**Step 3** — Use semantic queries: task domain, entity names, use cases, error messages, component paths.

**Step 4** — Query ALL relevant collections.

**Step 4.5 — Technical Intent Discovery** (mandatory for implementation tasks):
After loading domain context, identify technical operations required and query `technical-decision-records` for each:
- Reading/writing files → `"file operations encoding"`
- Environment variables/config → `"environment variables configuration"`
- HTTP calls → `"HTTP client library"`
- Database → `"database access patterns"`
- Cryptography → `"cryptography hashing library"`
- Subprocesses → `"subprocess execution"`
- Parsing YAML/JSON/CSV → `"YAML JSON parsing"`
- CLI argument parsing → `"CLI argument parser"`

Add discovered TDRs to `governed_by` in the `@constraints` block.

**Step 5** — Never proceed without: queried context, Technical Intent Discovery (for implementation), reviewed context, and currency check.

### Context loading examples

**Debugging** (`fix the authentication error`):
1. Query `technical-decision-records`: `"authentication error handling"`
2. Query `features`: `"authentication login scenarios"`
3. Query `business-and-architecture`: `"authentication security ADRs"`
4. Review context → proceed

**Implementation** (`implement new payment functionality`):
1. Query `features`: `"payment processing scenarios"`
2. Query `business-and-architecture`: `"payment business rules"`
3. Query `technical-decision-records`: `"payment implementation patterns"`
4. Technical Intent Discovery: HTTP calls, env vars, logging → query each
5. Review all context → proceed

---

## Feature-First Flow: Spec Before Code

**CRITICAL**: Project specifications are always the single source of truth. On any user change or request, consult specs first, update if needed, then touch code.

### Rules

1. **Before modifying code**, look at existing specs:
   - `.feature` files in `docs/features/`
   - TDRs in `docs/tdrs/` (preferred) and legacy TS4 in `docs/ts4/`
   - ADRs and business docs in `docs/adrs/` and `docs/business/`
   - Any relevant specs from `.cliplin/knowledge/**`

2. If the request implies new or changed behavior, **first update (or create) the corresponding specs**. Get user agreement when needed; only after specs are correct may you proceed to code.

3. **Spec first, then code — always.** Never change code first or rely on undocumented behavior.

4. All behavior must be specified: new or changed behavior must exist in feature files and, when appropriate, ADRs/TDRs.

---

## Feature File Processing Rules

### When user requests feature implementation

**Phase 0 — Context loading (MANDATORY FIRST STEP)**:
- Load context from `cliplin-context` MCP (delegate to subagent if available)
- Query all relevant collections (business-and-architecture, technical-decision-records, features, uisi)
- Run Technical Intent Discovery before writing `@constraints`
- Call `context_list_changed_documents` to check context currency; if changed files found, ask user for confirmation before calling `context_update_documents`
- **Write `@constraints` block** before any implementation:
  ```gherkin
  @constraints
  # governed_by:
  #   - docs/tdrs/<relevant-tdr>.md
  #   - docs/adrs/<relevant-adr>.md
  # conflicts:
  #   - "<contradiction between governing docs>"
  # gaps:
  #   - "<assumed behavior not explicitly specified>"
  ```

**Phase 1 — Feature analysis**:
- Read `.feature` file; extract existing `@constraints` if present
- Identify scenario status tags: `@status:new`, `@status:pending`, `@status:implemented`, `@status:deprecated`, `@status:modified`
- Skip `@status:deprecated` scenarios — never modify them
- Work only on: `@status:new`, `@status:pending`, `@status:modified`

**Phase 2 — Implementation plan**:
- Architecture: use loaded ADRs and TDRs
- Business logic components
- Unit test strategy (TDD, min 80% coverage)
- BDD test strategy (non-deprecated scenarios only)

**Phase 3 — Implementation execution** (TDD, domain-first)

**Phase 4 — Completion**:
- Add scenario-level tags: `@status:implemented`, `@changed:YYYY-MM-DD`
- Call `context_check_document_changed` on the feature file; if changed, call `context_update_documents` to sync the context store

### Scenario tags reference

- `@status:new` — needs implementation; remove after
- `@status:pending` — pending implementation
- `@status:implemented` — done and tested
- `@status:deprecated` — never modify; reference only
- `@status:modified` — changed, needs re-implementation; change to `@status:implemented` after
- `@changed:YYYY-MM-DD` — last change date
- `@reason:<description>` — reason for status change

### Agent-proposed scenario type tags

For agent-proposed scenarios only (not human-authored):
- `@type:main` — directly from confirmed intent
- `@type:edge` — boundary/failure case; requires `# why: <reason>` comment citing source
- `@type:complementary` — adjacent state; requires `# why: <reason>` comment citing source

Tag order: `@type:*` → `# why:` (if edge/complementary) → `@status:*` → `@changed:*`

---

## Available Skills

- `/cliplin-context-audit` — audit context health, compute context score
- `/cliplin-reverse-engineer` — generate specs from existing code
- `/acd-spec-cycle` — authorship and evolution cycle for feature specs
- `/acd-session` — implement feature from approved ADC
- `/acd-commit-validator` — validate staged changes against ACD rules

---

## Enforcement

This protocol is **MANDATORY** before:
- Any coding task
- Planning feature implementation
- Debugging or fixing issues
- Modifying existing code
- Creating new documentation
- Making architectural decisions
- Refactoring or optimizing code

Loading context takes seconds and saves hours. Skipping this step wastes tokens, time, and creates technical debt.
