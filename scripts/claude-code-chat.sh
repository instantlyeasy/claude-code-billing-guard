#!/usr/bin/env bash
set -euo pipefail

# Allow override for non-standard installs
CLAUDE_CODE_BIN="${CLAUDE_CODE_BIN:-}"

if [[ -z "$CLAUDE_CODE_BIN" ]] && command -v claude >/dev/null 2>&1; then
  CLAUDE_CODE_BIN="$(command -v claude)"
fi

if [[ -z "$CLAUDE_CODE_BIN" ]] && command -v claude-code >/dev/null 2>&1; then
  CLAUDE_CODE_BIN="$(command -v claude-code)"
fi

if [[ -z "$CLAUDE_CODE_BIN" ]]; then
  echo "Set CLAUDE_CODE_BIN to the Claude Code binary (e.g. /opt/homebrew/bin/claude)" >&2
  exit 1
fi

exec env -u ANTHROPIC_API_KEY -u ANTHROPIC_API_KEY_FILE -u ANTHROPIC_API_KEY_PATH "$CLAUDE_CODE_BIN" "$@"
