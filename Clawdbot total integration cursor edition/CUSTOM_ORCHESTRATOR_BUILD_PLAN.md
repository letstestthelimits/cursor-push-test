# Custom App-Building Orchestrator: Build Plan

**Purpose:** Plan for building a custom application that takes user prompts, orchestrates app-building via Cursor CLI, and auto-integrates with GitHub—**without** using Clawdbot/Moltbot.

**Use this document as the single source of truth when implementing the orchestrator.**

---

## 1. Executive Summary & Goal

### What We're Building

A **custom orchestrator app** that:

1. **Accepts user prompts** (e.g. "Build a todo app with auth") via CLI, API, or simple UI.
2. **Runs a staged pipeline:** intake → clarifying questions → architecture → user checkpoint → task decomposition → execution → review.
3. **Uses Cursor CLI (headless)** as the only code-writing engine for each task.
4. **Auto-interfaces with GitHub:** create repo, branch per task, open PRs, merge when green (CI gates).

### Design Principles (from canonical architecture)

- **Ask → Plan → Execute:** Never code before understanding and planning.
- **Touch-sets:** Each task has an explicit list of files it may modify; parallel tasks only when touch-sets are disjoint.
- **Document-driven:** All decisions live in markdown (requirements, architecture, task graph); Cursor receives these as context.
- **Bounded retries:** Max 2 retries per task; then escalate or fail clearly.

### Out of Scope (for initial version)

- Multi-agent "personas" (architect vs reviewer vs executor)—can be one planner LLM + Cursor CLI.
- Best-of-3 architecture generation—can start with single-candidate architecture.
- Moltbot/Clawdbot runtime, gateway, or bindings.

---

## 2. System Architecture

### High-Level Components

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         USER (prompts / approvals)                       │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    CUSTOM ORCHESTRATOR APP                                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │
│  │   Intake    │  │  Planner    │  │   Task       │  │   Runner     │   │
│  │   & UI      │→ │  (LLM)      │→ │   Scheduler  │→ │   & Review   │   │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘   │
│         │                 │                 │                 │         │
│         │                 │                 │                 ▼         │
│         │                 │                 │         ┌─────────────┐  │
│         │                 │                 │         │  Cursor CLI │  │
│         │                 │                 │         │  (exec)     │  │
│         │                 │                 │         └─────────────┘  │
│         │                 │                 │                 │         │
│         ▼                 ▼                 ▼                 ▼         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │              PERSISTENT MEMORY (episodic / semantic / procedural)   │   │
│  └─────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    GITHUB (repo, branches, PRs, merge)                    │
└─────────────────────────────────────────────────────────────────────────┘
```

### Per-App Workspace (unchanged from canonical)

Keep the same structure so Cursor and your app share a single source of truth:

```
/apps/<app_slug>/
  00_requirements/
    requirements.md
    clarifying_qs.md
    decisions.md
  10_architecture/
    architecture_final.md
    (optional: architecture_candidates/ A.md B.md C.md)
  20_planning/
    phases.md
    task_graph.md
    checklists/
  cursor_rules.md
  30_execution/
    workstreams/   (optional: ws_frontend, ws_backend)
    logs/
  repo/            (actual code; can be git worktree linked to GitHub)
