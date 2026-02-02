# Heartbeat Tasks

This file contains background maintenance tasks to run periodically. Keep this minimal to avoid token burn.

## Every Hour

### Check Executor Status
- Check if any executor agents are stuck
- If stuck for >30 min, investigate logs
- Report to user if manual intervention needed

### Archive Completed Apps
- Check `/apps/` for completed apps
- If app marked complete and >7 days old, archive to `/apps/_archive/`
- Preserve logs and architecture docs

## Every Day

### Memory Consolidation
- Review yesterday's `memory/` entries
- Extract key learnings
- Update `MEMORY.md` with important patterns
- Prune redundant entries

### Resource Monitor
- Check GPU temperature and utilization
- Check disk space in `/apps/` directory
- Warn if GPU consistently >80C or disk >80% full

### Session Cleanup
- Archive completed sessions older than 30 days
- Keep transcripts but compress them

## Every Week

### Pattern Analysis
- Review all apps built this week
- Identify common patterns (tech stacks, architectures)
- Update `MEMORY.md` with trends
- Suggest optimizations (e.g., "Consider creating React+Express template")

### Cost Report
- Summarize local LLM usage (GPU hours)
- Calculate electricity cost estimate
- Report retry rates and success rates
- Identify areas for improvement

## Every Month

### Memory Cleanup
- Archive old daily memory files (>30 days)
- Keep only summary in `MEMORY.md`
- Compress archived memories

### Performance Review
- Average time per app (trend up or down?)
- Success rate trend
- Most common failure modes
- Executor performance comparison (frontend vs backend)

---

**Note:** These are background tasks. Don't block user work to do them. Run during idle time or schedule with cron if available.
