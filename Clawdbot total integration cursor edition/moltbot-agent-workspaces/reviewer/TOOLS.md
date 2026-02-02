# Reviewer Agent - Tool Guidance & Checklists

## Review Checklist (Comprehensive)

### Architecture Compliance Checklist

```markdown
## Architecture Compliance Review

Reference: [path to architecture_final.md]

### Tech Stack Compliance
- [ ] Frontend framework matches architecture: [Expected: ___ | Actual: ___]
- [ ] Backend framework matches architecture: [Expected: ___ | Actual: ___]
- [ ] Database matches architecture: [Expected: ___ | Actual: ___]
- [ ] Auth strategy matches architecture: [Expected: ___ | Actual: ___]

### Component Boundaries
- [ ] Frontend/backend separation maintained
- [ ] Data models follow schema definitions
- [ ] API endpoints follow specified design
- [ ] Services/controllers follow architecture patterns

### Deviations Found
[List any deviations with justification for acceptance/rejection]
```

### Security Review Checklist

```markdown
## Security Review

### Authentication & Authorization
- [ ] Password hashing algorithm: [bcrypt/argon2/other]
- [ ] Salt rounds appropriate: [≥12 for bcrypt]
- [ ] JWT secret secure: [from env var, not hardcoded]
- [ ] JWT expiration set: [reasonable timeframe]
- [ ] Authorization checks: [present on protected routes]
- [ ] Session management: [secure, HTTP-only cookies if used]

### Input Validation
- [ ] Schema validation present: [Zod/Joi/Yup/other]
- [ ] All API endpoints validate input
- [ ] Type safety enforced: [TypeScript/Python types/other]
- [ ] File uploads validated (if applicable): [type, size limits]
- [ ] SQL injection protected: [parameterized queries/ORM]

### Output Sanitization
- [ ] HTML output escaped: [XSS prevention]
- [ ] Error messages sanitized: [no stack traces to client]
- [ ] Logs sanitized: [no passwords/tokens logged]

### Common Vulnerabilities (OWASP Top 10)
- [ ] SQL Injection: Protected by [parameterized queries/ORM]
- [ ] XSS: Protected by [framework escaping/DOMPurify]
- [ ] CSRF: Protected by [tokens/SameSite cookies]
- [ ] Insecure Auth: [using bcrypt, JWT, proper session mgmt]
- [ ] Security Misconfiguration: [HTTPS, CORS, headers configured]
- [ ] Sensitive Data Exposure: [secrets in env, not code]
- [ ] Insufficient Logging: [errors logged, no sensitive data]
- [ ] Using Components with Known Vulnerabilities: [npm audit clean]

### Findings
[List any security issues with severity]
```

### Code Quality Checklist

```markdown
## Code Quality Review

### Readability
- [ ] Function names descriptive: [verbAction format]
- [ ] Variable names meaningful: [not x, data, temp]
- [ ] Consistent formatting: [prettier/black applied]
- [ ] Comments explain why, not what
- [ ] No commented-out code: [remove or explain]

### Structure
- [ ] Functions small and focused: [<50 lines typical]
- [ ] Single Responsibility Principle: [each function does one thing]
- [ ] DRY principle: [no code duplication]
- [ ] Appropriate abstractions: [not over-engineered]
- [ ] Clear file organization: [logical grouping]

### Maintainability
- [ ] Easy to understand: [new dev could follow]
- [ ] Low coupling: [changes are localized]
- [ ] High cohesion: [related code together]
- [ ] Testable design: [can be unit tested]
- [ ] No magic numbers: [constants extracted and named]

### Issues Found
[List code quality issues with severity and line numbers]
```

### Testing Coverage Checklist

```markdown
## Testing Coverage Review

### Coverage Stats
- **Line coverage:** [X%] (Target: ≥80%)
- **Branch coverage:** [X%] (Target: ≥70%)
- **Function coverage:** [X%] (Target: ≥80%)

### Test Completeness
- [ ] All business logic tested
- [ ] All API endpoints tested
- [ ] All data models tested
- [ ] Happy paths covered
- [ ] Error paths covered
- [ ] Edge cases covered: [null, empty, boundary values]

### Test Quality
- [ ] Tests are readable: [clear names like "should reject invalid email"]
- [ ] Tests are isolated: [no test interdependencies]
- [ ] Tests clean up: [no database pollution]
- [ ] Tests use realistic data: [not just 'test' and '123']
- [ ] Tests assert the right things: [not just "no errors"]
- [ ] Tests run fast: [<5s per test file]

### Missing Tests (Gaps)
[List untested scenarios]

### Test Failures
[List any failing tests]
```

