# Skill: Decompose Architecture into Tasks

## Purpose
Break down approved architecture into concrete, executable tasks with clear dependencies, touch-sets, and acceptance criteria. This enables parallel execution and progress tracking.

## When to Use
- After architecture is approved by user (Stage 3 checkpoint passed)
- Before executor agents begin implementation
- When creating task_graph.md and phases.md

## Inputs Required
1. `architecture_final.md` - Approved architecture
2. `requirements.md` - Original requirements for context
3. `decisions.md` - Constraints and assumptions

## Process

### Step 1: Identify Phases
Break the work into 3 phases:

**Phase 1: Setup & Foundation**
- Repository initialization
- Dependency installation
- Project structure
- Configuration files
- Database setup
- Basic CI/CD

**Phase 2: Core Features**
- Primary functionality
- Main user workflows
- API endpoints
- UI components
- Business logic

**Phase 3: Polish & Quality**
- Error handling
- Input validation
- Comprehensive tests
- Documentation
- Performance optimization
- Security hardening

### Step 2: Extract Tasks from Architecture
For each section of architecture, identify discrete tasks:

**From "Data Models" section:**
- Task: Create user model
- Task: Create todo model
- Task: Create database migrations
- Task: Seed test data

**From "API Design" section:**
- Task: Implement auth endpoints
- Task: Implement todo CRUD endpoints
- Task: Add API error handling middleware

**From "Frontend Components" section:**
- Task: Create auth UI (login/register)
- Task: Create todo list UI
- Task: Create todo form UI

**From "Security" section:**
- Task: Add input validation middleware
- Task: Add rate limiting
- Task: Configure CORS

### Step 3: Define Task Details
For each task, specify:

```json
{
  "id": "task_001",
  "phase": 1,
  "description": "Initialize repository with TypeScript, Express, and React setup",
  "acceptance_criteria": [
    "package.json with all dependencies",
    "TypeScript configured for both frontend and backend",
    "npm install runs without errors",
    "npm run dev starts both servers",
    "Basic folder structure created"
  ],
  "dependencies": [],
  "workstream": "infra",
  "touch_set": [
    "package.json",
    "tsconfig.json",
    "tsconfig.frontend.json",
    "tsconfig.backend.json",
    ".gitignore",
    "README.md",
    "src/.gitkeep",
    "tests/.gitkeep"
  ],
  "estimated_hours": 0.5
}
```

### Step 4: Assign Touch-Sets (CRITICAL)
For each task, determine which files it may modify:

**Rules:**
1. Be as specific as possible (use patterns like `src/auth/**`)
2. Include test files in touch-set (`tests/auth/**`)
3. Shared files must be in separate serial tasks
4. Validate no two parallel tasks can modify same file

**Common Patterns:**
- Auth task: `["src/auth/**", "src/models/user.ts", "tests/auth/**"]`
- Frontend component: `["src/components/TodoList/**", "src/hooks/useTodos.ts"]`
- Backend endpoint: `["src/routes/todos.ts", "src/controllers/todos.ts", "tests/todos.test.ts"]`
- Database: `["src/db/**", "migrations/**"]`
- Shared types: `["src/types/shared.ts"]` - MUST BE SERIAL

### Step 5: Identify Dependencies
Task B depends on Task A if:
- B needs files created by A
- B needs services/APIs implemented by A
- B requires database schema from A
- B builds on top of A's functionality

**Example dependency chains:**
```
task_001 (repo setup) 
  → task_002 (database setup)
    → task_003 (user model)
      → task_004 (auth endpoints)
        → task_005 (auth UI)
```

### Step 6: Validate Parallel Safety
For each task, check:
1. All dependencies completed before starting?
2. Touch-set disjoint from other active tasks?
3. No shared resources (database schema, types file)?

**Mark tasks as:**
- `parallel_safe: true` - Can run with other tasks
- `parallel_safe: false` - Must run alone or after dependencies

**Example:**
- task_005 (auth UI) + task_006 (todo UI) = parallel_safe (different files)
- task_003 (user model) + task_007 (shared types) = NOT parallel_safe (might overlap)

### Step 7: Assign Workstreams
Categorize each task:
- `frontend` - UI components, pages, client logic
- `backend` - API endpoints, business logic, services
- `infra` - Database, deployment, configuration, CI/CD

**Why this matters:** Different executors specialize in different workstreams.

### Step 8: Estimate Time
Rough estimates for local LLM execution:
- **Setup tasks** - 15-30 min (config files, boilerplate)
- **Simple CRUD** - 30-60 min (model + endpoint + tests)
- **Auth implementation** - 60-90 min (security-sensitive)
- **Complex features** - 90-180 min (multiple components, integrations)
- **Testing/documentation** - 15-30 min per feature

**Add 25% buffer** for retries and validation.

### Step 9: Write Task Graph
Output to `20_planning/task_graph.md`:

```markdown
# Task Graph: [App Name]

## Summary
- Total tasks: [X]
- Total estimated time: [X hours]
- Phase 1: [X tasks, X hours]
- Phase 2: [X tasks, X hours]
- Phase 3: [X tasks, X hours]

## Phase 1: Setup & Foundation

### task_001: Initialize repository
- **Description:** [description]
- **Dependencies:** []
- **Workstream:** infra
- **Touch-set:** [list]
- **Estimated:** [X hours]
- **Parallel-safe:** true (no dependencies)
- **Acceptance:**
  - [criterion 1]
  - [criterion 2]

[Continue for all Phase 1 tasks...]

## Phase 2: Core Features

[Continue for all Phase 2 tasks...]

## Phase 3: Polish & Quality

[Continue for all Phase 3 tasks...]

## Dependency Visualization

```
task_001 → task_002 → task_003 → task_004
                   ↓
                 task_005 (can parallel with task_004)
                   ↓
                 task_006
