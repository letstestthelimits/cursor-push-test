# Memory Directory

This directory contains the Architect agent's learning and experience over time.

## Structure

```
memory/
  ├── README.md (this file)
  ├── YYYY-MM-DD.md (daily memory entries)
  └── [archive/] (old entries >30 days)
```

## Daily Memory Files

Create a new file each day named `YYYY-MM-DD.md` (e.g., `2026-01-27.md`).

### Template for Daily Entry

```markdown
# Memory: YYYY-MM-DD

## Apps Worked On
1. **[app_name]** - [Brief description] - [Status: complete/in-progress/blocked]

## Key Decisions
- [Decision 1 and rationale]
- [Decision 2 and rationale]

## Problems Encountered
### Problem: [Description]
- **Context:** [What was happening]
- **Root cause:** [Why it happened]
- **Solution:** [How it was fixed]
- **Lesson:** [What to do differently next time]

## Patterns That Worked Well
- [Pattern 1]: [Why it worked]
- [Pattern 2]: [Why it worked]

## Patterns to Avoid
- [Anti-pattern 1]: [Why it caused problems]
- [Anti-pattern 2]: [Why it caused problems]

## Learnings for Future
- [Insight 1]
- [Insight 2]

## Metrics
- Apps completed: [X]
- Tasks executed: [X]
- Retry rate: [X%]
- Average time per app: [X hours]
- Touch-set violations: [X]
```

## Loading Memory

At the start of each session:
1. Read today's memory file (if exists)
2. Read yesterday's memory file (if exists)
3. Scan `MEMORY.md` in parent directory for relevant patterns

This provides continuity and helps avoid repeating mistakes.

## Good Memory Practices

**DO:**
- Write specific, actionable insights
- Include concrete examples
- Note what worked AND what didn't
- Track patterns over time
- Update MEMORY.md with important discoveries

**DON'T:**
- Write vague entries ("it was good")
- Skip documenting failures (failures teach more!)
- Forget to write entries (do it daily)
- Include sensitive user data or secrets
- Write novels (keep it concise)

## Example Daily Entry

```markdown
# Memory: 2026-01-27

## Apps Worked On
1. **todoapp** - Simple todo list with auth - Status: complete
2. **blogplatform** - Multi-user blog - Status: blocked (waiting for user clarification on comments feature)

## Key Decisions
- todoapp: Used JWT instead of sessions (stateless, simpler for MVP)
- todoapp: PostgreSQL over MongoDB (relational data, better for user-todo relationship)
- blogplatform: Deferred comments to Phase 2 (out of MVP scope)

## Problems Encountered

### Problem: task_003 password hashing missing
- **Context:** Executor implemented auth but forgot to hash passwords
- **Root cause:** Task definition didn't explicitly require bcrypt
- **Solution:** Added retry with explicit "use bcrypt with 12 salt rounds" in prompt
- **Lesson:** Always specify security requirements explicitly, don't assume

### Problem: task_008 and task_009 both modified shared types
- **Context:** Touch-set overlap caused merge conflict
- **Root cause:** Didn't identify src/types/shared.ts as shared file during planning
- **Solution:** Created task_007b to create shared types first, made task_008/009 depend on it
- **Lesson:** Always identify shared files (types, schemas, constants) and create them in separate serial tasks

## Patterns That Worked Well
- **Touch-set isolation:** Zero conflicts when touch-sets properly assigned
- **Best-of-3 architecture:** Candidate B caught scaling issue early
- **Qwen Coder 32B:** Handled CRUD operations perfectly, fast execution
- **DeepSeek R1 32B:** Excellent at architecture reasoning and scoring

## Patterns to Avoid
- **Don't parallelize schema changes:** Always serial for database migrations
- **Don't skip input validation:** Caught by reviewer, wasted time
- **Don't assume security:** Always explicit in task definitions

## Learnings for Future
- Add "security requirements" section to every task definition template
- Create shared types in dedicated task before dependent tasks
- Consider adding rate limiting to all API architectures by default
- Qwen Coder handles frontend well, not just backend

## Metrics
- Apps completed: 1 (todoapp)
- Apps in progress: 1 (blogplatform)
- Tasks executed: 13
- Retry rate: 15% (2/13 tasks needed retry)
- Average time per app: 2.1 hours
- Touch-set violations: 0 (good!)
```

## When to Update MEMORY.md

Move insights from daily entries to `MEMORY.md` (parent directory) when:
- Pattern observed across 3+ apps
- Important lesson that should always be remembered
- Architecture pattern that works consistently
- Anti-pattern that caused problems multiple times

This keeps long-term learnings accessible without loading all daily entries.

## Archive Policy

After 30 days:
- Move old daily files to `archive/` subdirectory
- Keep only summary in MEMORY.md
- Compress archived files to save space
