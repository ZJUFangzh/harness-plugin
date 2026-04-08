#!/usr/bin/env bash
# Harness plugin: session start hook
# Checks if harness docs exist and reports status via system message

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

has_exec_plans=false
has_architecture=false
has_docs=false
active_plans=0

# Check for harness directories
if [ -d "$PROJECT_DIR/docs/exec-plans" ]; then
  has_exec_plans=true
fi

if [ -f "$PROJECT_DIR/ARCHITECTURE.md" ]; then
  has_architecture=true
fi

if [ -d "$PROJECT_DIR/docs" ]; then
  has_docs=true
fi

# Count active exec-plans
if [ -d "$PROJECT_DIR/docs/exec-plans/active" ]; then
  active_plans=$(find "$PROJECT_DIR/docs/exec-plans/active" -name "*.md" -type f 2>/dev/null | wc -l | tr -d ' ')
fi

# Build status message
if [ "$has_exec_plans" = true ] || [ "$has_architecture" = true ]; then
  msg="[Harness] Detected:"
  [ "$has_architecture" = true ] && msg="$msg ARCHITECTURE.md"
  [ "$has_exec_plans" = true ] && msg="$msg exec-plans/"
  [ "$active_plans" -gt 0 ] && msg="$msg ($active_plans active plan(s))"
  echo "$msg"
elif [ "$has_docs" = true ]; then
  echo "[Harness] docs/ exists but no harness structure. Use /bootstrap to initialize."
else
  echo "[Harness] No harness docs detected. Use /bootstrap to set up."
fi
