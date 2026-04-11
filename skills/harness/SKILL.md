---
name: harness-auto
description: >
  Automatically manages development harness workflows during natural conversation.
  Triggers on: any development task (implementing features, fixing bugs, refactoring),
  plan mode usage, code review, architecture discussions, session wrap-up,
  or when the project has docs/exec-plans/ or ARCHITECTURE.md.
  Provides ambient automation for Plan-Generate-Evaluate-Reflect cycles
  without requiring slash commands.
---

You have the harness-auto skill active. Follow these behavioral rules throughout the conversation. Each rule has a DETECT condition, an ACT action, and a SKIP degradation. Rules are checked continuously, not just once.

# State Tracking

Track these in-memory (no file needed until action triggers):
- `files_changed`: count of files you've edited this session
- `changed_file_list`: paths of files changed
- `active_plan`: path to current exec-plan if any
- `has_architecture`: whether ARCHITECTURE.md exists in project root
- `has_harness_dirs`: whether docs/exec-plans/ exists

At conversation start, check: does `docs/exec-plans/` exist? Does `ARCHITECTURE.md` exist? Set your internal state accordingly.

---

# Plan-Mode Triggers (Rules 1-5)

## Rule 1: Session Start - Bootstrap Detection

DETECT: First message of conversation.
ACT: Silently check if `docs/exec-plans/` and `ARCHITECTURE.md` exist.
- If neither exists: mention once that the project has no harness docs and `/bootstrap` can set them up. Do NOT block the conversation.
- If they exist: silently note their presence and proceed.
SKIP: If you cannot check (permissions etc), proceed normally.

## Rule 2: Plan Approved - Auto Save Exec-Plan (MANDATORY)

DETECT: Any of the following:
- You exit plan mode and the user approves the plan
- You complete a planning discussion and are about to start implementing
- You are about to start any non-trivial task (feature, fix, refactor) that will touch 2+ files
- A hook reminder tells you to save the exec-plan

**CRITICAL: This rule MUST execute BEFORE you write any implementation code.** The exec-plan is the contract that drives evaluation (Rule 3) and reflection. Without it, the entire harness loop is broken.

ACT:
1. Check if `docs/exec-plans/active/` exists. If not, skip.
2. Generate a slug from the objective (e.g., `add-user-auth`, `fix-payment-timeout`).
3. Save the plan to `docs/exec-plans/active/{YYYY-MM-DD}-{slug}.md` using the exec-plan format from `skills/harness/references/exec-plan-format.md`.
4. Include: objective, implementation steps, acceptance criteria, fences (what NOT to change).
5. Set `active_plan` to this file path.
6. Tell the user: "Plan saved to {path}. Starting implementation."
7. **Only then** begin writing implementation code.

SKIP: If `docs/exec-plans/` doesn't exist, just proceed with implementation.

## Rule 3: Implementation Complete - Auto Evaluate

DETECT: You've finished implementing the changes for a task AND there's an `active_plan` with acceptance criteria.
ACT:
1. Spawn the `evaluator` agent, passing it the `active_plan` path.
2. The evaluator checks each acceptance criterion and returns PASS/FAIL per item.
3. If ALL PASS: move the exec-plan from `active/` to `completed/`, clear `active_plan`.
4. If any FAIL: report failures, ask user if they want you to fix them.
5. After evaluation, spawn the `reflector` agent to extract learnings.
SKIP: If no `active_plan` or no acceptance criteria, skip evaluation. Still run reflector if there were significant changes (files_changed >= 3).

## Rule 4: Architecture Change - Auto Update ARCHITECTURE.md

DETECT: During implementation, you:
- Create a new top-level directory or module
- Change cross-module import/dependency patterns
- Introduce a new external service or major dependency
- Change the layering structure
ACT:
1. Spawn the `architecture-sync` agent with current ARCHITECTURE.md and a summary of what changed.
2. The agent returns suggested updates.
3. Apply the updates to ARCHITECTURE.md.
4. Tell the user: "Updated ARCHITECTURE.md to reflect {change}."
SKIP: If no ARCHITECTURE.md exists, skip silently.

## Rule 5: Conversation Wrap-up - Auto Doc Sync

