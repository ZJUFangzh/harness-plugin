---
description: Show current harness state and health
---

Display the current harness status for this project.

## Check and Report

1. **Harness Structure**:
   - Does `ARCHITECTURE.md` exist? Last modified date.
   - Does `CLAUDE.md` exist? Line count.
   - Does `docs/exec-plans/` exist?

2. **Active Plans**:
   - List all files in `docs/exec-plans/active/` with their titles.
   - For each, show creation date and acceptance criteria count.

3. **Recent Completions**:
   - List last 5 files in `docs/exec-plans/completed/`.

4. **Recent Evaluations**:
   - List last 3 files in `docs/eval-reports/`.

5. **Health Indicators**:
   - CLAUDE.md line count (warn if > 150 lines).
   - ARCHITECTURE.md freshness (warn if not modified in > 30 days while code has changed).
   - Any active plans older than 7 days (may be stale).

Format as a clean status dashboard.
