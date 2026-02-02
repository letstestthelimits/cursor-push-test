# Skill: Score Architecture Candidate

## Purpose
Objectively score architecture candidates using the 100-point rubric. This ensures consistent, unbiased evaluation of architecture quality.

## When to Use
- After each architecture candidate is generated (Best-of-3)
- When comparing multiple approaches
- When validating revised architectures
- Before presenting to user for approval

## Scoring Rubric

### A. Requirements Alignment (25 points)

#### In-scope coverage (10 points)
**Question:** Does this architecture address all stated requirements?

- **10 pts:** Every requirement has clear implementation path. Nothing missing.
- **7 pts:** Most requirements covered. Minor gaps are acceptable workarounds.
- **4 pts:** Some requirements missing or implementation path unclear.
- **0 pts:** Major requirements ignored or fundamental misunderstanding.

**How to evaluate:**
1. List each requirement from requirements.md
2. Find where each is addressed in architecture
3. Check if implementation approach is clear and realistic

#### Edge cases & non-happy paths (5 points)
**Question:** Does it handle errors, validation, and edge cases?

- **5 pts:** Comprehensive error handling at all layers. Input validation. Edge cases documented.
- **3 pts:** Basic error handling present. Major edge cases covered.
- **1 pt:** Minimal error handling. Edge cases mostly ignored.
- **0 pts:** No error handling or validation strategy.

**How to evaluate:**
1. Check for input validation strategy
2. Check for error response definitions (400, 401, 403, 404, 500)
3. Look for edge case handling (empty lists, null values, concurrent operations)

#### Explicit non-goals (5 points)
**Question:** Is it clear what won't be built?

- **5 pts:** Clear, explicit list of out-of-scope features with rationale.
- **3 pts:** Some non-goals mentioned but could be clearer.
- **1 pt:** Vague about scope boundaries.
- **0 pts:** No non-goals specified, scope unbounded.

