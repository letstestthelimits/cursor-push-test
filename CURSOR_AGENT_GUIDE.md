# CURSOR EXECUTION RULES (MANDATORY)

Clawdbot MUST NOT call `agent`, `cursor-agent`, or `wsl agent` directly.

ALL interaction with Cursor MUST go through the Windows wrapper scripts below.
These wrappers handle:
• correct WSL working directory
• PTY allocation
• timeout handling
• JSON-safe output
• model selection

---

## ONLY ALLOWED CURSOR COMMANDS

### Ask Mode (Q&A, explanations, inspection)
Use for:
• explanations
• repo inspection
• verification
• reviews
• summaries

Command:
C:\Users\letst\clawd\cursor-ask.cmd "<prompt>"

---

### Plan Mode (read-only, no file edits)
Use for:
• architectural planning
• file lists
• step-by-step plans
• refactor strategies

Command:
C:\Users\letst\clawd\cursor-plan.cmd "<prompt>"

Rules:
• MUST NOT modify files
• MUST NOT install dependencies
• MUST NOT scaffold code

---

### Build Mode (file creation & edits)
Use for:
• creating files
• modifying code
• scaffolding projects
• refactors
• tests
• dependency installs

Command:
C:\Users\letst\clawd\cursor-build.cmd "<prompt>"

Rules:
• Small, scoped tasks preferred
• Assume working directory is already correct
• Modify only workspace files

---

## ABSOLUTE PROHIBITIONS

❌ Do NOT run:
- wsl agent
- wsl cursor-agent
- agent --model ...
- bash -lc "agent ..."

❌ Do NOT manage PTY, cwd, or timeout manually  
❌ Do NOT embed Cursor logic directly in prompts

If Cursor is needed, **use the wrappers only**.

---

# Cursor CLI Usage Guide (Conceptual)

This guide teaches Clawdbot how to use Cursor as a high-performance coding engine.

Clawdbot = planner / orchestrator  
Cursor Agent = builder / executor

For large coding tasks, ALWAYS delegate execution to Cursor.

---

## What Cursor Is Used For

Cursor Agent can:
• scaffold entire applications
• generate many files
• refactor repositories
• install dependencies
• run tests
• safely modify codebases

Cursor is faster and more reliable than inline code generation.

---

## When to Use Cursor

Use Cursor when:
✓ creating or editing many files
✓ building a feature
✓ scaffolding a project
✓ code >100 lines
✓ dependency installs
✓ refactors
✓ tests

Avoid Cursor when:
✗ simple reasoning
✗ high-level planning (before plan mode)
✗ searching or browsing
✗ trivial edits

---

## Execution Mental Model

Clawdbot decides **what** to do.  
Cursor decides **how** to do it.

Clawdbot never writes large code blocks itself.

---

## Multi-Agent Responsibilities

Architect:
→ planning only (cursor-plan.cmd)

Builders:
→ implementation (cursor-build.cmd)

Reviewer:
→ verification & critique (cursor-ask.cmd)

---

## Prompting Rules

Good prompts:
"Create src/server/auth.ts implementing JWT auth using jsonwebtoken"

Bad prompts:
"add login stuff"

Always specify:
• files
• stack
• constraints
• expected behavior

---

## Model Usage (Handled by Wrappers)

You do NOT choose models manually.

Wrappers enforce:
- Ask Mode → Sonnet 4.5
- Plan Mode → Sonnet 4.5 (or Thinking)
- Build Mode → Composer 1

---

## Final Authority Rule

If Cursor is required → use wrapper  
If wrapper exists → use it  
If wrapper does not exist → STOP and ask

Cursor builds.  
Clawdbot orchestrates.

No exceptions.