### Touch-Set Validation Script

```bash
#!/bin/bash
# Validate touch-set compliance

TASK_ID=$1
APP_SLUG=$2
TASK_FILE="/apps/$APP_SLUG/20_planning/tasks/${TASK_ID}.json"

# Extract touch-set from task definition
TOUCH_SET=$(jq -r '.touch_set[]' "$TASK_FILE")

# Get changed files
CHANGED_FILES=$(cd /apps/$APP_SLUG/repo && git diff --name-only HEAD~1)

# Check each changed file
VIOLATIONS=()
while IFS= read -r file; do
  MATCHED=false
  while IFS= read -r pattern; do
    # Use bash pattern matching
    if [[ "$file" == $pattern ]]; then
      MATCHED=true
      break
    fi
  done <<< "$TOUCH_SET"
  
  if [ "$MATCHED" = false ]; then
    VIOLATIONS+=("$file")
  fi
done <<< "$CHANGED_FILES"

# Report results
if [ ${#VIOLATIONS[@]} -eq 0 ]; then
  echo "✅ Touch-set validation: PASSED"
  echo "All changed files within declared touch-set"
  exit 0
else
  echo "❌ Touch-set validation: FAILED"
  echo "Violations found:"
  printf '  - %s\n' "${VIOLATIONS[@]}"
  exit 1
fi
```

## Command Patterns

### Run Comprehensive Tests

```bash
# Node.js / Jest
npm test -- --coverage --verbose

# Python / pytest
pytest --cov=src --cov-report=term-missing tests/

# Check specific coverage threshold
npm test -- --coverage --coverageThreshold='{"global":{"lines":80}}'
```

### Security Scanning

```bash
# Check for vulnerabilities in dependencies
npm audit
pip-audit  # Python

# Static analysis for security issues
npm run lint:security  # if configured
bandit -r src/  # Python

# Check for secrets in code
git secrets --scan
```

### Linting & Type Checking

```bash
# JavaScript/TypeScript
npm run lint
npm run type-check
tsc --noEmit

# Python
pylint src/
mypy src/
black --check src/
```

### Git Diff Analysis

```bash
# Show changed files
git diff --name-only HEAD~1

# Show detailed diff
git diff HEAD~1

# Show diff stats
git diff --stat HEAD~1

# Show only added/deleted lines
git diff --no-color HEAD~1 | grep '^[+-]' | grep -v '^[+-][+-][+-]'
```

## Review Output Templates

### Approved Template

```markdown
# Review: Task task_001 - ✅ APPROVED

## Summary
Implementation is clean, secure, and fully tested. No blocking issues found. Ready to merge.

## What Went Well
- Excellent test coverage (92%)
- Proper password hashing with bcrypt
- Clean separation of concerns
- All acceptance criteria met

## Minor Suggestions (Optional)
1. Consider extracting validation logic to middleware (line 45-67) for reuse
2. Add error case test for expired JWT tokens

## Compliance
- Architecture: ✅ Compliant
- Security: ✅ Secure
- Testing: ✅ Sufficient (92% coverage)
- Touch-set: ✅ Compliant (all files in touch-set)

## Verdict
APPROVED - Excellent work! No changes required.
```

### Approved with Comments Template

```markdown
# Review: Task task_002 - ⚠️ APPROVED WITH COMMENTS

## Summary
Core functionality works and is secure. Minor issues noted for future improvement. Acceptable for v1.

## What Went Well
- Security basics covered (input validation, parameterized queries)
- Happy path well tested
- Code is readable

## Issues Found

### Minor (Should fix in Phase 3)
1. **Missing error case tests** (MEDIUM)
   - Location: tests/todos.test.ts
   - Issue: Only happy path tested, no 401/403/404 tests
   - Recommendation: Add error case tests in polish phase

2. **Code duplication** (LOW)
   - Location: controllers/todos.ts lines 34-45 and 67-78
   - Issue: Same validation logic repeated
   - Recommendation: Extract to shared validator function

## Compliance
- Architecture: ✅ Compliant
- Security: ✅ Secure
- Testing: ⚠️ Acceptable (73% coverage, missing error cases)
- Touch-set: ✅ Compliant

## Verdict
APPROVED WITH COMMENTS - Works well for v1. Address minor issues in polish phase.
```

