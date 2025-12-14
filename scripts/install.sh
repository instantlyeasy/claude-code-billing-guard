#!/usr/bin/env bash
set -euo pipefail

# Dead-simple installer: writes the two wrappers to ~/.local/bin (override with TARGET_DIR).
# Uninstall with --uninstall to remove the installed wrappers only.

TARGET_DIR="${TARGET_DIR:-"$HOME/.local/bin"}"

install_claude() {
  cat <<'EOF' >"$TARGET_DIR/claude-code-chat"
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
EOF
  chmod +x "$TARGET_DIR/claude-code-chat"
}

install_opcode() {
  cat <<'EOF' >"$TARGET_DIR/opcode-chat"
#!/usr/bin/env bash
set -euo pipefail

# Allow override for non-standard installs
OPCODE_BIN="${OPCODE_BIN:-}"

if [[ -z "$OPCODE_BIN" ]] && command -v opcode >/dev/null 2>&1; then
  OPCODE_BIN="$(command -v opcode)"
fi

if [[ -z "$OPCODE_BIN" ]]; then
  candidates=(
    "/Applications/opcode.app/Contents/MacOS/opcode"
    "/Applications/Opcode.app/Contents/MacOS/opcode"
    "$HOME/Applications/opcode.app/Contents/MacOS/opcode"
    "$HOME/Applications/Opcode.app/Contents/MacOS/opcode"
  )
  for path in "${candidates[@]}"; do
    if [[ -x "$path" ]]; then
      OPCODE_BIN="$path"
      break
    fi
  done
fi

if [[ -z "$OPCODE_BIN" ]]; then
  echo "Set OPCODE_BIN to the opcode binary (…/Contents/MacOS/opcode)" >&2
  exit 1
fi

exec env -u ANTHROPIC_API_KEY -u ANTHROPIC_API_KEY_FILE -u ANTHROPIC_API_KEY_PATH "$OPCODE_BIN" "$@"
EOF
  chmod +x "$TARGET_DIR/opcode-chat"
}

uninstall() {
  rm -f "$TARGET_DIR/claude-code-chat" "$TARGET_DIR/opcode-chat"
  echo "Removed $TARGET_DIR/claude-code-chat and $TARGET_DIR/opcode-chat"
}

main() {
  if [[ "${1:-}" == "--uninstall" ]]; then
    uninstall
    exit 0
  fi

  mkdir -p "$TARGET_DIR"
  install_claude
  install_opcode

  echo "Installed wrappers to $TARGET_DIR:"
  echo "  claude-code-chat"
  echo "  opcode-chat"
  echo
  echo "To uninstall: TARGET_DIR=\"$TARGET_DIR\" bash scripts/install.sh --uninstall"
}

main "$@"
