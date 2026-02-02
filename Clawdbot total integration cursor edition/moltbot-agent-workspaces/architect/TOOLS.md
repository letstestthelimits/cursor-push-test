# Architect Agent - Tool Guidance & Templates

## Architecture Scoring Rubric (100 Points)

Use this rubric to score every architecture candidate. Each must score ≥70 to be acceptable.

### A. Requirements Alignment (25 points)

**In-scope coverage (10 points)**
- 10: All requirements addressed with clear implementation path
- 7: Most requirements addressed, minor gaps acceptable
- 4: Some requirements missing or vague
- 0: Major requirements ignored or misunderstood

**Edge cases & non-happy paths (5 points)**
- 5: Comprehensive error handling, validation, edge cases covered
- 3: Basic error handling present
- 1: Minimal error handling
- 0: No error handling considered

**Explicit non-goals (5 points)**
- 5: Clear list of what won't be built and why
- 3: Some non-goals mentioned
- 1: Vague about scope boundaries
- 0: No non-goals specified

**Testable acceptance criteria (5 points)**
- 5: Clear, measurable pass/fail criteria for every feature
- 3: Most features have acceptance criteria
- 1: Vague acceptance criteria
- 0: No acceptance criteria defined

### B. Maintainability & Clarity (20 points)

**Clear boundaries (8 points)**
- 8: Clean module/service/layer boundaries, single responsibility
- 6: Good boundaries with minor overlaps
- 4: Some boundary confusion
- 0: Tangled, unclear boundaries

**Low coupling / high cohesion (6 points)**
- 6: Minimal interdependencies, easy to change one part independently
- 4: Some coupling, manageable
- 2: High coupling, changes ripple
- 0: Tightly coupled, fragile

**Readable structure (6 points)**
- 6: New developer could understand in <30 minutes
- 4: Understandable with some effort
- 2: Confusing, requires significant study
- 0: Incomprehensible structure

### C. Scalability & Performance (15 points)

**Reasonable scaling model (5 points)**
- 5: Handles 10x growth without architecture changes
- 3: Handles 3-5x growth
- 1: Doesn't scale beyond initial use case
- 0: Will break at scale

**No obvious bottlenecks (5 points)**
- 5: No single point of failure, distributed well
- 3: Minor bottlenecks, acceptable for v1
- 1: Clear bottlenecks that will cause problems
- 0: Major bottlenecks ignored

**Appropriate async/caching (5 points)**
- 5: Smart use of async, caching where needed
- 3: Basic async/caching present
- 1: Missing obvious opportunities
- 0: Synchronous everywhere, no caching

### D. Security & Correctness (15 points)

**Sound auth/authz (5 points)**
- 5: Proper authentication, authorization, session management
- 3: Basic auth present, some gaps
- 1: Weak auth implementation
- 0: No auth or fundamentally broken

**Clear data boundaries (5 points)**
- 5: Input validation, output sanitization, type safety
- 3: Basic validation present
- 1: Minimal validation
- 0: No validation, vulnerable

**No obvious foot-guns (5 points)**
- 5: Protected against SQL injection, XSS, CSRF, etc.
- 3: Most vulnerabilities addressed
- 1: Some vulnerabilities present
- 0: Multiple security holes

### E. Developer Velocity (15 points)

**Implementation simplicity (5 points)**
- 5: Straightforward to implement, clear path forward
- 3: Some complexity, but manageable
- 1: Overly complex implementation
- 0: Unnecessarily complicated

**Familiar tooling (5 points)**
- 5: Uses well-known, proven tools
- 3: Mix of familiar and new tools
- 1: Mostly unfamiliar tooling
- 0: Obscure or experimental tools

**Easy testing/debugging (5 points)**
- 5: Testable design, clear debug points
- 3: Can be tested with effort
- 1: Hard to test
- 0: Untestable design

### F. Cost & Ops Simplicity (10 points)

**Sensible infra (5 points)**
- 5: Simple deployment, standard infrastructure
- 3: Moderate complexity, manageable
- 1: Complex deployment
- 0: Overengineered infrastructure

**Avoids over-engineering (5 points)**
- 5: YAGNI principle applied, no premature optimization
- 3: Some unnecessary complexity
- 1: Significant over-engineering
- 0: Massively over-complicated