```

---

## 3. Pipeline Stages (Detailed)

### Stage 0 — Intake

- **Input:** User prompt (raw intent).
- **Actions:**
  - Create `/apps/<app_slug>/` and subdirs.
  - Write user intent verbatim to `00_requirements/requirements.md`.
  - Optionally derive `app_slug` from intent (e.g. "todo app" → `todoapp`) or ask user.
- **Output:** `requirements.md`.

### Stage 1 — Clarifying Questions (Bounded)

- **Goal:** Reach ≥90% confidence; not perfection.
- **Rules:** Max 3 rounds, max 7 questions per round. First question: "May we use defaults for tech stack and scope?"
- **Implementation:** Call planner LLM with `requirements.md` and a system prompt that says: "You are a product owner. List only architecture-changing or acceptance-critical questions. Output as structured JSON: { questions: string[], round: number }." Parse response; if confidence < 90%, present questions to user, append answers to `decisions.md`, repeat.
- **Outputs:** `00_requirements/clarifying_qs.md`, `00_requirements/decisions.md`.

### Stage 2 — Architecture

- **Input:** `requirements.md`, `decisions.md`.
- **Implementation (simple):** One LLM call with prompt: "Given requirements and decisions, produce a single software architecture document. Include: tech stack, data models, API design, frontend structure, security approach, and explicit non-goals. Output markdown."
- **Implementation (advanced):** Best-of-3: spawn 3 calls, score with rubric (see canonical doc), select or merge top candidates.
- **Output:** `10_architecture/architecture_final.md`.

### Stage 3 — User Checkpoint

- **Action:** Present to user: requirements summary, link to `architecture_final.md`, phase outline. Require explicit approval (e.g. "Approve" button or CLI confirm).
- **Rule:** Do not proceed to Stage 4 without approval.

### Stage 4 — Task Decomposition

- **Input:** `architecture_final.md`, `requirements.md`, `decisions.md`.
- **Implementation:** LLM prompt: "Break this architecture into tasks. For each task output: id, description, acceptance_criteria[], dependencies[], workstream (frontend|backend|infra), touch_set (file globs this task may modify), estimated_minutes."
- **Rules:** Touch-sets must be disjoint for tasks that will run in parallel. Shared files (e.g. shared types) → those tasks serial.
- **Outputs:** `20_planning/phases.md`, `20_planning/task_graph.md` (or single JSON/MD task list). Optionally `20_planning/checklists/phase_*.md`.
- **Output:** `cursor_rules.md` generated from architecture + global rules (read architecture first, only edit allowed paths, run tests, summarize changes).

### Stage 5 — Execution

- **Per task (in dependency order):**
  1. If parallel-safe (disjoint touch-sets), can run multiple Cursor CLI jobs; otherwise serial.
  2. Build **one detailed prompt** for Cursor CLI containing:
     - Task description and acceptance criteria.
     - Path to `architecture_final.md` and `cursor_rules.md`.
     - Explicit list of files/paths the task may touch (touch-set).
     - Instructions: "Read the architecture first. Only modify files in the touch-set. Run tests and lint before finishing. Summarize changes."
  3. Invoke Cursor CLI (see Section 4) from the app workspace (e.g. `repo/` or a worktree), with the prompt.
  4. Wait for completion (or timeout); capture stdout/stderr to `30_execution/logs/<task_id>_log.md`.
  5. Run validation: tests, lint, typecheck; verify `git diff --name-only` ⊆ touch-set.
  6. On failure: write `30_execution/logs/reflection_<task_id>.md`; retry (max 2 total). On repeated failure: escalate to user with clear report.

### Stage 6 — Review (optional but recommended)

- **Action:** After each task (or after phase): run tests/lint/typecheck; optionally call an LLM "reviewer" with task + diff + architecture to get APPROVE / CHANGES_REQUESTED.
- **On CHANGES_REQUESTED:** Send feedback back into Cursor (e.g. new prompt: "Address review: ...") and re-run (counts toward retries).

### Stage 7 — GitHub Integration

- **After repo is in good shape:** Create GitHub repo (if not exists), push branches, open PRs per task or per phase, run CI, merge when green. See Section 5.

---

## 4. Cursor CLI Integration

### What Cursor CLI Provides

- **Install:** `curl https://cursor.com/install -fsS | bash`
- **Invocation:** `agentchat "your prompt"` (or equivalent; check Cursor docs for exact command and flags).
- **Capabilities:** Generate/edit files, run terminal commands, search codebase; can run in **headless** or **print/automation** mode for scripts and CI.
- **Caveats:** CLI is still evolving; may have quirks (e.g. hanging, stdin handling). Design for timeouts and retries.

### How Your Orchestrator Uses It

