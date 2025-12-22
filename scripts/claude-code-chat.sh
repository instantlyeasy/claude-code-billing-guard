#!/usr/bin/env bash
set -euo pipefail

# Recovery configuration
RECOVERY_DIR="$HOME/.claude-recovery"
RECOVERY_FILE="$RECOVERY_DIR/recovery-state.json"
MAX_RESTARTS="${CLAUDE_MAX_RESTARTS:-3}"
RESTART_DELAY="${CLAUDE_RESTART_DELAY:-2}"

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

# Function to check if recovery is needed (context overflow occurred)
check_recovery_needed() {
  if [[ -f "$RECOVERY_FILE" ]]; then
    # Check if file is recent (within last 2 minutes)
    if [[ "$(find "$RECOVERY_FILE" -mmin -2 2>/dev/null)" ]]; then
      return 0  # Recovery needed
    fi
  fi
  return 1  # No recovery needed
}

# Auto-restart loop for context overflow recovery
restart_count=0
while true; do
  # Run claude-code (not exec, so we can check afterward)
  set +e
  env -u ANTHROPIC_API_KEY -u ANTHROPIC_API_KEY_FILE -u ANTHROPIC_API_KEY_PATH "$CLAUDE_CODE_BIN" "$@"
  exit_code=$?
  set -e

  # Check if we need to restart due to context overflow
  if check_recovery_needed; then
    restart_count=$((restart_count + 1))

    if [[ $restart_count -ge $MAX_RESTARTS ]]; then
      echo ""
      echo "⚠️  Max restarts ($MAX_RESTARTS) reached. Recovery state preserved at $RECOVERY_FILE"
      echo "   Run this script again to continue manually."
      exit $exit_code
    fi

    echo ""
    echo "🔄 Context overflow detected. Auto-restarting session ($restart_count/$MAX_RESTARTS)..."
    echo "   Recovery context will be loaded automatically."
    sleep "$RESTART_DELAY"

    # Clear args for restart - the SessionStart hook will provide context
    set -- "--resume"
  else
    # Normal exit, no recovery needed
    exit $exit_code
  fi
done