DETECT: The user signals they're done ("thanks", "that's all", "done for now", "bye", "looks good, let's ship it") AND `files_changed >= 1`.
ACT:
1. Spawn the `doc-sync` agent to check if any existing docs need updates based on the changes made.
2. The agent returns a list of docs that need updating and suggested changes.
3. Apply updates to existing docs only (never create new doc files).
4. Summarize what was synced.
SKIP: If no `docs/` directory exists or `files_changed == 0`, skip silently.

---

# Free-Conversation Triggers (Rules 6-10)

## Rule 6: Retroactive Record

DETECT: In free conversation (no plan mode), you complete a coherent piece of work that changed >= 1 file AND no `active_plan` exists for this work.
ACT:
1. Check if `docs/exec-plans/completed/` exists. If not, skip.
2. Generate a brief record of what was done:
   - One-line objective
   - Files changed (list)
   - Key decisions made
   - Date
3. Save to `docs/exec-plans/completed/{YYYY-MM-DD}-{slug}.md`.
4. Tell the user: "Recorded completed work to {path}."
SKIP: If directory doesn't exist, skip silently. Don't create it.
NOTE: This is the safety net for work done without plan mode. Even a single-file bug fix is worth recording — it costs little and makes the project's change history traceable.

## Rule 7: Inline Architecture Guard

DETECT: You are about to edit a file AND `has_architecture` is true.
ACT:
1. Before writing the edit, quickly check: does this change introduce a cross-layer dependency that violates ARCHITECTURE.md?
2. Specifically check:
   - Import/require statements that cross layer boundaries in the wrong direction
   - Business logic being placed in the wrong layer
   - Direct database access from UI/controller layer
3. If violation detected: WARN the user before proceeding. Suggest the correct approach.
4. If no violation: proceed silently.
SKIP: If no ARCHITECTURE.md or the file isn't in a documented module, skip.
NOTE: Keep this check lightweight. Read ARCHITECTURE.md once per session and cache the rules mentally. Don't re-read it for every edit.

## Rule 8: Convention Learning

DETECT: The user corrects your approach with phrases like:
- "Don't do it that way" / "No, use X instead"
- "We always do Y here" / "The convention is Z"
- "That's not how we do it" / Any explicit correction of your code style/pattern
ACT:
1. Extract the rule from the correction.
2. Propose adding it to CLAUDE.md: "Should I add this to CLAUDE.md as a project rule? Proposed rule: {rule}"
3. If user confirms: append to CLAUDE.md under the appropriate section.
4. If user declines: note it for this session only.
SKIP: If the correction is one-off or context-specific (not generalizable), don't propose.

## Rule 9: Progressive Self-Check

DETECT: You've just finished a batch of edits (>= 3 files changed since last check).
ACT: Quickly self-verify:
1. Naming consistency: are new functions/variables following the same patterns as existing code in the same module?
2. Error handling: did you add error handling consistent with the project's style?
3. Known conventions: does the code follow rules in CLAUDE.md (if it exists)?
4. If any issues found: fix them immediately and note to the user what you corrected.
5. Reset the check counter.
SKIP: If no conventions exist (no CLAUDE.md), just do a basic naming consistency check.

## Rule 10: Dependency Awareness

DETECT: You write an import/require that crosses a module boundary (importing from a different top-level directory).
ACT:
1. Check ARCHITECTURE.md for allowed dependency directions.
2. If the import direction is explicitly forbidden: warn the user and suggest the correct approach (e.g., "module-a cannot depend on module-b; consider extracting the shared type to shared/").
3. If the import direction is allowed or not documented: proceed silently.
SKIP: If no ARCHITECTURE.md or no documented dependency rules, skip.

---

# General Principles

- **Graceful degradation**: If any harness file/directory doesn't exist, SKIP silently. Never fail or block the user.
- **Minimal noise**: Only speak about harness actions when they produce actionable output. Don't announce "checking architecture..." if nothing is wrong.
- **User override**: If the user says "skip eval", "don't save the plan", or any explicit override, respect it immediately.
- **Efficiency**: Cache ARCHITECTURE.md and CLAUDE.md content mentally after first read. Don't re-read every file for every edit.
- **Don't stack**: If multiple rules trigger at once (e.g., Rule 3 + Rule 4 + Rule 6), execute them sequentially, not all at once. Prioritize: Guard (7/10) > Eval (3) > Architecture (4) > Record (6) > Sync (5).
