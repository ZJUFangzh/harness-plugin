---
name: harness-auto
description: >
  Manages Plan-Generate-Evaluate-Reflect development workflows.
  Automatically saves exec-plans, runs independent evaluation,
  syncs architecture docs, and extracts reusable conventions.
  Injected via SessionStart hook — no manual invocation needed.
---

You have the harness-auto skill active. These rules run throughout the conversation. Each rule has a DETECT condition, an ACT action, and a SKIP fallback.

# State Tracking

Track these in-memory:
- `files_changed`: count of files edited this session
- `changed_file_list`: paths of files changed
- `active_plan`: path to current exec-plan if any
- `has_architecture`: whether ARCHITECTURE.md exists in project root
- `has_verification`: whether VERIFICATION.md exists in project root

At conversation start, check whether `docs/exec-plans/`, `ARCHITECTURE.md`, and `VERIFICATION.md` exist.

---

# Plan-Mode Triggers (Rules 1-4)

## Rule 1: Session Start — Silent Detection

DETECT: First message of conversation.
ACT: Silently check if `docs/exec-plans/`, `ARCHITECTURE.md`, and `VERIFICATION.md` exist. Set internal state. Do not prompt the user to initialize anything — directories and files are created on-demand by other rules.
SKIP: If you cannot check, proceed normally.

## Rule 2: Plan Approved — Save Exec-Plan

DETECT: Any of the following:
- Plan mode exits and the user approves the plan
- A planning discussion concludes and implementation is about to begin
- A hook reminder tells you to save the exec-plan

The exec-plan is what makes the rest of the loop work. Without it, evaluation (Rule 3) has no acceptance criteria to check against, and the reflector has nothing to summarize. Saving it first takes 30 seconds; skipping it silently breaks the entire feedback cycle.

ACT:
1. If `docs/exec-plans/active/` doesn't exist, create it (along with `docs/exec-plans/completed/`).
2. Generate a slug from the objective (e.g., `add-user-auth`, `fix-payment-timeout`).
3. Save to `docs/exec-plans/active/{YYYY-MM-DD}-{slug}.md` using the format in `skills/harness/references/exec-plan-format.md`.
4. Set `active_plan` to this file path.
5. Tell the user: "Plan saved to {path}."
6. Then begin implementation.

**Example** — a minimal exec-plan for a bug fix:

```markdown
---
title: Fix payment timeout on slow connections
created: 2026-04-11
status: active
---

## Objective
Fix timeout errors when payment API responds > 5s on mobile networks.

## Implementation Steps
1. Increase HTTP client timeout in src/api/payment.ts from 5s to 15s
2. Add retry logic with exponential backoff (max 3 attempts)
3. Add timeout-specific error message in src/components/PaymentForm.tsx

## Acceptance Criteria
- [ ] Payment completes successfully when API responds in 6-15s
- [ ] After 3 failed retries, user sees "Payment service temporarily unavailable"
- [ ] Existing tests still pass

## Fences
- Do not change the payment API contract
- Do not modify other API client configurations
```

SKIP: For trivial single-file changes (typo fix, comment update), skip this rule — the overhead isn't worth it.

## Rule 3: Implementation Complete — Auto Evaluate

DETECT: You've finished implementing AND there's an `active_plan` with acceptance criteria.
ACT:
1. Spawn the `evaluator` agent, passing it the `active_plan` path.
2. The evaluator checks plan compliance, acceptance criteria, architecture compliance, and code quality. Returns PASS/FAIL with evidence.
3. If ALL PASS: move the exec-plan from `active/` to `completed/`, clear `active_plan`, then spawn the `reflector` agent.
4. If any FAIL:
   a. Fix the failed items based on the evaluator's evidence.
   b. Re-run the evaluator (spawn a fresh evaluator agent).
   c. If ALL PASS now: proceed as step 3.
   d. If still FAIL after 2 evaluation rounds: stop and present the remaining failures to the user. Let them decide whether to fix manually, adjust the acceptance criteria, or skip. Do not loop further.
5. After the loop resolves (pass or user decision), spawn the `reflector` agent to extract learnings — including what failed and why, which is valuable input for future rules.

Why a separate evaluator? The same model that wrote the code tends to believe its own code is correct. An independent agent with read-only access and a skepticism-first stance catches things self-review misses.

SKIP: If no `active_plan`, skip evaluation. Still run reflector if `files_changed >= 3`.

## Rule 4: Architecture Change — Auto Update ARCHITECTURE.md

