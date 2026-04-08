---
description: Manually trigger evaluation of current implementation against active exec-plan
---

Manually run the evaluator on the current active exec-plan.

## Process

1. Check `docs/exec-plans/active/` for active plans.
   - If none exist, tell the user there's nothing to evaluate.
   - If multiple exist, list them and ask which to evaluate.

2. Spawn the `evaluator` agent with the selected exec-plan path.

3. Display the evaluation results.

4. If all criteria PASS:
   - Ask if the user wants to mark the plan as complete (move to `completed/`).

5. If any criteria FAIL:
   - List the failures.
   - Ask if the user wants to fix them now.

6. Optionally spawn the `reflector` agent to extract learnings.
