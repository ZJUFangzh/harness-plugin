#!/usr/bin/env bash
# Harness plugin: post-edit tracking hook
# Tracks file changes for progressive self-check and eval triggers
# Runs after Write/Edit tool calls

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
STATE_FILE="$PROJECT_DIR/.claude/harness-state.local"

# Ensure state directory exists
mkdir -p "$PROJECT_DIR/.claude"

# Read the tool input from stdin to get the edited file path
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"file_path"[[:space:]]*:[[:space:]]*"//' | sed 's/"$//' 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Initialize state file if needed
if [ ! -f "$STATE_FILE" ]; then
  echo "0" > "$STATE_FILE"
fi

# Increment counter
COUNT=$(cat "$STATE_FILE" 2>/dev/null || echo "0")
COUNT=$((COUNT + 1))
echo "$COUNT" > "$STATE_FILE"

# Detect architecture-relevant changes (new directories)
DIR_NAME=$(dirname "$FILE_PATH")
if [ ! -d "$DIR_NAME" ] && [ -f "$PROJECT_DIR/ARCHITECTURE.md" ]; then
  echo "[Harness] New directory created: $DIR_NAME — may need ARCHITECTURE.md update"
fi

# No output = silent tracking (normal case)
exit 0
