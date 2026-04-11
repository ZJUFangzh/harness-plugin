# Harness Plugin for Claude Code

[中文版](./README_CN.md)

A Claude Code plugin that automates Plan-Generate-Evaluate-Reflect development workflows through natural conversation.

## Why Harness

Harness = **all constraints that make Agent output controllable**.

AI Agents have three fundamental problems:

1. **Self-evaluation is unreliable** — Agents tend to rate their own output highly. Letting an agent review itself is like letting a student grade their own exam.
2. **Context is a scarce resource** — Anything the agent cannot access at runtime "doesn't exist", and a bloated instruction file crowds out what actually matters.
3. **Agents reproduce existing patterns** — Including bad ones. If anti-patterns exist in the repo, the agent will faithfully replicate them.

Harness addresses these through two layers:

**Static Harness (how the agent understands the project):** CLAUDE.md as a map not an encyclopedia, ARCHITECTURE.md defining the structural skeleton, exec-plans as acceptance contracts for each task.

**Dynamic Harness (how to make the agent do the right thing):** Independent Evaluator Agent to counter self-evaluation bias, progressive disclosure for context management, convention learning to correct bad patterns.

> Every component in a harness encodes an assumption about what the model can't do on its own — worth pressure-testing as models evolve.

## Core Concept

This plugin embeds harness behaviors into natural conversation, covering all development modes:

- Plan mode completes → **Auto-save exec-plan**
- Implementation done → **Independent Agent evaluation (separation of evaluation and execution)**
- Architecture changes → **Auto-update ARCHITECTURE.md**
- User corrects approach → **Auto-extract as rules, correcting bad patterns**
- Conversation ends → **Auto-sync docs, ensuring knowledge is preserved**

## Installation

### Option 1: Plugin Marketplace (Recommended)

In Claude Code, register the marketplace and install:

```bash
/plugin marketplace add ZJUFangzh/harness-plugin
/plugin install harness@harness-marketplace
```

To update:

```bash
/plugin update harness
```

### Option 2: Manual Copy to ~/.claude/

```bash
git clone https://github.com/ZJUFangzh/harness-plugin.git
cd harness-plugin

# Copy agents
cp -r agents/* ~/.claude/agents/

# Copy commands
cp -r commands/* ~/.claude/commands/

# Copy skill
cp -r skills/harness ~/.claude/skills/

# Copy hooks config to ~/.claude/hooks.json
# (requires manual merge if you have existing hooks)
cp hooks/hooks.json ~/.claude/hooks.json
```

## Quick Start

### 1. Initialize Project Harness

Navigate to your project directory and run:

```
/bootstrap
```

This creates:
- `ARCHITECTURE.md` — Project architecture doc (auto-generated from code scan)
- `docs/exec-plans/active/` — Active task plans
- `docs/exec-plans/completed/` — Completed task records
- `docs/eval-reports/` — Evaluation reports
- `docs/reflections/` — Lessons learned

### 2. Develop Normally, Harness Runs Automatically

After initialization, all harness behaviors trigger automatically during natural conversation:

**With Plan Mode:**
```
You: "Add a user authentication feature"
Claude: [enters plan mode, designs approach]
You: [approves plan]
Claude: [auto-saves exec-plan → implements code → auto-evaluates → auto-reflects]
```

**Free-form Development:**
```
You: "Update the login page styles"
Claude: [edits code, auto-checks architecture compliance]
Claude: [auto self-checks after 3+ files changed]
You: "Don't use inline styles here, we use Tailwind"
Claude: "Got it. Want me to add this to CLAUDE.md as a project rule?"
```

**Ending a Session:**
```
You: "Alright, thanks"
Claude: [auto-syncs docs, reports what was updated]
```

## 10 Auto-Trigger Rules

### Plan-Mode Triggers (Rules 1-5)

| # | Trigger | Auto Action |
|---|---------|-------------|
| 1 | Session start | Detect if harness exists, suggest bootstrap |
| 2 | Plan approved | Auto-save as exec-plan .md file |
| 3 | Implementation complete | Auto-evaluate acceptance criteria, generate report |
| 4 | Architecture change | Auto-update ARCHITECTURE.md |
| 5 | Conversation end | Auto-sync all docs |

### Free-Conversation Triggers (Rules 6-10)

| # | Trigger | Auto Action |
|---|---------|-------------|
| 6 | Feature completed in free chat | Auto-generate retroactive record |
| 7 | About to edit a file | Auto-check architecture compliance |
| 8 | User corrects approach | Extract as CLAUDE.md rule suggestion |
| 9 | 3+ files changed | Auto progressive self-check |
| 10 | Cross-module import | Check if dependency direction is allowed |

## Manual Commands (Fallback)

When auto-triggers aren't enough:

