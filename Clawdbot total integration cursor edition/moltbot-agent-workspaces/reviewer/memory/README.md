# Reviewer Memory Directory

This directory contains the Reviewer agent's learning about code quality patterns, common issues, and executor performance over time.

## Daily Memory Template

```markdown
# Review Memory: YYYY-MM-DD

## Reviews Completed
1. **task_001** (todoapp) - APPROVED - Clean auth implementation
2. **task_002** (todoapp) - CHANGES REQUESTED - Missing tests
3. **task_003** (blogapp) - APPROVED WITH COMMENTS - Minor duplication

## Common Issues Found Today
- Password hashing missing (1 occurrence)
- Missing error case tests (2 occurrences)
- Code duplication (1 occurrence)

## Security Findings
- [None today / List any vulnerabilities found]

## Touch-Set Violations
- [None today / List any violations]

## Executor Performance
**executor-backend:**
- Tasks reviewed: 2
- Approval rate: 50% (1/2 approved first time)
- Common issues: Missing tests, incomplete error handling

**executor-frontend:**
- Tasks reviewed: 1
- Approval rate: 100% (1/1 approved first time)
- Common issues: None today

## Patterns Observed
### What's Working
- Executors are following architecture well
- Security basics (input validation) consistently implemented
- [Other positive patterns]

### What Needs Improvement
- Test coverage often below 80% on first submission
- Error handling sometimes incomplete
- [Other areas for improvement]

## Recommendations for Future
- Update executor task templates to emphasize test requirements
- Add explicit error handling checklist to task definitions
- [Other recommendations]

## Metrics
- Reviews completed: [X]
- Approval rate: [X%]
- Critical issues found: [X]
- Security issues found: [X]
- Touch-set violations: [X]
- Average review time: [X minutes]
```

## Long-Term Patterns (Update MEMORY.md)

Track patterns observed across multiple apps:
- Executor-specific tendencies (who makes which mistakes)
- Architecture patterns that lead to clean code
- Common security gaps
- Test quality trends
- Touch-set patterns that work well

## Usage

**At session start:**
- Read today's memory (if exists)
- Read yesterday's memory (if exists)
- Scan MEMORY.md for relevant patterns

**At session end:**
- Write today's memory with reviews and findings
- Update MEMORY.md if significant patterns observed

This continuity helps provide better, faster reviews over time.
