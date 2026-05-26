#!/usr/bin/env bash
# Registers cliplin-context MCP server in ~/.claude/settings.json
# using the bundled platform binary from .claude-plugin/bin/<platform>/cliplin-mcp.
# Idempotent: exits early if the same binary is already registered.

set -euo pipefail

SETTINGS="$HOME/.claude/settings.json"

OS="$(uname -s)"
ARCH="$(uname -m)"

case "${OS}-${ARCH}" in
  Darwin-arm64)  PLATFORM="aarch64-apple-darwin" ;;
  Darwin-x86_64) PLATFORM="x86_64-apple-darwin" ;;
  *)
    echo "[Cliplin] Unsupported platform: ${OS}-${ARCH}" >&2
    exit 1
    ;;
esac

BINARY="${CLAUDE_PLUGIN_ROOT}/.claude-plugin/bin/${PLATFORM}/cliplin-mcp"

if [ ! -f "${BINARY}" ]; then
  echo "[Cliplin] MCP binary not found: ${BINARY}" >&2
  exit 1
fi

chmod +x "${BINARY}"

# Check if already registered with this exact binary path
CURRENT=$(python3 -c "
import json, sys
try:
    s = json.load(open('${SETTINGS}'))
    print(s.get('mcpServers', {}).get('cliplin-context', {}).get('command', ''))
except Exception:
    print('')
" 2>/dev/null)

if [ "${CURRENT}" = "${BINARY}" ]; then
  exit 0
fi

python3 - "${SETTINGS}" "${BINARY}" <<'PYEOF'
import json, sys

settings_path, binary = sys.argv[1], sys.argv[2]

try:
    with open(settings_path) as f:
        settings = json.load(f)
except (FileNotFoundError, json.JSONDecodeError):
    settings = {}

settings.setdefault("mcpServers", {})
settings["mcpServers"]["cliplin-context"] = {"command": binary, "args": []}

with open(settings_path, "w") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")

print(f"[Cliplin] Registered cliplin-context MCP → {binary}")
PYEOF
