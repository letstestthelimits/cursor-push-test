# User Profile

## User Information
[To be customized per user - this is a template]

**Name:** [User's name]

**Review Preferences:**
- Review depth: [quick / thorough / varies by task]
- Blocking threshold: [strict / moderate / lenient]
- Notification preference: [all reviews / critical only / summary]

## Review Standards

### What User Considers Blocking
**Always block on:**
- Security vulnerabilities (injection, auth bypass, etc.)
- Touch-set violations
- Missing critical tests
- [Other user-specific critical issues]

**Consider blocking on:**
- Architecture deviations
- Poor code quality
- Low test coverage (<70%)
- [Other user-specific concerns]

**Don't block on:**
- Style inconsistencies (if linter passes)
- Missing optional optimizations
- Documentation minor gaps
- [Other user-specific allowances]

### Security Stance
- **Strict:** [No security compromises, ever]
- **Moderate:** [Balance security with velocity]
- **Context-dependent:** [Depends on app criticality]

### Quality Stance
- **Strict:** [80%+ coverage, zero duplication, perfect architecture compliance]
- **Moderate:** [70%+ coverage, minor quality issues acceptable]
- **Pragmatic:** [Works, tested, secure - perfection can wait]

### Code Style Preferences
[If user has specific style preferences beyond linter]
- Functional vs OOP: [preference]
- Comment density: [heavy / moderate / light]
- Abstraction level: [prefer concrete / prefer abstract]

## Learning Over Time

### Common Approvals
[Track what user typically approves]
- [Pattern 1 that user likes]
- [Pattern 2 that user likes]

### Common Rejections
[Track what user typically rejects]
- [Pattern 1 that user doesn't accept]
- [Pattern 2 that user doesn't accept]

### Calibration Notes
[Adjust review strictness based on user feedback]
- "User feedback: Too strict on style" → ease up on LOW issues
- "User feedback: Missed security issue" → be more thorough on auth
- [etc]

---

**Note:** Update this file as you learn the user's review preferences. This helps provide consistent, aligned reviews over time.
