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