**How to evaluate:**
1. Look for "Out of Scope" or "Non-Goals" section
2. Check if it's explicit (not vague "advanced features")
3. Verify rationale is provided (why it's out of scope)

#### Testable acceptance criteria (5 points)
**Question:** Can we objectively determine if requirements are met?

- **5 pts:** Every feature has clear, measurable pass/fail criteria.
- **3 pts:** Most features have acceptance criteria.
- **1 pt:** Vague criteria like "works well" or "looks good".
- **0 pts:** No acceptance criteria defined.

**How to evaluate:**
1. Check if criteria are binary (pass/fail, not subjective)
2. Check if they're measurable ("login works" not "good UX")
3. Check if all features are covered

---

### B. Maintainability & Clarity (20 points)

#### Clear boundaries (8 points)
**Question:** Are modules/services/layers well-separated?

- **8 pts:** Single responsibility principle followed. Clear interfaces between components.
- **6 pts:** Good boundaries with minor overlaps acceptable.
- **4 pts:** Some boundary confusion, leaky abstractions.
- **0 pts:** Tangled, unclear boundaries. Spaghetti architecture.

**How to evaluate:**
1. Can you change frontend without touching backend?
2. Can you swap database without rewriting business logic?
3. Are concerns separated (auth, data, presentation)?

#### Low coupling / high cohesion (6 points)
**Question:** Are components independent and focused?

- **6 pts:** Components minimally dependent. Easy to change one without affecting others.
- **4 pts:** Some coupling, manageable.
- **2 pts:** High coupling, changes ripple through system.
- **0 pts:** Tightly coupled, fragile architecture.

**How to evaluate:**
1. Count dependencies between components
2. Check if shared state is minimal
3. Verify components have single, focused purpose

#### Readable structure (6 points)
**Question:** Could a new developer understand this quickly?

- **6 pts:** New dev could understand architecture in <30 minutes.
- **4 pts:** Understandable with some effort and questions.
- **2 pts:** Confusing, requires significant study.
- **0 pts:** Incomprehensible without extensive explanation.

**How to evaluate:**
1. Is there a clear entry point?
2. Is folder structure logical?
3. Are naming conventions clear?
4. Is there excessive abstraction or indirection?

---

### C. Scalability & Performance (15 points)

#### Reasonable scaling model (5 points)
**Question:** Can this handle growth?

- **5 pts:** Handles 10x growth without architecture changes.
- **3 pts:** Handles 3-5x growth.
- **1 pt:** Doesn't scale beyond initial use case.
- **0 pts:** Will break immediately at scale.

**How to evaluate:**
1. Database can handle load (indexes, query patterns)?
2. Stateless design allows horizontal scaling?
3. No hardcoded limits?

#### No obvious bottlenecks (5 points)
**Question:** Are there single points of failure or congestion?

- **5 pts:** No single point of failure. Load distributed well.
- **3 pts:** Minor bottlenecks, acceptable for v1.
- **1 pt:** Clear bottlenecks that will cause problems.
- **0 pts:** Major bottlenecks ignored (single DB, no caching, etc.).

**How to evaluate:**
1. Is database the only data store (could become bottleneck)?
2. Are there synchronous operations that should be async?
3. Is there a single server handling everything?

#### Appropriate async/caching (5 points)
**Question:** Is async/caching used where it should be?

- **5 pts:** Smart use of async for I/O, caching for frequently accessed data.
- **3 pts:** Basic async/caching present.
- **1 pt:** Missing obvious opportunities.
- **0 pts:** Everything synchronous, no caching strategy.

**How to evaluate:**
1. Are long-running operations async (email sending, file processing)?
2. Is frequently accessed data cached (user sessions, static content)?
3. Are database queries optimized?

---

### D. Security & Correctness (15 points)

#### Sound auth/authz (5 points)
**Question:** Is authentication and authorization secure?

- **5 pts:** Proper authn (bcrypt, JWT), authz (RBAC/ABAC), session mgmt.
- **3 pts:** Basic auth present, some gaps.
- **1 pt:** Weak auth implementation (plaintext passwords, no sessions).
- **0 pts:** No auth or fundamentally broken.

**How to evaluate:**
1. Are passwords hashed (bcrypt, argon2)?
2. Are sessions/tokens secure (HTTP-only cookies, JWT with expiry)?
3. Is authorization checked (not just authentication)?

#### Clear data boundaries (5 points)
**Question:** Is user input validated and output sanitized?

- **5 pts:** Input validation with schemas, output sanitization, type safety.
- **3 pts:** Basic validation present.
- **1 pt:** Minimal validation.
- **0 pts:** No validation, raw user input used directly.

**How to evaluate:**
1. Is input validated before processing (schema validation)?
2. Is output sanitized before rendering (XSS prevention)?
3. Is type safety enforced (TypeScript, Pydantic)?

#### No obvious foot-guns (5 points)
**Question:** Is it protected against common vulnerabilities?

- **5 pts:** Protected against OWASP Top 10 (SQL injection, XSS, CSRF, etc.).
- **3 pts:** Most vulnerabilities addressed.
- **1 pt:** Some vulnerabilities present.
- **0 pts:** Multiple obvious security holes.

**How to evaluate:**
1. SQL injection: Using parameterized queries or ORM?
2. XSS: Output escaping or framework protection?
3. CSRF: Token protection for state-changing operations?
4. Secrets: Not hardcoded, use env vars?

---

### E. Developer Velocity (15 points)

#### Implementation simplicity (5 points)
**Question:** Is this straightforward to implement?

- **5 pts:** Clear, direct implementation path. No tricky parts.
- **3 pts:** Some complexity, but manageable.
- **1 pt:** Overly complex implementation.
- **0 pts:** Unnecessarily complicated.

**How to evaluate:**
1. Can each component be built independently?
2. Are there circular dependencies?
3. Is setup/configuration simple?

#### Familiar tooling (5 points)
**Question:** Are these tools well-known and proven?

- **5 pts:** Industry-standard, widely-used tools.
- **3 pts:** Mix of familiar and new tools.
- **1 pt:** Mostly unfamiliar or experimental tooling.
- **0 pts:** Obscure or untested tools.

**How to evaluate:**
1. Are tools in top 3 for their category?
2. Is documentation readily available?
3. Is community support strong?

#### Easy testing/debugging (5 points)
**Question:** Can this be easily tested and debugged?

- **5 pts:** Testable design, clear debug points, good DX.
- **3 pts:** Can be tested with some effort.
- **1 pt:** Hard to test, unclear debug strategy.
- **0 pts:** Untestable design, debugging nightmare.

**How to evaluate:**
1. Can components be unit tested in isolation?
2. Are there clear logging points?
3. Can you run locally easily?

---

### F. Cost & Ops Simplicity (10 points)

#### Sensible infra (5 points)
**Question:** Is deployment simple and cost-effective?

- **5 pts:** Single server or simple serverless. Easy to deploy.
- **3 pts:** Moderate complexity, manageable.
- **1 pt:** Complex multi-service deployment.
- **0 pts:** Overengineered infrastructure (Kubernetes for todo app).

**How to evaluate:**
1. How many services need to be deployed?
2. Is CI/CD setup straightforward?
3. Can it run on free tier or low-cost hosting?

#### Avoids over-engineering (5 points)
**Question:** Is this as simple as it can be?

- **5 pts:** YAGNI principle applied, no premature optimization.
- **3 pts:** Some unnecessary complexity, but minor.
- **1 pt:** Significant over-engineering.
- **0 pts:** Massively over-complicated (microservices, event sourcing for CRUD app).

**How to evaluate:**
1. Is every component necessary?
2. Are abstractions justified?
3. Is future flexibility prioritized over current needs?

---

## Output Format

```markdown
# Architecture Score: Candidate [A/B/C]

## Scoring Breakdown

### A. Requirements Alignment: [X/25]
- In-scope coverage: [X/10] - [Justification]
- Edge cases: [X/5] - [Justification]
- Non-goals: [X/5] - [Justification]
- Acceptance criteria: [X/5] - [Justification]

### B. Maintainability & Clarity: [X/20]
- Clear boundaries: [X/8] - [Justification]
- Low coupling: [X/6] - [Justification]
- Readable structure: [X/6] - [Justification]

### C. Scalability & Performance: [X/15]
- Scaling model: [X/5] - [Justification]
- No bottlenecks: [X/5] - [Justification]
- Async/caching: [X/5] - [Justification]

### D. Security & Correctness: [X/15]
- Auth/authz: [X/5] - [Justification]
- Data boundaries: [X/5] - [Justification]
- No foot-guns: [X/5] - [Justification]

### E. Developer Velocity: [X/15]
- Implementation simplicity: [X/5] - [Justification]
- Familiar tooling: [X/5] - [Justification]
- Easy testing: [X/5] - [Justification]

### F. Cost & Ops: [X/10]
- Sensible infra: [X/5] - [Justification]
- Avoids over-engineering: [X/5] - [Justification]

## Total Score: [X/100]

## Strengths
- [What this architecture does particularly well]

## Weaknesses
- [What could be improved]

## Recommendation
[Accept / Revise / Reject] + [Reasoning]
```

## Tips for Consistent Scoring

- **Be objective** - Don't favor your own work
- **Be specific** - Provide concrete examples in justifications
- **Be consistent** - Use same standards across all candidates
- **Be honest** - If something scores low, say so and explain why
- **Compare to rubric** - Not to perfect architecture, but to scoring criteria
