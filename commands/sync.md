---
description: Sync documentation with recent code changes
---

Synchronize all harness documentation with the current state of the code. Use this after free-form development sessions.

## Process

1. **Scan changes**: Run `git diff` and `git status` to see what changed.

2. **Check ARCHITECTURE.md**: Spawn `architecture-sync` agent to detect structural drift.
   - Apply updates if any.

3. **Check other docs**: Spawn `doc-sync` agent to check if README, CHANGELOG, or other docs need updates.
   - Apply updates to existing docs only.

4. **Check CLAUDE.md**: Verify that rules in CLAUDE.md still match reality.
   - Flag any rules that reference files/patterns that no longer exist.

5. **Check exec-plans**: If there are active plans that match completed work, offer to move them to `completed/`.

6. **Report**: Summarize everything that was updated and anything that needs manual attention.