1. **Working directory:** Run Cursor CLI from `/apps/<app_slug>/repo/` (or from a git worktree so each task has its own branch).
2. **Prompt construction (critical):**
   - Put **instructions first**, then **context**. Use clear separators (e.g. `### Instructions` and `### Context`).
   - Include: task id, task description, acceptance criteria, **exact touch-set** (list of paths/globs), path to architecture doc, path to cursor_rules.
   - Example (conceptual):
     ```
     ### Instructions
     You are implementing a single task. You MUST only create or modify files that match the touch-set below. Read the architecture document before coding. After implementation, run tests and lint and fix any errors. Summarize what you changed.

     Touch-set (only these paths): src/auth/**/*.ts, tests/auth/**/*.ts

     ### Task
     Implement user registration: POST /api/auth/register with email and password; hash password with bcrypt (12 rounds); return JWT.

     ### Acceptance criteria
     - [ ] Endpoint returns 201 and token on valid input
     - [ ] Password is hashed
     - [ ] Input validated (email format, password length)

     ### Architecture
     See: ../10_architecture/architecture_final.md
     ```
3. **Invocation from your app:** Use subprocess (or equivalent): set `cwd` to app repo, pass the full prompt string, set timeout (e.g. 1800s), capture stdout/stderr. Optionally set env (e.g. `OPENCODE_MODEL_NAME`) if Cursor CLI respects it.
4. **Validation after run:** Run `npm test`, `npm run lint`, `tsc --noEmit` (or project-equivalents); run `git diff --name-only` and ensure every path is in the task's touch-set.

### Prompt Engineering for Cursor (see Section 6)

- Be **specific** and **concrete** (file paths, acceptance criteria, tech constraints).
- **Few-shot:** In cursor_rules or first message, include 1–2 small examples of desired style (e.g. error response shape, test structure).
- **Role:** "You are a senior backend engineer implementing only this task within strict file boundaries."

---

## 5. GitHub Integration

### Options

- **GitHub CLI (`gh`):** Simpler for scripting; requires `gh auth login` (or token in env).
- **GitHub REST API:** More control; use Personal Access Token (PAT) or GitHub App.

### Recommended Flow (one repo per app)

1. **Create repo:** `gh repo create <org>/<app_slug> --private --source=. --remote=origin` (or API `POST /user/repos` or `POST /repos/{owner}/{repo}`).
2. **Initial push:** `git push -u origin main` from `repo/`.
3. **Per task (or per phase):**
   - Create branch: `git checkout -b ws/<phase>/<task_id>` (or worktree).
   - Run Cursor CLI in that branch; commit and push.
   - Open PR: `gh pr create --base main --head ws/<phase>/<task_id> --title "Task: <description>" --body "Acceptance criteria: ..."`.
   - Wait for CI (e.g. `gh pr checks` or poll Actions API). If green: `gh pr merge --squash` (or merge commit). If not green: report to user or retry.
4. **Bot approvals:** Use a bot account or GitHub App to approve PRs if you want full automation; otherwise user approves.

### API Endpoints (if not using `gh`)

- Create branch: `GET /repos/{owner}/{repo}/git/refs/heads/main` → take `object.sha` → `POST /repos/{owner}/{repo}/git/refs` with `ref: refs/heads/ws/phase/task_01`, `sha: <sha>`.
- Create PR: `POST /repos/{owner}/{repo}/pulls` with `base`, `head`, `title`, `body`.
- Merge: `POST /repos/{owner}/{repo}/merges` with `base`, `head`; or `PUT /repos/{owner}/{repo}/pulls/{pull_number}/merge`.
- Check mergeability: `GET /repos/{owner}/{repo}/pulls/{pull_number}` → `mergeable` (true/false/null).

---

## 6. AI, Prompt Engineering & Best Practices

### General Principles (for your Planner LLM and for Cursor prompts)

1. **Be specific and descriptive.** Include context, desired outcome, format, and constraints. Vague prompts lead to vague or wrong code.
2. **Put instructions first.** Use clear separators (e.g. `### Instructions`, `### Context`, `### Output format`). Models perform better when instructions are at the start.
3. **Show examples (few-shot).** For code style, API shape, or error format, give 1–2 concrete examples in the prompt or in cursor_rules.
4. **Progressive complexity.** Start with zero-shot; add few-shot if quality is low; consider chain-of-thought ("Reason step-by-step, then implement") for harder tasks.
5. **Reduce ambiguity.** Prefer "Return JSON with keys: status, data, error" over "Return a structured response."
6. **Role/persona.** "You are a senior backend engineer. You only modify files in the touch-set. You never commit secrets."

### For Code Generation (Cursor CLI)

