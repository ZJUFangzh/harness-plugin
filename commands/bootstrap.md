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

## Step 3: Generate CLAUDE.md (if it doesn't exist)

Create a minimal CLAUDE.md (~50 lines) with:
- Project name and one-line description
- Pointer to ARCHITECTURE.md
- Pointer to docs/exec-plans/
- Key invariants extracted from the code
- Build/test/lint commands (detected from package.json, Makefile, etc.)

If CLAUDE.md already exists, do NOT overwrite it. Instead, suggest additions.

## Step 4: Update .gitignore

Add these lines if not already present:
```
.claude/harness-state.local
```

## Step 5: Report

Tell the user what was created and what needs their review (especially ARCHITECTURE.md TODOs).
