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

4. **Check VERIFICATION.md**: If it exists, verify entries are still accurate.
   - Do listed commands still work? (quick check: does the script/binary exist)
   - Are listed ports/pages still correct?
   - Remove entries for tools/commands that no longer exist.

5. **Check CLAUDE.md**: Verify rules and check for bloat.
   - Flag rules that reference files/patterns that no longer exist → suggest removing.
   - Find duplicate rules (different wording, same intent) → suggest merging.
   - Find conflicting rules (A says do X, B says don't do X) → flag for user.
   - Find overly specific rules (only relevant to one past task, not generalizable) → suggest removing.
   - If CLAUDE.md exceeds 100 lines, warn and suggest trimming low-value entries.

6. **Check exec-plans**: If there are active plans that match completed work, offer to move them to `completed/`.

7. **Report**: Summarize everything that was updated and anything that needs manual attention. Specifically call out:
   - Docs updated
   - Rules removed or merged (with reason)
   - Items that need the user's decision
