# Exec-Plan Format Reference

When saving an exec-plan, use this format:

```markdown
---
title: {descriptive title}
created: {YYYY-MM-DD}
status: active | completed
---

# {Title}

## Objective
{One or two sentences: what are we building and why}

## Context
{Brief background: what prompted this, relevant prior art, user requirements}

## Implementation Steps
1. {Step with specific file/module targets}
2. {Step}
3. {Step}

## Acceptance Criteria
- [ ] {Verifiable criterion — can be checked by reading code or running tests}
- [ ] {Criterion}
- [ ] {Criterion}

## Fences (Do NOT Touch)
- {File or interface that must not be modified}
- {Constraint that must be preserved}

## Architecture Decisions
- {Decision}: {chosen approach} — because {reason}
```

## Guidelines

- **Objective**: Why, not how. One or two sentences max.
- **Steps**: File-level granularity. "Add handler in src/api/routes.ts" not "implement the feature".
- **Acceptance Criteria**: Must be verifiable without human judgment. "Tests pass" is good. "Code is clean" is not.
- **Fences**: Explicit list of what to avoid changing. Critical for old codebases.
- **Architecture Decisions**: Only decisions that have alternatives. "Use React" is obvious; "Use server components over client for this page because..." is useful.

## Naming Convention

`{YYYY-MM-DD}-{slug}.md`

Examples:
- `2026-04-08-add-user-auth.md`
- `2026-04-08-fix-payment-timeout.md`
- `2026-04-08-refactor-db-layer.md`
