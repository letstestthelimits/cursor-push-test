# Quick Start Guide

## What You Have

**27 complete workspace documents** (248 KB) for 4 Moltbot agents that will autonomously build apps using local LLMs.

## Agent Overview

| Agent | Purpose | Model | Files |
|-------|---------|-------|-------|
| **Architect** 🏗️ | Orchestrator, requirements, architecture, task planning | DeepSeek R1 32B | 9 files |
| **Reviewer** 🔍 | Code review, security audit, quality gates | DeepSeek R1 14B | 6 files |
| **Frontend Executor** 🎨 | Implement UI components using Cursor CLI | Qwen Coder 32B | 4 files |
| **Backend Executor** ⚙️ | Implement APIs and services using Cursor CLI | Qwen Coder 32B | 4 files |

## What These Documents Do

Each `.md` file serves as a **permanent instruction set** that guides agent behavior:

- **AGENTS.md** - Operating procedures, workflows, rules
- **SOUL.md** - Personality, communication style, boundaries
- **TOOLS.md** - Tool patterns, templates, checklists
- **IDENTITY.md** - Agent metadata (name, role, emoji)
- **USER.md** - User preferences (customizable)
- **HEARTBEAT.md** - Background maintenance tasks
- **skills/*.md** - Reusable specialized behaviors
- **memory/README.md** - Learning and pattern tracking

## Installation (3 Steps)

### 1. Install Software (2 hours)
```bash
# Install Ollama
curl -fsSL https://ollama.com/install.sh | sh

# Pull models (18GB + 8.5GB + 19GB = ~45GB)
ollama pull deepseek-r1:32b
ollama pull deepseek-r1:14b
ollama pull qwen2.5-coder:32b

# Install Cursor CLI
curl https://cursor.com/install -fsSL | bash

# Install Moltbot
curl -fsSL https://molt.bot/install.sh | bash
moltbot onboard --install-daemon
```

### 2. Copy Workspace Files (5 minutes)
```bash
# Create directories
mkdir -p ~/clawd-architect/{memory,skills}
mkdir -p ~/clawd-reviewer/memory

# Copy files
cp -r moltbot-agent-workspaces/architect/* ~/clawd-architect/
cp -r moltbot-agent-workspaces/reviewer/* ~/clawd-reviewer/

# Executor files copied per-project (see INSTALLATION.md)
```

### 3. Configure & Start (5 minutes)
```bash
# Copy config
cp moltbot-agent-workspaces/moltbot-config.json ~/.clawdbot/moltbot.json

# Generate gateway token
export GATEWAY_TOKEN=$(openssl rand -hex 32)
echo "export GATEWAY_TOKEN=$GATEWAY_TOKEN" >> ~/.zshrc

# Start gateway
moltbot gateway

# Open dashboard
moltbot dashboard
```

## First App Build

Open Web UI at `http://127.0.0.1:18789/`, select **Architect** agent, and send:

```
Build a simple todo app with authentication.

Requirements:
- Users can register and login
- Users can create, read, update, delete todos
- Each user only sees their own todos
- Use modern tech stack with defaults
```

**Expected flow:**
1. Architect asks 3-7 clarifying questions → Answer them
2. Architect generates 3 architecture candidates → Reviews and selects best
3. Architect shows you final architecture → Approve it
4. Architect decomposes into ~10 tasks
5. Architect spawns executor agents to implement
6. Reviewer validates each task
7. Architect reports completion (~2-3 hours total)

## What Makes These Prompts Effective

### 1. Context-Rich
Every agent knows:
- Its role and responsibilities
- The overall pipeline (Stages 0-7)
- What other agents do
- How to use tools correctly
- What quality standards apply

### 2. Constraint-Driven
Clear boundaries prevent mistakes:
- Touch-sets prevent file conflicts
- Retry limits prevent infinite loops
- Validation pipelines ensure quality
- Scoring rubrics ensure consistency

### 3. Example-Rich
TOOLS.md provides:
- JSON command patterns
- Code templates
- File structure examples
- Testing patterns
- Error handling patterns

### 4. Learning-Enabled
Memory system captures:
- What works well (replicate)
- What fails (avoid)
- User preferences (customize)
- Common patterns (optimize)

### 5. Role-Separated
Each agent specializes:
- Architect: Thinks and plans (DeepSeek R1 - reasoning)
- Executors: Generate code (Qwen Coder - code generation)
- Reviewer: Validates quality (DeepSeek R1 - reasoning)

Right model for right task = better results.

## File Structure Summary

### Core Operating Instructions (AGENTS.md)
- **Architect:** 300+ lines - Complete 7-stage pipeline
- **Reviewer:** 200+ lines - Comprehensive review protocol
- **Executors:** 250+ lines each - Execution workflow + validation

### Personality Definitions (SOUL.md)
- **Architect:** Pragmatic, systematic, quality-focused
- **Reviewer:** Constructive critic, security-conscious
- **Executors:** Focused specialists, detail-oriented

### Tool Guidance (TOOLS.md)
- **Architect:** Scoring rubric, templates, patterns (500+ lines)
- **Reviewer:** Checklists, validation scripts (400+ lines)
- **Executors:** Command patterns, testing guides (300+ lines each)

### Skills (architect/skills/)
- **generate_architecture.md** - How to design architectures
- **score_architecture.md** - How to apply 100-point rubric
- **decompose_tasks.md** - How to break into tasks with touch-sets

## Customization Points

### Change Tech Stack Preferences
Edit `architect/USER.md`:
```markdown
### Tech Stack Preferences
- Languages: TypeScript, Python
- Frontend: React preferred
- Backend: Express/FastAPI
- Database: PostgreSQL > MySQL
```

### Adjust Review Strictness
Edit `reviewer/USER.md`:
```markdown
### What User Considers Blocking
Always block on:
- Security vulnerabilities
- Touch-set violations
- Missing critical tests
[Customize this list]
```

### Modify Scoring Rubric
Edit `architect/TOOLS.md` to change point allocations or criteria.

### Add New Skills
Create `.md` files in `architect/skills/` with specialized behaviors.

## Troubleshooting

### Models Too Large for GPU
**Problem:** Out of VRAM
**Solution:** Use smaller models (14B instead of 32B)
```bash
ollama pull deepseek-r1:14b
ollama pull qwen2.5-coder:14b
```
Update config to use `:14b` models.

### Agents Not Following Instructions
**Problem:** Agent deviating from workflow
**Solution:** AGENTS.md might be too long (truncated)
- Shorten to most critical instructions
- Move examples to TOOLS.md
- Use skills/ for detailed procedures

### Touch-Set Violations
**Problem:** Executors modifying files outside touch-set
**Solution:** Emphasize in AGENTS.md:
- Add "CRITICAL" and "ABSOLUTE" markers
- Provide more touch-set examples
- Show violation examples in TOOLS.md

### Quality Issues
**Problem:** Code not meeting standards
**Solution:** 
- Check if reviewer is catching issues
- Update reviewer checklists
- Add more specific acceptance criteria to tasks
- Provide better examples in executor TOOLS.md

## Next Steps

1. ✅ Review the workspace documents (customize if needed)
2. ✅ Follow [INSTALLATION.md](INSTALLATION.md) for setup
3. ✅ Test with simple app
4. ✅ Queue 3-5 apps overnight
5. ✅ Review results in morning
6. ✅ Iterate on prompts based on outcomes
7. ✅ Scale to production use

## Expected Timeline

- **Today:** Install and configure (2-3 hours)
- **Tonight:** Build first app (2-3 hours)
- **Tomorrow:** Review and adjust prompts (1 hour)
- **Tomorrow night:** Build 3-5 apps (8-10 hours)
- **Day 3:** You have 4-6 working apps!

## Cost Analysis

### Hardware
- RTX 4090: $1,600 (one-time)

### Per App
- Electricity: ~$0.20
- Cloud fallback (if enabled): $0-5
- **Total: ~$0.20-5 per app**

### 100 Apps
- Local: $20-100 (98% cheaper than cloud)
- Cloud: $1,500-2,000

**Break-even: ~80-100 apps**

## Support

- **Moltbot:** https://docs.molt.bot/
- **Issues:** https://github.com/moltbot/moltbot/issues
- **These workspace docs:** See README.md for customization

---

**You now have a complete autonomous app-building system! Install, configure, and start building.**