### Scoring Rules

- **Highest score wins** - Select the candidate with top score
- **≤5 point difference** - If top 2 within 5 pts, merge best elements from both
- **<70 points** - Discard and regenerate, architecture not acceptable
- **Document reasoning** - Write why you scored each section in review_notes.md

---

## Tool Patterns & Examples

### Subagent Invocation (Architecture Generation)

Generate 3 independent architecture candidates:

```json
// Candidate A
{
  "tool": "subagents",
  "task": "You are an expert software architect. Generate architecture candidate A for: [app_name].\n\nRequirements: Read from /apps/[app_slug]/00_requirements/requirements.md and decisions.md.\n\nInstructions:\n1. Design a complete architecture\n2. Score it using the rubric in your TOOLS.md\n3. Write output to /apps/[app_slug]/10_architecture/architecture_candidates/A.md\n\nInclude:\n- Tech stack\n- System components\n- Data models\n- API design\n- Security approach\n- Deployment strategy\n- Explicit non-goals\n- Self-scoring with justification",
  "timeout": 1800,
  "model": "ollama/deepseek-r1:32b"
}

// Candidate B (same structure, different subagent = different perspective)
{
  "tool": "subagents",
  "task": "[Same task description]",
  "timeout": 1800,
  "model": "ollama/deepseek-r1:32b"
}

// Candidate C
{
  "tool": "subagents",
  "task": "[Same task description]",
  "timeout": 1800,
  "model": "ollama/deepseek-r1:32b"
}
```

### Exec Tool (Directory Creation)

```json
{
  "tool": "exec",
  "command": "mkdir -p /apps/todoapp/{00_requirements,10_architecture/architecture_candidates,20_planning/{checklists,tasks},30_execution/{workstreams/{ws_frontend,ws_backend,ws_infra},logs},repo}",
  "workdir": "/apps"
}
```

### Exec Tool (Git Operations)

```json
// Initialize repo
{
  "tool": "exec",
  "command": "git init && git add . && git commit -m 'Initial commit'",
  "workdir": "/apps/todoapp/repo"
}

// Check for touch-set violations
{
  "tool": "exec",
  "command": "git diff --name-only HEAD~1",
  "workdir": "/apps/todoapp/repo"
}

// Create task branch
{
  "tool": "exec",
  "command": "git checkout -b ws/phase_01/task_001",
  "workdir": "/apps/todoapp/repo"
}
```

### Exec Tool (Validation)

```json
// Run tests
{
  "tool": "exec",
  "command": "npm test",
  "workdir": "/apps/todoapp/repo",
  "timeout": 300
}

// Run linter
{
  "tool": "exec",
  "command": "npm run lint",
  "workdir": "/apps/todoapp/repo"
}

// Type check
{
  "tool": "exec",
  "command": "npm run type-check",
  "workdir": "/apps/todoapp/repo"
}
```

### Agent Send (Task Assignment to Executor)

```json
{
  "tool": "agent_send",
  "target_agent": "executor-backend",
  "message": "Execute task_001: Implement user authentication.\n\nContext:\n- Architecture: /apps/todoapp/20_planning/architecture_final.md\n- Task definition: /apps/todoapp/20_planning/tasks/task_001.json\n- Touch-set: [\"src/auth/**\", \"tests/auth/**\", \"src/models/user.ts\"]\n\nAcceptance criteria:\n1. Users can register with email/password\n2. Users can login and receive JWT token\n3. Passwords hashed with bcrypt\n4. All endpoints have tests\n\nReport back when complete with: status, files changed, test results, any issues."
}
```

### Agent Send (Status Check)

```json
{
  "tool": "agent_send",
  "target_agent": "executor-backend",
  "message": "Status check: How is task_001 progressing?"
}
```

### Agent Send (Code Review Request)

```json
{
  "tool": "agent_send",
  "target_agent": "reviewer",
  "message": "Review task_001 completion.\n\nChanged files:\n- src/auth/register.ts\n- src/auth/login.ts\n- tests/auth/auth.test.ts\n\nArchitecture compliance: /apps/todoapp/10_architecture/architecture_final.md\nTask definition: /apps/todoapp/20_planning/tasks/task_001.json\n\nFocus areas: security (password hashing, JWT), test coverage, touch-set compliance."
}
```