- **Scope tightly.** One task per invocation; clear acceptance criteria; explicit file set.
- **Include architecture and rules.** Point to `architecture_final.md` and `cursor_rules.md`; tell Cursor to read them first.
- **Request verification.** "Run tests and lint; fix any errors; summarize changes."
- **Use consistent style.** Document in cursor_rules: naming, error handling pattern, test structure.

### For Your Orchestrator’s Planner LLM

- **Structured output.** Ask for JSON or markdown with fixed sections (e.g. questions, tasks with id/touch_set/dependencies) so you can parse reliably.
- **Bounded creativity.** "List at most 7 questions." "Output exactly N tasks." Reduces runaway output.
- **Chain-of-thought for decomposition.** "First list the main modules, then for each module list tasks, then assign touch-sets and dependencies."

### References (from research)

- OpenAI: Put instructions at beginning; use delimiters; give examples; specify output format.
- DigitalOcean/Graphite: Be specific; use progressive prompting (zero-shot → few-shot); chain-of-thought for complex tasks.
- GitHub Copilot: Break down tasks; provide acceptance criteria; specify which files to change; validate all generated code.

---

## 7. Persistent Memory Design

Your orchestrator will get better over time if it remembers past runs. Use three memory types (aligned with research on LLM agent memory).

### 7.1 Memory Types

| Type | Purpose | What to store | Retrieval |
|------|---------|----------------|-----------|
| **Episodic** | What happened in a specific run | Per-app: outcome (success/fail), task_id, error message, reflection note. Per session: user choices, approvals. | By app_slug or task_id; "last time we built X" or "when task Y failed." |
| **Semantic** | General knowledge and facts | Tech stack preferences, common patterns ("we usually use bcrypt for passwords"), user preferences ("prefer React over Vue"), architecture snippets that worked. | By embedding similarity or tags (e.g. "auth", "todo"). |
| **Procedural** | How to do things | Successful prompt templates, task decomposition patterns, Cursor CLI prompts that produced good code, recurring fix patterns (e.g. "when test fails with ENOENT, add fixture"). | By task type or failure mode. |

### 7.2 Storage Options

**Option A — File-based (simplest)**

- **Episodic:** One file per app: `30_execution/logs/memory_episodic.json` with entries `{ task_id, outcome, error?, reflection?, timestamp }`. Append after each task. Optionally one global `~/.orchestrator/episodic.json` for cross-app summaries.
- **Semantic:** Markdown files: `memory/semantic/tech_stack_preferences.md`, `memory/semantic/patterns.md`. Append when user confirms a preference or when a pattern is reused successfully. Load relevant files into planner prompt.
- **Procedural:** `memory/procedural/prompts_that_worked.md` (snippets) and `memory/procedural/fix_patterns.md`. Append after successful run or after a fix that worked.

**Option B — Vector store (RAG)**

- Store episodic summaries and semantic snippets as documents; embed with an embedding model (e.g. OpenAI, or local like sentence-transformers). At runtime: retrieve top-k relevant memories and prepend to planner (or Cursor) prompt.
- Use case: "When we last built an app with auth, we used …" or "Similar task failed before because …".

**Option C — Hybrid**

- File-based for procedural and critical semantic (e.g. user preferences, cursor_rules).
- Vector store for episodic and broad semantic (past tasks, outcomes, patterns) for retrieval by similarity.

### 7.3 What to Persist After Each Run

- **After each task:** Append to episodic: task_id, success/fail, duration, files changed, error snippet if failed. If failed then fixed: append to procedural the fix hint.
- **After each app:** Write short summary: app_slug, outcome, total time, tasks that failed (and why), architecture highlights. Use for "similar app" retrieval later.
- **When user states a preference:** Append to semantic (e.g. "User prefers TypeScript and React").
- **When a Cursor prompt works well:** Append template or snippet to procedural.

### 7.4 Retrieval for Planner

- **Start of new app:** Retrieve last N episodic summaries (e.g. last 5 apps) and any semantic entries tagged "preferences" or "tech_stack". Inject into planner system prompt: "Past runs: … User preferences: …".
- **Before task execution:** Optionally retrieve procedural prompts for same task type (e.g. "auth") and add to Cursor prompt as "Example approach: …".

