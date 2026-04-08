# Evaluation Criteria Reference

The evaluator agent uses this rubric when assessing implementations.

## Scoring

- **PASS**: Criterion is fully met. Evidence is clear and verifiable.
- **PARTIAL**: Criterion is partially met. Some aspects work, others don't.
- **FAIL**: Criterion is not met, or cannot be verified.

Default to FAIL when uncertain. "It looks right" is not PASS.

## Verification Methods

| Criterion Type | How to Verify |
|---------------|---------------|
| "File X exists" | Glob for the file |
| "Function Y does Z" | Read the function, trace the logic |
| "Tests pass" | Run the test command |
| "No regressions" | Run full test suite |
| "API returns X" | Check handler + response shape |
| "Error handling for X" | Read error paths in the code |
| "Follows pattern Y" | Grep for the pattern across changed files |

## AI Code Smell Checklist

Check for these common AI-generated code issues:

1. **Over-abstraction**: Unnecessary wrapper functions, factory patterns for single implementations, abstraction layers with one user.
2. **Defensive paranoia**: try/catch around operations that can't throw, null checks on non-nullable values, redundant type checks.
3. **Copy-paste drift**: Same logic duplicated across files with minor variations.
4. **Dead code**: Functions defined but never called, imports never used, commented-out code blocks.
5. **Unnecessary comments**: Comments that restate what the code already says.
6. **Feature creep**: Code that goes beyond what the exec-plan specified.

## Report Format

```
| # | Criterion | Result | Evidence |
|---|-----------|--------|----------|
| 1 | {text} | PASS | {file:line or test output} |
| 2 | {text} | FAIL | {what's wrong, where} |
```
