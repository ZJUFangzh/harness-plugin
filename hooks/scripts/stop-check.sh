#!/usr/bin/env bash
# Harness plugin: stop/session-end hook
# Reminds about evaluation and doc sync if significant changes were made

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
STATE_FILE="$PROJECT_DIR/.claude/harness-state.local"

# Check if we have tracked changes
if [ ! -f "$STATE_FILE" ]; then
  exit 0
fi

COUNT=$(cat "$STATE_FILE" 2>/dev/null || echo "0")

# Clean up state file
rm -f "$STATE_FILE"

# Only remind if significant changes were made
if [ "$COUNT" -ge 3 ]; then
  REMINDERS=""

  # Check if there's an unevaluated active plan
  if [ -d "$PROJECT_DIR/docs/exec-plans/active" ]; then
    ACTIVE=$(find "$PROJECT_DIR/docs/exec-plans/active" -name "*.md" -type f 2>/dev/null | wc -l | tr -d ' ')
    if [ "$ACTIVE" -gt 0 ]; then
      REMINDERS="$REMINDERS active exec-plan(s) not yet evaluated;"
    fi
  fi

  # Check if docs might need syncing
  if [ -d "$PROJECT_DIR/docs" ]; then
    REMINDERS="$REMINDERS docs may need syncing;"
  fi

  if [ -n "$REMINDERS" ]; then
    echo "[Harness] $COUNT files changed this session. Note:$REMINDERS"
  fi
fi

exit 0