### 7.5 Consolidation and Pruning

- **Weekly:** Merge episodic entries into short summaries per app; keep only last 20 apps in full detail.
- **Monthly:** Prune procedural to top 50 most-used or most-successful prompts; archive old semantic files by date.

---

## 8. Tricks & Tips for AI-Assisted Coding (Orchestrator + Cursor)

- **Instructions files:** Maintain `cursor_rules.md` per app (and a global default) so Cursor always sees "read architecture first, only touch these paths, run tests."
- **Small, verifiable steps:** One task = one Cursor run = one commit. Easier to debug and roll back.
- **Always validate:** Run tests and lint after every Cursor run; fail fast and retry with a clearer prompt (e.g. include the error message).
- **Touch-set as contract:** Enforce in two places: (1) in the prompt to Cursor, (2) in your runner (diff check). Never skip the diff check.
- **Timeout and retries:** Cursor CLI can hang; set a timeout (e.g. 10–30 min per task) and max 2 retries with refined prompt.
- **Structured logs:** Log every Cursor invocation: prompt hash, task_id, duration, exit code, test result. Enables later analysis and prompt tuning.
- **Human checkpoint:** Keep Stage 3 (approve architecture). Avoids building the wrong thing and builds trust.
- **Memory feedback loop:** When something works, write it to procedural memory; when something fails, write reflection and fix to episodic/procedural. Next time, retrieve and reuse.

---

## 9. Implementation Roadmap

### Phase 1 — Minimal viable orchestrator (2–4 weeks)

- [ ] CLI or simple API: accept one prompt, create app dir, write `requirements.md`.
- [ ] Single LLM call for clarifying questions (output JSON); append answers to `decisions.md`.
- [ ] Single LLM call for architecture → `architecture_final.md`.
- [ ] User checkpoint: print summary + path to architecture; wait for stdin or API approval.
- [ ] Single LLM call for task list (JSON with id, description, touch_set, dependencies).
- [ ] Runner: loop over tasks in dependency order; build Cursor prompt; invoke Cursor CLI (subprocess); run tests/lint; check touch-set; write logs.
- [ ] No GitHub yet; no memory yet. Goal: one full app from one prompt.

### Phase 2 — GitHub and robustness (1–2 weeks)

- [ ] Create GitHub repo from orchestrator (gh or API).
- [ ] Per-task branches and PRs (or per-phase); run CI; merge when green.
- [ ] Timeouts and retries; reflection file on failure; clear error reporting to user.

### Phase 3 — Memory (1–2 weeks)

- [ ] File-based episodic: append task outcome per task; optional summary per app.
- [ ] File-based semantic: preferences and patterns; load into planner prompt.
- [ ] File-based procedural: store 2–3 successful Cursor prompt templates; reuse by task type when possible.

### Phase 4 — Optional enhancements

- [ ] Best-of-3 architecture + scoring rubric.
- [ ] Separate "reviewer" LLM step (diff + architecture → APPROVE / CHANGES_REQUESTED).
- [ ] Vector store (e.g. Chroma, LanceDB) for episodic/semantic retrieval.
- [ ] Simple UI (e.g. web form for prompt + approval).
- [ ] Parallel task execution when touch-sets disjoint.

---

## 10. References & Further Reading

- **Canonical architecture:** `clawdbot_cursor_orchestrated_coding_architecture.md` (this repo).
- **Cursor CLI:** [Cursor Docs – CLI](https://cursor.com/docs/cli/overview), [Headless](https://docs.cursor.com/en/cli/headless).
- **Prompt engineering:** OpenAI best practices; DigitalOcean prompt engineering; Graphite – prompts for AI code generation.
- **GitHub:** REST API (pulls, merges, refs); GitHub CLI `gh`.
- **LLM memory:** LangMem conceptual guide; Machine Learning Mastery – three types of long-term memory for AI agents; episodic/semantic/procedural taxonomy; RAG and vector stores for long-term context.
- **Copilot / AI coding:** GitHub Copilot best practices; Coder.com AI Coder best practices; Copilot Memory (curating context).

---

*Document version: 1.0. Use this plan as the reference when building the custom orchestrator.*