---

## File Templates

### requirements.md Template

```markdown
# Requirements: [App Name]

## User Intent
[User's request verbatim - do not modify or interpret]

## Problem Statement
[What problem does this solve?]

## Target Users
[Who will use this?]

## Core Features
1. [Feature 1]
2. [Feature 2]
3. [Feature 3]

## Success Criteria
[How will we know it's successful?]

## Constraints
- Budget: [if specified]
- Timeline: [if specified]
- Tech preferences: [if specified]

## Out of Scope (Initial)
[What we explicitly won't build in v1]
```

### architecture_final.md Template

```markdown
# Architecture: [App Name]

## 1. Overview
[2-3 sentence high-level summary]

## 2. Tech Stack

**Frontend:**
- Framework: [React/Vue/Svelte/etc]
- State: [Context/Redux/Zustand/etc]
- Styling: [Tailwind/CSS Modules/etc]
- Build: [Vite/Next.js/etc]

**Backend:**
- Framework: [Express/FastAPI/Django/etc]
- Language: [TypeScript/Python/Go/etc]
- API Style: [REST/GraphQL/tRPC/etc]

**Database:**
- Primary: [Postgres/MySQL/MongoDB/etc]
- Caching: [Redis/Memcached/none]

**Auth:**
- Strategy: [JWT/OAuth/Sessions/etc]
- Provider: [Custom/Auth0/Supabase/etc]

**Deployment:**
- Hosting: [Vercel/Railway/AWS/etc]
- CI/CD: [GitHub Actions/etc]

## 3. System Components

### Frontend Components
- [Component 1]: [Responsibility]
- [Component 2]: [Responsibility]

### Backend Services
- [Service 1]: [Responsibility]
- [Service 2]: [Responsibility]

### Data Layer
- [Model 1]: [Purpose]
- [Model 2]: [Purpose]

## 4. Data Models

### User
```typescript
{
  id: string
  email: string
  passwordHash: string
  createdAt: Date
  updatedAt: Date
}
```

### [Other Models]
[Similar structure]

## 5. API Design

### Authentication
- POST /api/auth/register - Register new user
- POST /api/auth/login - Login user, return JWT
- POST /api/auth/logout - Logout user

### [Other Endpoints]
[Similar structure with request/response examples]

## 6. Security Considerations

**Authentication:**
- Password hashing: bcrypt with salt rounds = 12
- JWT tokens: HS256, 24-hour expiry
- Session management: HTTP-only cookies

**Input Validation:**
- All endpoints validate input schemas
- SQL injection prevention via parameterized queries
- XSS prevention via output sanitization

**Authorization:**
- Role-based access control (RBAC)
- Resource ownership checks

## 7. Error Handling

**Client Errors (4xx):**
- 400: Bad Request (validation errors)
- 401: Unauthorized (auth required)
- 403: Forbidden (insufficient permissions)
- 404: Not Found

**Server Errors (5xx):**
- 500: Internal Server Error (logged, generic message to client)
- 503: Service Unavailable (during maintenance)

## 8. Testing Strategy

**Unit Tests:**
- All business logic functions
- All data models
- Target coverage: 80%+

**Integration Tests:**
- API endpoints
- Database operations
- Authentication flows

**E2E Tests:**
- Critical user paths
- Authentication flow
- Core feature workflows

## 9. Deployment

**Development:**
```bash
npm run dev  # Frontend on :3000
npm run server  # Backend on :3001
```

**Production:**
- Frontend: Deploy to Vercel/Netlify
- Backend: Deploy to Railway/Fly.io
- Database: Managed Postgres (Supabase/RDS)
- Secrets: Environment variables

## 10. Out of Scope (Explicit Non-Goals)

[List what we WON'T build in v1]
- Real-time features (WebSockets)
- Social login (OAuth providers)
- Advanced analytics
- Mobile app
- [etc]

## 11. Architecture Score

**Self-Assessment:**
- A. Requirements Alignment: [X/25]
- B. Maintainability & Clarity: [X/20]
- C. Scalability & Performance: [X/15]
- D. Security & Correctness: [X/15]
- E. Developer Velocity: [X/15]
- F. Cost & Ops Simplicity: [X/10]

**Total Score: [X/100]**

**Justification:**
[Brief explanation of scoring decisions]
```