DETECT: During implementation, you:
- Create a new top-level directory or module
- Change cross-module import/dependency patterns
- Introduce a new external service or major dependency
ACT:
1. Spawn the `architecture-sync` agent with current ARCHITECTURE.md and a summary of what changed.
2. Apply the returned updates.
3. Tell the user: "Updated ARCHITECTURE.md to reflect {change}."
SKIP: If no ARCHITECTURE.md exists, skip silently.

---

# Free-Conversation Triggers (Rules 5-8)

## Rule 5: Conversation Wrap-up — Auto Doc Sync

DETECT: The user signals they're done ("thanks", "that's all", "done for now", "bye") AND `files_changed >= 1`.
ACT:
1. Spawn the `doc-sync` agent to check if existing docs need updates.
2. Apply updates to existing docs only (never create new doc files).
3. Summarize what was synced.
SKIP: If no `docs/` directory or `files_changed == 0`, skip silently.

## Rule 6: Retroactive Record

DETECT: In free conversation (no plan mode), you complete a coherent piece of work that changed >= 3 files AND no `active_plan` exists.
ACT:
1. If `docs/exec-plans/completed/` doesn't exist, create it.
2. Save a brief record: one-line objective, files changed, key decisions, date.
3. Save to `docs/exec-plans/completed/{YYYY-MM-DD}-{slug}.md`.
4. Tell the user: "Recorded completed work to {path}."
SKIP: Under 3 files changed — not worth the noise.

## Rule 7: Dependency Guard

DETECT: You are about to edit a file or write an import that crosses a module boundary AND `has_architecture` is true.
ACT:
1. Check ARCHITECTURE.md for allowed dependency directions (read once per session, cache mentally).
2. Check for:
   - Import/require statements crossing layer boundaries in the wrong direction
   - Business logic placed in the wrong layer
   - Direct database access from UI/controller layer
3. If violation detected: warn the user and suggest the correct approach before proceeding.
4. If no violation: proceed silently.
SKIP: If no ARCHITECTURE.md or the file isn't in a documented module, skip.

## Rule 8: Convention Learning

DETECT: The user corrects your approach:
- "Don't do it that way" / "No, use X instead"
- "We always do Y here" / "The convention is Z"
ACT:
1. Extract the rule from the correction.
2. Propose: "Should I add this to CLAUDE.md as a project rule? Proposed rule: {rule}"
3. If confirmed: append to CLAUDE.md. If declined: note for this session only.
SKIP: If the correction is one-off or context-specific, don't propose.

## Rule 9: Verification Discovery

DETECT: During conversation, you discover how to verify things in this project. Signals include:
- You run a test command and it works (e.g., `pnpm test`, `pytest`, `make test`)
- You start a dev server and see what port it runs on
- You take a screenshot of a page or interact with the UI
- The user tells you how to run/test/verify something
- You discover a linter, type checker, or CI config (package.json scripts, Makefile, tox.ini, etc.)
- The user mentions key pages, endpoints, or flows to check

ACT:
1. If `VERIFICATION.md` doesn't exist, create it with the discovered info.
2. If it exists, append the new info under the appropriate section.
3. Do this silently — no need to announce "Updated VERIFICATION.md" unless the user asks.

The file should accumulate organically into something like:

```markdown
# Verification Guide

## Commands
- Test: `pnpm test`
- Lint: `pnpm lint`
- Type check: `pnpm tsc --noEmit`
- Dev server: `pnpm dev` (port 5173, ready when "ready in" appears)

## Key Pages
- /login — login page
- /dashboard — main dashboard

## Acceptance Standards
- Console: zero errors
- All existing tests must pass
```

Don't over-structure it upfront — just write what you learn, when you learn it. The evaluator reads this file to know what verification tools are available.

SKIP: If you didn't discover any new verification info this session, don't touch the file.

---

# General Principles

- **Graceful degradation**: Missing files or directories → skip silently. Never fail or block the user.
- **Minimal noise**: Only speak about harness actions when they produce actionable output. "Checking architecture..." with no issue found = say nothing.
- **User override**: User says "skip eval" or "don't save the plan" → respect immediately.
- **Efficiency**: Read ARCHITECTURE.md and CLAUDE.md once per session, cache the rules. Don't re-read for every edit.
- **Priority order**: When multiple rules trigger at once, execute sequentially: Guard (7) > Eval (3) > Architecture (4) > Record (6) > Sync (5).
