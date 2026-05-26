---
name: cliplin
version: 1.0.0
description: Cliplin framework plugin for Claude Code. Provides spec-first AI development rules, context loading protocol, and ACD delivery skills.
author: Cliplin
---

# Cliplin Plugin for Claude Code

Enforces the **Cliplin framework** in every Claude Code session: specs are the source of truth, context is loaded before any action, and agent changes are governed by delivery contracts.

## What this plugin provides

### Rules (auto-loaded at session start)
- **Context loading protocol** — mandatory Cliplin MCP queries before every task
- **Feature-first flow** — specs updated before code
- **Feature processing** — scenario lifecycle, tags, `@constraints` block
- **Context indexing** — collection mappings, file type routing

### Skills
| Skill | Trigger |
|---|---|
| `cliplin-context-audit` | `context audit`, `context score` |
| `cliplin-reverse-engineer` | `reverse engineer`, `generate specs from code` |
| `acd-spec-cycle` | `acd-spec-cycle`, spec authorship or evolution |
| `acd-session` | `acd-session`, implement feature from approved ADC |
| `acd-commit-validator` | `acd-commit-validator`, pre-commit ACD validation |

### Knowledge packages (indexed into Cliplin MCP)
- `cliplin-framework` — framework ADRs (Cliplin pillars, TS4, TDR, UI Intent, knowledge packages)
- `cliplin-acd` — ACD extension: ADR, TDRs (ADC contract, session workflow, pipeline gates)

## Prerequisites

- Cliplin CLI installed and `cliplin mcp` available
- MCP server `cliplin-context` configured in `.mcp.json` at project root (added by `cliplin init`)
- Project context indexed: `cliplin reindex`

## MCP server expected

Name: `cliplin-context`
Command: `uv run cliplin mcp` (or `cliplin mcp`)
Collections: `business-and-architecture`, `features`, `technical-decision-records`, `tech-specs`, `uisi`
