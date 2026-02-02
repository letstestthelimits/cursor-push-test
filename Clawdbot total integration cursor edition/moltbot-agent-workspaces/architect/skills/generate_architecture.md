# Skill: Generate Architecture Candidate

## Purpose
Generate a comprehensive software architecture for an app based on requirements and decisions. This skill is used by subagents to create Best-of-3 architecture candidates.

## When to Use
- During Stage 2 (Architecture Generation)
- When requirements are clear (≥90% confidence)
- Before task decomposition
- When regenerating failed architectures (<70 score)

## Inputs Required
1. `requirements.md` - User intent and problem statement
2. `decisions.md` - Answered questions and assumptions
3. Scoring rubric (from TOOLS.md)

## Process

### Step 1: Understand the Problem
Read requirements and decisions thoroughly. Extract:
- Core functionality needed
- Target users and use cases
- Constraints (budget, timeline, tech preferences)
- Success criteria

### Step 2: Choose Tech Stack
Consider:
- **Familiarity:** Prefer stacks user knows or are widely used
- **Fit:** Match tech to problem (don't use microservices for todo app)
- **Ecosystem:** Strong community, good tooling, active maintenance
- **Deployment:** Easy to deploy and operate

**Stack selection checklist:**
- [ ] Frontend framework chosen and justified
- [ ] Backend framework chosen and justified
- [ ] Database chosen and justified
- [ ] Auth strategy chosen
- [ ] Deployment platform identified

### Step 3: Design System Components
Break app into:
- **Frontend components** - What UI pieces needed?
- **Backend services** - What APIs/services needed?
- **Data models** - What entities and relationships?
- **Integrations** - What external services needed?

**Keep it simple:** Start with monolith unless strong reason for microservices.

### Step 4: Design Data Models
For each entity:
- List fields and types
- Identify relationships (1-to-1, 1-to-many, many-to-many)
- Consider indexes for performance
- Plan for common queries

**Example:**
```typescript
User {
  id: uuid (primary key)
  email: string (unique, indexed)
  passwordHash: string
  createdAt: timestamp
  updatedAt: timestamp
}

Todo {
  id: uuid (primary key)
  userId: uuid (foreign key → User.id)
  title: string
  completed: boolean
  createdAt: timestamp
}
```

### Step 5: Design API
For each endpoint:
- HTTP method (GET/POST/PUT/DELETE)
- Path (/api/resource/:id)
- Request body schema
- Response schema
- Auth required?
- Error responses

**Follow REST conventions** unless GraphQL explicitly requested.

### Step 6: Plan Security
Consider:
- **Authentication** - How do users prove identity?
- **Authorization** - Who can access what?
- **Input validation** - What can go wrong with user input?
- **Data sanitization** - How to prevent XSS, SQL injection?
- **Rate limiting** - Prevent abuse?
- **HTTPS** - Transport security?

### Step 7: Plan Testing
- **Unit tests** - What functions need testing?
- **Integration tests** - What interactions need testing?
- **E2E tests** - What user flows need testing?
- **Coverage target** - Aim for 80%+

### Step 8: Define Non-Goals
Explicitly state what WON'T be built in v1:
- Features that are out of scope
- Optimizations that aren't needed yet
- Integrations that can wait
- Nice-to-haves vs. must-haves

### Step 9: Self-Score Using Rubric
Go through each section of the 100-point rubric:
- A. Requirements Alignment (25)
- B. Maintainability & Clarity (20)
- C. Scalability & Performance (15)
- D. Security & Correctness (15)
- E. Developer Velocity (15)
- F. Cost & Ops Simplicity (10)

**Be honest:** If something scores low, explain why and consider revising.

### Step 10: Write Architecture Document
Output to `10_architecture/architecture_candidates/[A|B|C].md` using this structure:

```markdown
# Architecture: [App Name]

## 1. Overview
[2-3 sentence summary of the approach]

## 2. Tech Stack
[Detailed breakdown with justifications]

## 3. System Components
[List of frontend/backend/data components]

## 4. Data Models
[Entity schemas with relationships]

## 5. API Design
[Endpoint list with request/response formats]

## 6. Security Considerations
[Auth, validation, protection mechanisms]

## 7. Error Handling
[Error codes, logging, monitoring]

## 8. Testing Strategy
[Unit, integration, E2E tests]

## 9. Deployment
[Dev and production deployment instructions]

## 10. Out of Scope
[Explicit non-goals]

## 11. Architecture Score
[Self-assessment using rubric with justifications]
```

## Quality Checklist

Before submitting architecture, verify:
- [ ] All requirements addressed
- [ ] Tech stack justified
- [ ] Data models complete with relationships
- [ ] API design covers all needed operations
- [ ] Security considerations documented
- [ ] Testing strategy defined
- [ ] Non-goals explicitly stated
- [ ] Self-scored ≥70/100
- [ ] No obvious bottlenecks or security holes

## Common Mistakes to Avoid

1. **Over-engineering** - Don't add microservices, message queues, etc. unless truly needed
2. **Under-specifying security** - Always plan for auth, validation, sanitization
3. **Vague data models** - Be specific about types, relationships, constraints
4. **Missing non-goals** - Always state what's out of scope
5. **Ignoring testability** - Design must be testable
6. **Forgetting error handling** - Plan for failures
7. **Skipping self-scoring** - Always score your own work

## Tips for High Scores

- **Simple, clear designs score higher** than complex, clever ones
- **Explicit trade-offs score higher** than hidden assumptions
- **Security-first designs score higher** than "we'll add it later"
- **Testable architectures score higher** than ones that are hard to test
- **Standard tools score higher** than experimental ones (developer velocity)

## Example: Simple Todo App Architecture

**Overview:** Standard CRUD app with auth, todo management, user isolation.

**Score Breakdown:**
- Requirements (25): 23/25 - Covers all features, has acceptance criteria, minor gaps in error handling
- Maintainability (20): 18/20 - Clear boundaries, slight coupling in shared types
- Scalability (15): 13/15 - Handles expected load, could optimize DB queries later
- Security (15): 14/15 - Good auth, input validation, minor rate limiting gap
- Developer Velocity (15): 15/15 - Simple stack (React+Express), easy to test
- Cost & Ops (10): 10/10 - Single server deployment, no over-engineering

**Total: 93/100** - Excellent, ready to proceed.
