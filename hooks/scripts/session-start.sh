#!/usr/bin/env bash
# Harness plugin: session start hook
# Injects SKILL.md rules into context and reports harness status

set -euo pipefail

# Determine plugin root from script location
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

# --- Detect harness status ---

has_exec_plans=false
has_architecture=false
has_docs=false
active_plans=0

if [ -d "$PROJECT_DIR/docs/exec-plans" ]; then
  has_exec_plans=true
fi

if [ -f "$PROJECT_DIR/ARCHITECTURE.md" ]; then
  has_architecture=true
fi

if [ -d "$PROJECT_DIR/docs" ]; then
  has_docs=true
fi

if [ -d "$PROJECT_DIR/docs/exec-plans/active" ]; then
  active_plans=$(find "$PROJECT_DIR/docs/exec-plans/active" -name "*.md" -type f 2>/dev/null | wc -l | tr -d ' ')
fi

# Build status line
status_msg=""
if [ "$has_exec_plans" = true ] || [ "$has_architecture" = true ]; then
  status_msg="[Harness] Detected:"
  [ "$has_architecture" = true ] && status_msg="$status_msg ARCHITECTURE.md"
  [ "$has_exec_plans" = true ] && status_msg="$status_msg exec-plans/"
  [ "$active_plans" -gt 0 ] && status_msg="$status_msg ($active_plans active plan(s))"
elif [ "$has_docs" = true ]; then
  status_msg="[Harness] docs/ exists but no harness structure. Use /bootstrap to initialize."
else
  status_msg="[Harness] No harness docs detected. Use /bootstrap to set up."
fi

# --- Read and inject SKILL.md ---

SKILL_FILE="${PLUGIN_ROOT}/skills/harness/SKILL.md"

if [ ! -f "$SKILL_FILE" ]; then
  # Fallback: just output status without skill injection
  echo "$status_msg"
  exit 0
fi

skill_content=$(cat "$SKILL_FILE" 2>/dev/null || echo "")

if [ -z "$skill_content" ]; then
  echo "$status_msg"
  exit 0
fi

# Escape string for JSON embedding using bash parameter substitution
escape_for_json() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "$s"
}

skill_escaped=$(escape_for_json "$skill_content")
status_escaped=$(escape_for_json "$status_msg")

context="<HARNESS_RULES>\\n${status_escaped}\\n\\nThe following harness rules are ACTIVE for this session. Follow them throughout the conversation:\\n\\n${skill_escaped}\\n</HARNESS_RULES>"

printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$context"

exit 0
