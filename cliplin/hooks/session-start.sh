#!/usr/bin/env bash
# Cliplin plugin — session start announcement.
# Outputs a brief reminder so the AI knows the framework is active.

cat <<'EOF'
CLIPLIN PLUGIN ACTIVE

Framework: spec-first AI development (Cliplin)
MCP server: cliplin-context
  Collections: business-and-architecture | features | technical-decision-records | uisi | tech-specs

Rules loaded: context loading protocol | feature-first flow | feature processing

Mandatory before any task:
  1. Load context from cliplin-context MCP (use subagent if available)
  2. Query: business-and-architecture → features → technical-decision-records → uisi
  3. Run Technical Intent Discovery for implementation tasks
  4. Never proceed without context

Skills available:
  /cliplin-context-audit    — context health score
  /cliplin-reverse-engineer — generate specs from code
  /acd-spec-cycle           — spec authorship / evolution cycle
  /acd-session              — implement from approved ADC
  /acd-commit-validator     — pre-commit ACD gate
EOF
