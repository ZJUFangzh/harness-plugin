---
description: Initialize harness documentation structure for this project
---

Initialize the harness documentation structure for this project. Follow these steps:

## Step 1: Create Directory Structure

Create these directories if they don't exist:
- `docs/exec-plans/active/`
- `docs/exec-plans/completed/`
- `docs/eval-reports/`
- `docs/reflections/`

## Step 2: Generate ARCHITECTURE.md

Scan the project codebase to understand its structure:

1. List all top-level directories and their purpose
2. Identify module boundaries (what depends on what)
3. Identify the tech stack (languages, frameworks, key dependencies)
4. Identify layering patterns (UI/controller/service/repo/model etc.)

Generate an ARCHITECTURE.md with these sections:
- **Overview**: One paragraph about what this project does
- **Tech Stack**: Languages, frameworks, key dependencies
- **Module Map**: Each top-level module/directory with its responsibility
- **Dependency Rules**: Which modules can depend on which (and which cannot)
- **Conventions**: Any patterns you can infer from the existing code

Mark anything you're unsure about with `<!-- TODO: needs human confirmation -->`.

## Step 3: Set up CLAUDE.md

**If CLAUDE.md doesn't exist**, create a minimal one (~50 lines) with:
- Project name and one-line description
- Pointer to ARCHITECTURE.md
- Pointer to VERIFICATION.md
- Pointer to docs/exec-plans/
- Key invariants extracted from the code
- Build/test/lint commands (detected from package.json, Makefile, etc.)

**If CLAUDE.md already exists**, check that it contains pointers to the harness docs. If any are missing, append them:
- `See ARCHITECTURE.md for project structure and dependency rules`
- `See VERIFICATION.md for test/lint/dev commands and verification guide`
- `See docs/exec-plans/ for task plans and history`

Do NOT overwrite existing content — only append missing pointers.

## Step 4: Generate VERIFICATION.md (if it doesn't exist)

Scan the project to discover verification tools:

1. Check `package.json` scripts for test/lint/build/dev commands
2. Look for `Makefile`, `pytest.ini`, `tox.ini`, `.github/workflows/` for CI commands
3. Detect dev server configuration (port, framework)
4. Note any existing test directories

Create a `VERIFICATION.md` with discovered info. This file will be updated automatically as Claude learns more about the project during development (Rule 9). Mark anything you're guessing about with `<!-- TODO: verify -->`.

## Step 5: Update .gitignore

Add these lines if not already present:
```
.claude/harness-state.local
```

## Step 6: Report

Tell the user what was created and what needs their review (especially ARCHITECTURE.md and VERIFICATION.md TODOs).