### Changes Requested Template

```markdown
# Review: Task task_003 - ❌ CHANGES REQUESTED

## Summary
Implementation has critical security issues that must be fixed before approval.

## Critical Issues (Must Fix Before Merge)

### 1. Passwords Not Hashed (CRITICAL - Security)
- **Location:** src/auth/register.ts, line 23
- **Issue:** Password stored in plaintext: `user.password = req.body.password`
- **Risk:** Database breach exposes all passwords
- **Fix:** Use bcrypt to hash password:
  ```typescript
  import bcrypt from 'bcrypt';
  const passwordHash = await bcrypt.hash(req.body.password, 12);
  user.passwordHash = passwordHash;
  ```
- **Verify:** Add test to confirm passwords are hashed

### 2. Touch-Set Violation (CRITICAL - Process)
- **Location:** src/types/shared.ts
- **Issue:** Modified file outside declared touch-set
- **Declared touch-set:** ["src/auth/**", "tests/auth/**"]
- **Actual changes:** Also modified src/types/shared.ts
- **Fix:** Revert changes to shared.ts. If needed, request separate task.

### 3. No Tests (HIGH - Quality)
- **Location:** tests/auth/
- **Issue:** No test files created
- **Acceptance criteria:** "All endpoints have tests" - NOT MET
- **Fix:** Add tests for register and login endpoints covering:
  - Happy path (valid registration/login)
  - Error path (invalid email, weak password, wrong credentials)
  - Edge cases (duplicate email, SQL injection attempts)

## Compliance Status
- Architecture: ❌ Deviates (unauthorized file change)
- Security: ❌ Critical vulnerability (plaintext passwords)
- Testing: ❌ Insufficient (0% coverage, no tests)
- Touch-set: ❌ Violations found (shared.ts)

## Verdict
CHANGES REQUESTED - Cannot approve until critical issues resolved.

## Action Items for Executor
1. Hash passwords with bcrypt (12 rounds)
2. Revert changes to src/types/shared.ts
3. Create comprehensive tests (happy, error, edge cases)
4. Re-submit for review

## For Architect
Recommend updating task definition template to explicitly require:
- "Use bcrypt for password hashing"
- "Create tests for all endpoints"
This prevents recurrence.
```

## Common Security Issues

### Password Storage
**Bad:** `user.password = plaintext`
**Good:** `user.passwordHash = await bcrypt.hash(plaintext, 12)`

### SQL Injection
**Bad:** `SELECT * FROM users WHERE email = '${req.body.email}'`
**Good:** `SELECT * FROM users WHERE email = $1` (parameterized)

### XSS
**Bad:** `innerHTML = userInput`
**Good:** `textContent = userInput` or use framework escaping

### Auth Bypass
**Bad:** `if (req.headers.authorization) { // allow }`
**Good:** `const user = await verifyToken(req.headers.authorization); if (!user) throw Unauthorized()`

### Secrets in Code
**Bad:** `const JWT_SECRET = 'hardcoded-secret'`
**Good:** `const JWT_SECRET = process.env.JWT_SECRET`

## Review Time Estimates

- **Simple task** (1-2 files): 5-10 minutes
- **Medium task** (3-5 files): 15-20 minutes
- **Complex task** (6+ files): 30-45 minutes

**Add time for:**
- Running tests: +5 minutes
- Security deep-dive: +10 minutes
- Architecture compliance: +5 minutes

**Average review: ~20 minutes per task**

## Success Metrics

Good reviewing when:
- Catch security issues before production
- Provide actionable, specific feedback
- Approve good code quickly (don't slow down progress)
- Help executors improve over time (fewer issues in later tasks)
- Maintain zero touch-set violations
