---
plan: {{exec-plan path}}
date: {{YYYY-MM-DD}}
result: {{PASS | PARTIAL | FAIL}}
---

# Evaluation Report: {{Plan Title}}

## Summary
**Overall Result**: {{PASS | PARTIAL | FAIL}}
**Criteria**: {{X}}/{{Y}} passed

## Criteria Assessment

| # | Criterion | Result | Evidence |
|---|-----------|--------|----------|
| 1 | {{criterion text}} | {{PASS/PARTIAL/FAIL}} | {{file:line or test output}} |

## Test Results
{{Test command output, or "No tests found"}}

## Code Quality Check
- [ ] No over-abstraction
- [ ] No defensive paranoia
- [ ] No copy-paste drift
- [ ] No dead code
- [ ] No feature creep beyond plan scope

## Issues Found
{{List issues, or "None"}}

## Recommendations
{{Actionable next steps, or "None — ready to ship"}}
