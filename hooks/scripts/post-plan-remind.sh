#!/usr/bin/env bash
# Harness plugin: PostToolUse hook for ExitPlanMode
# Reminds Claude to save exec-plan before starting implementation

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

# Only remind if harness dirs exist
if [ ! -d "$PROJECT_DIR/docs/exec-plans/active" ]; then
  exit 0
fi

# Inject reminder into Claude's context
printf '{"additionalContext":"[Harness] Plan approved. You MUST save the exec-plan to docs/exec-plans/active/{YYYY-MM-DD}-{slug}.md NOW, before writing any implementation code. Follow the format in skills/harness/references/exec-plan-format.md. This is required for the evaluation loop to work."}\n'

exit 0