| Command | Purpose |
|---------|---------|
| `/bootstrap` | Initialize project harness structure |
| `/eval` | Manually trigger evaluation |
| `/sync` | Manually sync documentation |
| `/status` | View harness status |

## 4 Agents

| Agent | Responsibility |
|-------|---------------|
| `evaluator` | Evaluates implementation against acceptance criteria, returns PASS/FAIL |
| `reflector` | Extracts reusable lessons, suggests CLAUDE.md updates |
| `architecture-sync` | Detects and updates ARCHITECTURE.md |
| `doc-sync` | Syncs existing docs (updates only, never creates) |

## Self-Verification Closed Loop

The plugin's core architecture is a **Generate-Evaluate-Reflect closed loop**, inspired by GANs (Generative Adversarial Networks):

```
                ┌─────────────────────────────────────┐
                │                                     │
  Plan ──→ Generate ──→ Evaluate ──→ Pass? ──→ Reflect ──→ Update Rules
               ↑              │        │
               │              │       Fail
               │              ↓        │
               └──── Fix w/ Feedback ──┘
```

**Why must evaluation be separated from execution?**

Agents tend to believe their own code is correct when self-evaluating. This plugin uses an independent `evaluator` agent for verification — it has read-only access, checks each acceptance criterion, and defaults to FAIL when it cannot verify. This is far more effective than asking the Generator to self-critique.

**Four key nodes in the loop:**

1. **Plan → Acceptance Contract**: An exec-plan is not just a plan — it's a contract between Generator and Evaluator defining "what counts as done"
2. **Evaluate → Adversarial Verification**: Independent agent, read-only access, skepticism-first, evidence-driven
3. **Reflect → Lesson Extraction**: After each cycle, extract reusable rules to prevent recurring issues
4. **Convention Learning → Pattern Correction**: Every user correction is an opportunity to fix agent bad patterns, auto-extracted as project rules

**Anti-Corruption and Entropy Management:**

> Technical debt is like a high-interest loan: paying it off in frequent small installments is always better than letting it accumulate for one painful settlement.

- Architecture guard intercepts violations before coding, not after
- Dependency awareness checks every cross-module import direction
- Progressive self-check triggers automatically after every 3 file changes
- Doc sync ensures knowledge doesn't rot from "forgot to update"

## Graceful Degradation

The plugin follows a **graceful degradation** strategy:

- No `ARCHITECTURE.md` → Skip architecture checks
- No `docs/exec-plans/` → Skip plan saving
- No `docs/` → Skip doc sync
- Hook scripts fail → Silently ignore, never block conversation
- User says "skip" → Respect immediately

**Projects without initialized harness are completely unaffected.**

## File Structure

```
harness-plugin/
├── package.json                 # Package info
├── .claude-plugin/
│   ├── plugin.json              # Plugin manifest
│   └── marketplace.json         # Marketplace definition
├── skills/
│   └── harness/
│       ├── SKILL.md             # Core: 10 auto-trigger behavioral rules
│       └── references/
│           ├── exec-plan-format.md   # Exec-plan format spec
│           └── eval-criteria.md      # Evaluation criteria
├── agents/
│   ├── evaluator.md             # Implementation evaluator
│   ├── reflector.md             # Lesson extraction agent
│   ├── architecture-sync.md     # Architecture sync agent
│   └── doc-sync.md              # Doc sync agent
├── commands/
│   ├── bootstrap.md             # /bootstrap initialization
│   ├── eval.md                  # /eval manual evaluation
│   ├── sync.md                  # /sync manual sync
│   └── status.md                # /status status view
├── hooks/
│   ├── hooks.json               # Hooks config (plugin format)
│   └── scripts/
│       ├── session-start.sh     # Session start detection
│       ├── post-edit-track.sh   # Edit tracking
│       └── stop-check.sh        # Session end reminder
└── templates/
    ├── exec-plan.template.md
    ├── architecture.template.md
    └── eval-report.template.md
```

## Design Principles

1. **Separate evaluation from execution** — Agent self-eval is unreliable; independent Evaluator stays skeptical
2. **Context is scarce** — CLAUDE.md is a map not a manual; progressive disclosure over info-dumping
3. **Lint over docs** — The ultimate destination for rules is mechanical enforcement, not human discipline
4. **Harness is not static** — Every component encodes an assumption; pressure-test as models evolve
5. **SKILL.md is the brain** — Behavioral rules drive automation, not external orchestration scripts
6. **Hooks are sensors** — Detect events, inject reminders, make no decisions
7. **Agents are hands** — Execute specialized tasks, communicate through .md files
8. **Graceful degradation** — Missing pieces are skipped, never blocked
9. **Minimal noise** — Silent when normal, speak only when actionable
10. **User-first** — User says skip, we skip. No insistence.

## Use Cases

- Personal project development workflow automation
- Unified team harness workflow
- Incremental documentation for legacy projects
- Any task requiring Plan-Generate-Evaluate-Reflect cycles