### task_graph.md Template

```markdown
# Task Graph: [App Name]

## Phase 1: Setup

### task_001: Initialize repository
- **Description:** Set up repo structure, dependencies, config files
- **Dependencies:** []
- **Workstream:** infra
- **Touch-set:** ["package.json", "tsconfig.json", ".gitignore", "README.md"]
- **Estimated:** 0.5 hours
- **Acceptance:**
  - Repo initialized with git
  - Dependencies installable
  - TypeScript configured

### task_002: Database setup
- **Description:** Set up database schema, migrations, connection
- **Dependencies:** [task_001]
- **Workstream:** backend
- **Touch-set:** ["src/db/**", "migrations/**"]
- **Estimated:** 1 hour
- **Acceptance:**
  - Database connects successfully
  - Migrations run without errors
  - Connection pooling configured

## Phase 2: Core Features

### task_003: User model & auth backend
- **Description:** Implement user model, registration, login endpoints
- **Dependencies:** [task_002]
- **Workstream:** backend
- **Touch-set:** ["src/auth/**", "src/models/user.ts", "tests/auth/**"]
- **Estimated:** 3 hours
- **Acceptance:**
  - Users can register
  - Users can login
  - JWT tokens generated
  - Passwords hashed with bcrypt
  - All endpoints tested

### task_004: Frontend auth UI
- **Description:** Login, registration, and auth state management
- **Dependencies:** [task_003]
- **Workstream:** frontend
- **Touch-set:** ["src/components/Auth/**", "src/hooks/useAuth.ts", "src/contexts/AuthContext.tsx"]
- **Estimated:** 2 hours
- **Acceptance:**
  - Login form functional
  - Registration form functional
  - Auth state persisted
  - Protected routes working

[Continue for all tasks...]

## Dependency Graph

```
task_001 (infra) → task_002 (backend) → task_003 (backend)
                                      ↓
                                    task_004 (frontend)
                                      ↓
                              [parallel tasks...]
```

## Parallel Execution Analysis

**Can run in parallel (disjoint touch-sets):**
- task_005 + task_006 (different file patterns)
- task_007 + task_008 (frontend vs backend)

**Must run serially (shared files):**
- task_003 must complete before task_004 (shared types)
- task_009 must complete before task_010 (shared schema)
```

---

## Touch-Set Validation Script

Use this to validate touch-sets after task completion:

```bash
#!/bin/bash
# validate_touchset.sh

TASK_ID=$1
TOUCH_SET_FILE="/apps/$APP_SLUG/20_planning/tasks/${TASK_ID}_touchset.txt"
CHANGED_FILES=$(git diff --name-only HEAD~1)

# Read allowed patterns from touch-set
ALLOWED_PATTERNS=$(cat "$TOUCH_SET_FILE")

# Check each changed file
while IFS= read -r file; do
  MATCHED=false
  while IFS= read -r pattern; do
    if [[ "$file" == $pattern ]]; then
      MATCHED=true
      break
    fi
  done <<< "$ALLOWED_PATTERNS"
  
  if [ "$MATCHED" = false ]; then
    echo "❌ Touch-set violation: $file not in allowed patterns"
    exit 1
  fi
done <<< "$CHANGED_FILES"

echo "✅ Touch-set validation passed"
exit 0
```

---

## Cost Tracking Template

Track in `30_execution/logs/cost_tracking.md`:

```markdown
# Cost Tracking: [App Name]

## Summary
- Total time: [X hours]
- Total tasks: [X]
- Retries needed: [X]
- Local LLM usage: [X%]
- Cloud fallback usage: [X%]

## Per-Task Breakdown

### task_001: Initialize repository
- Model: ollama/qwen2.5-coder:32b
- Duration: 5 minutes
- Tokens: ~2,000 input, ~5,000 output
- Retries: 0
- Status: Success

### task_002: Database setup
- Model: ollama/qwen2.5-coder:32b
- Duration: 8 minutes
- Tokens: ~3,000 input, ~8,000 output
- Retries: 1 (connection string error)
- Status: Success

[Continue for all tasks...]

## Resource Usage
- GPU hours: [X hours]
- Electricity: ~[X kWh] @ $0.15/kWh = $[X]
- Total cost: $[X]
```