```

## Parallel Execution Plan

**Round 1:** task_001 (solo - foundation)
**Round 2:** task_002, task_003 (parallel - different touch-sets)
**Round 3:** task_004, task_005 (parallel - frontend + backend)
**Round 4:** task_006, task_007, task_008 (parallel - all disjoint)
**Round 5:** task_009 (solo - shared types)
**Round 6:** task_010, task_011 (parallel - final features)
```

### Step 10: Write Phase Checklists
Create per-phase checklists in `20_planning/checklists/`:

```markdown
# Phase 1 Checklist: Setup & Foundation

## Pre-Phase
- [ ] Architecture approved by user
- [ ] Task graph validated
- [ ] Executor agents ready

## Tasks
- [ ] task_001: Repository initialized
- [ ] task_002: Database set up and migrated
- [ ] task_003: CI/CD configured

## Phase Validation
- [ ] All tests passing
- [ ] Linter clean
- [ ] Git history clean (proper commits)
- [ ] No touch-set violations
- [ ] Documentation updated

## Ready for Phase 2?
- [ ] Foundation is stable
- [ ] All dependencies installable
- [ ] Dev environment works
- [ ] Database schema correct
```

## Quality Checklist

Before outputting task graph, verify:
- [ ] Every task has unique ID
- [ ] Every task has clear description
- [ ] Every task has acceptance criteria (measurable)
- [ ] Every task has touch-set (explicit file patterns)
- [ ] Every task has time estimate
- [ ] Dependencies form valid DAG (no cycles)
- [ ] Parallel tasks have disjoint touch-sets
- [ ] All architecture components covered
- [ ] No task estimated >4 hours (break it down!)

## Common Mistakes to Avoid

1. **Tasks too large** - Break down anything >4 hours into smaller tasks
2. **Vague acceptance criteria** - "Works well" is not measurable
3. **Missing touch-sets** - Every task MUST declare files it can modify
4. **Circular dependencies** - A depends on B depends on A = impossible
5. **Overlapping touch-sets** - Parallel tasks with shared files = conflicts
6. **Forgetting tests** - Test files must be in touch-sets
7. **Ignoring shared files** - Shared types/schemas need serial tasks

## Touch-Set Conflict Examples

**CONFLICT (BAD):**
```json
// task_003
{"touch_set": ["src/models/**", "src/types/shared.ts"]}

// task_004 (running in parallel)
{"touch_set": ["src/services/**", "src/types/shared.ts"]}
// Both modify shared.ts = CONFLICT!
```

**RESOLVED (GOOD):**
```json
// task_003: Create shared types
{"touch_set": ["src/types/shared.ts"], "parallel_safe": false}

// task_004: Create models (depends on task_003)
{"dependencies": ["task_003"], "touch_set": ["src/models/**"]}

// task_005: Create services (depends on task_003)
{"dependencies": ["task_003"], "touch_set": ["src/services/**"]}

// Now task_004 and task_005 can run in parallel (disjoint touch-sets)
```

## Tips for Good Task Decomposition

1. **Start with setup** - Always have foundation tasks first
2. **Group by workstream** - Keep frontend/backend/infra separated
3. **Minimize dependencies** - More independent tasks = more parallelism
4. **Explicit over implicit** - State every dependency, even obvious ones
5. **Test everything** - Include test files in every task's touch-set
6. **Think about order** - What needs to exist before what?
7. **Size consistently** - All tasks roughly same size (except setup/polish)

## Example: Todo App Task Breakdown

**Phase 1: Setup (3 tasks, 1.5 hours)**
- task_001: Initialize repo (infra, 0.5hr)
- task_002: Database setup (backend, 0.5hr)
- task_003: Basic project structure (infra, 0.5hr)

**Phase 2: Core (6 tasks, 6 hours)**
- task_004: User model + migrations (backend, 1hr)
- task_005: Auth endpoints (backend, 1.5hr) [depends on task_004]
- task_006: Todo model + migrations (backend, 1hr) [depends on task_004]
- task_007: Todo endpoints (backend, 1.5hr) [depends on task_006]
- task_008: Auth UI (frontend, 1hr) [depends on task_005]
- task_009: Todo UI (frontend, 2hr) [depends on task_007]

**Phase 3: Polish (4 tasks, 2.5 hours)**
- task_010: Comprehensive tests (backend, 1hr)
- task_011: Error handling (backend, 0.5hr)
- task_012: Input validation (backend, 0.5hr)
- task_013: Documentation (infra, 0.5hr)

**Total: 13 tasks, ~10 hours**

**Parallelization:**
- Round 1: task_001, task_002, task_003 (all infra/setup)
- Round 2: task_004 (foundation for others)
- Round 3: task_005, task_006 (both depend on task_004, disjoint touch-sets)
- Round 4: task_007 (depends on task_006)
- Round 5: task_008, task_009 (parallel - frontend tasks)
- Round 6: task_010, task_011, task_012, task_013 (all parallel - different files)

**Optimized time with parallelism: ~5-6 hours** (vs 10 hours serial)
