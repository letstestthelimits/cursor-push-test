# Clawdbot + Cursor: Orchestrated Autonomous App-Building Architecture (Canonical)

---

## 1. High-Level Goal
Build a **fully autonomous, scalable app-building system** where:
- **Clawdbot (Moltbot)** is the *orchestrator, architect, reviewer, and scheduler*
- **Cursor CLI (headless)** is the *code-executing engine*

Human involvement is limited to **intent input and explicit checkpoints**.

---

## 2. Core Patterns Used (Intentional)
This system deliberately combines proven AI and engineering patterns:

- **Best-of-N / Self-Consistency** – generate multiple solutions, score, select or merge
- **Reflection / Critique → Revise loops** – bounded (1–2 cycles max)
- **Role-separated agents** – architect, planner, reviewer, executor
- **Ask → Plan → Agent gating** – prevents premature execution
- **Contract-first parallelism** – avoids agent interference

---

## 3. Canonical App Workspace Structure (Per App)

```
/apps/<app_slug>/
  00_requirements/
    requirements.md
    clarifying_qs.md
    decisions.md

  10_architecture/
    architecture_candidates/
      A.md
      B.md
      C.md
    review_notes.md
    architecture_final.md

  20_planning/
    phases.md
    task_graph.md
    checklists/
      phase_01.md
      phase_02.md
    cursor_rules.md

  30_execution/
    workstreams/
      ws_frontend/
      ws_backend/
      ws_infra/
    logs/
    runbook.md

  repo/
```

**All documents are source-of-truth.** Cursor treats them as read-only constraints.

---

## 4. End-to-End Orchestration Pipeline

### Stage 0 — Intake
- User intent saved verbatim to `requirements.md`.

---

### Stage 1 — Clarifying Questions (Bounded)
Goal: reach **≥90% confidence**, not perfection.

Rules:
- Ask only *architecture-changing* or *acceptance-critical* questions
- First question: whether defaults may be used
- Max 3 rounds, max 7 questions per round

Exit criteria:
- Confidence ≥ 90%
- All critical unknowns answered or explicitly assumed
- Scope lock written

Outputs:
- `clarifying_qs.md`
- `decisions.md`

---

### Stage 2 — Architecture via Best-of-3

Process:
1. Generate **3 independent architecture candidates (A/B/C)**
2. Score each using the rubric below
3. Reviewer agents critique
4. Arbiter merges into final architecture

Output:
- `architecture_final.md`
- `review_notes.md`

---

## 5. Architecture Scoring Rubric (100 pts)

**A. Requirements Alignment (25)**
- In-scope coverage (10)
- Edge cases & non-happy paths (5)
- Explicit non-goals (5)
- Testable acceptance criteria (5)

**B. Maintainability & Clarity (20)**
- Clear boundaries (8)
- Low coupling / high cohesion (6)
- Readable structure (6)

**C. Scalability & Performance (15)**
- Reasonable scaling model (5)
- No obvious bottlenecks (5)
- Appropriate async/caching (5)

**D. Security & Correctness (15)**
- Sound auth/authz (5)
- Clear data boundaries (5)
- No obvious foot-guns (5)

**E. Developer Velocity (15)**
- Implementation simplicity (5)
- Familiar tooling (5)
- Easy testing/debugging (5)

**F. Cost & Ops Simplicity (10)**
- Sensible infra (5)
- Avoids over-engineering (5)

Rules:
- Highest score wins
- ≤5 pt difference → merge
- <70 → discarded

---

### Stage 3 — User Checkpoint
User reviews:
- Requirements summary
- Final architecture
- Phase outline

Approval required to proceed.

---

### Stage 4 — Phase & Task Decomposition

- Architecture → phases
- Phases → task graph
- Each task declares:
  - dependencies
  - workstream
  - **touch-set (allowed paths)**

Outputs:
- `phases.md`
- `task_graph.md`

---

## 6. Touch-Set & Non-Overlap Rules (Critical)

**Definition:** A *touch-set* is the explicit list of files a task may modify.

Rules:
- Tasks run in parallel **only if** touch-sets are disjoint
- Shared schemas, auth, or core types → serial only
- Violations fail the task

Enforcement:
- Cursor prompts include allowed paths
- Post-run diff validation (`git diff` ⊆ touch-set)

Hard isolation:
- One branch + one git worktree per task

---

### Stage 5 — Cursor Operating Contract

`cursor_rules.md` (permanent):
- Read `architecture_final.md` first
- Edit only allowed paths
- Always Ask → Plan → Agent
- Never refactor outside scope
- Always run relevant tests
- Summarize changes, files, verification steps

---

### Stage 6 — Execution (Parallel Where Safe)

Per workstream:
1. Ask mode – confirm understanding
2. Plan mode – write plan
3. Orchestrator review
4. Agent mode – execute

Clawdbot schedules jobs based on system capacity.

---

### Stage 7 — Review & Bug Cycles

Always run:
- Tests / lint / typecheck
- Architecture compliance
- Requirement traceability

Failures:
- Reflection note
- Prompt tightening
- Max 2 retries

---

## 7. GitHub Integration (1 Repo per App)

- `main` is always green
- One branch + worktree per task (`ws/<phase>/<task>`)
- PRs opened, approved, and merged via GitHub CLI
- CI gates required before merge
- Bot accounts handle approvals

Result: **no manual PR babysitting**.

---

## 8. Scaling Strategy

- Each app = isolated workspace
- Each task = isolated Cursor run
- Parallelism bounded by hardware + model limits

Target:
- 3–10+ apps concurrently
- Zero cross-app interference

---

## 9. Design Philosophy

Clawdbot is **not a coder**.

Clawdbot is:
- Architect
- Project manager
- QA lead
- Concurrency scheduler

Cursor is the **executor**.

---

## 10. Next Iteration Targets

- Default tech-stack profiles
- Automated touch-set detection
- Model-agnostic execution
- Cost-aware scheduling
- Persistent long-term memory