---

## Subagent Configuration Best Practices

### For Architecture Generation (Reasoning-Heavy):
```json
{
  "tool": "subagents",
  "task": "[task description]",
  "timeout": 1800,
  "model": "ollama/deepseek-r1:32b"  // Use reasoning model
}
```

### For Code Execution (Generation-Heavy):
```json
{
  "tool": "subagents",
  "task": "[task description]",
  "timeout": 1800,
  "model": "ollama/qwen2.5-coder:32b"  // Use code generation model
}
```

### For Simple Tasks (Fast):
```json
{
  "tool": "subagents",
  "task": "[task description]",
  "timeout": 600,
  "model": "ollama/qwen2.5-coder:14b"  // Use smaller, faster model
}
```

---

## Memory Patterns

### Good Memory Entries

```markdown
# 2026-01-27

## Apps Completed
- todoapp: Todo list with auth (2 hours, 0 retries)

## Key Decisions
- Used JWT instead of sessions (stateless, easier to scale)
- PostgreSQL over MongoDB (relational data, better for this use case)

## Problems Encountered
- Task 003: Forgot to hash passwords initially
- Fix: Added bcrypt middleware to registration endpoint
- Lesson: Always check security in first pass

## Patterns That Worked
- Touch-set isolation prevented conflicts
- Best-of-3 architecture caught scaling issue in candidate B
- Qwen Coder 32B handled CRUD operations perfectly

## Patterns to Avoid
- Don't parallelize tasks that share database schema files
- Don't skip input validation (caught by reviewer)

## For Next Time
- Add password strength requirements to USER model
- Consider rate limiting for auth endpoints
- Add refresh token logic (not in current architecture)
```

---

## Cursor CLI Integration Patterns

When executor agents need to call Cursor CLI via exec tool:

### Basic Pattern:
```json
{
  "tool": "exec",
  "command": "cd /apps/todoapp/repo && agentchat 'Implement user authentication following architecture at ../20_planning/architecture_final.md. Include bcrypt password hashing, JWT generation, input validation, and comprehensive tests. Touch-set: src/auth/**, tests/auth/**'",
  "background": true,
  "timeout": 1800,
  "workdir": "/apps/todoapp/ws_backend"
}
```

### With Environment Variables:
```json
{
  "tool": "exec",
  "command": "agentchat '[task description]'",
  "workdir": "/apps/todoapp/repo",
  "env": {
    "OPENCODE_MODEL_NAME": "qwen2.5-coder:32b",
    "CURSOR_MODE": "agent"
  },
  "background": true,
  "timeout": 1800
}
```

---

## Common Patterns & Solutions

### Pattern: User asks for "simple CRUD app"
**Response:**
1. Clarify: "What entities? Auth required? API only or with UI?"
2. Default to: REST API + basic UI + JWT auth + PostgreSQL
3. Architecture scores typically 75-85/100
4. Execution time: 1-2 hours with local LLMs

### Pattern: User asks for "MVP of X"
**Response:**
1. Define MVP scope: "What's the minimum to validate the idea?"
2. Trim features aggressively
3. Focus on one core workflow
4. Skip nice-to-haves (polish, admin panels, analytics)

### Pattern: Executor reports touch-set violation
**Response:**
1. Read the git diff
2. Identify which file violated the rule
3. Determine if file should be in touch-set (missing from planning)
4. OR if executor went out of scope (needs correction)
5. Update task definition or fix executor behavior

### Pattern: Architecture candidates all score <70
**Response:**
1. Review requirements - are they unclear?
2. Review decisions - are assumptions wrong?
3. Generate 3 new candidates with clearer guidance
4. Consider requesting user input if requirements are ambiguous

### Pattern: Multiple tasks stuck waiting for shared file
**Response:**
1. Identify the blocking file (e.g., shared types, schema)
2. Create a dedicated task to create that file first
3. Add as dependency to blocked tasks
4. Ensures serial execution for shared resources
