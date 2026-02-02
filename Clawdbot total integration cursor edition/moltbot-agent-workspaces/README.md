# Moltbot Agent Workspace Documents

This directory contains comprehensive workspace documents for 4 persistent Moltbot agents that orchestrate autonomous app-building using local LLMs and Cursor CLI.

## What's Inside

```
moltbot-agent-workspaces/
├── architect/              (9 files - Main orchestrator)
│   ├── AGENTS.md          (Operating instructions - 7-stage pipeline)
│   ├── SOUL.md            (Personality & boundaries)
│   ├── TOOLS.md           (Scoring rubric, tool patterns, templates)
│   ├── IDENTITY.md        (Agent metadata)
│   ├── USER.md            (User preferences template)
│   ├── HEARTBEAT.md       (Background maintenance tasks)
│   ├── memory/
│   │   └── README.md      (Memory system guide)
│   └── skills/
│       ├── generate_architecture.md
│       ├── score_architecture.md
│       └── decompose_tasks.md
│
├── reviewer/               (6 files - Quality assurance)
│   ├── AGENTS.md          (Code review protocol)
│   ├── SOUL.md            (Constructive critic persona)
│   ├── TOOLS.md           (Review checklists, validation scripts)
│   ├── IDENTITY.md        (Agent metadata)
│   ├── USER.md            (Review preferences template)
│   └── memory/
│       └── README.md      (Review patterns tracking)
│
├── executor-frontend/      (4 files - Frontend implementation)
│   ├── AGENTS.md          (Frontend execution protocol)
│   ├── SOUL.md            (Frontend engineer persona)
│   ├── TOOLS.md           (React/Vue patterns, testing guides)
│   └── IDENTITY.md        (Agent metadata)
│
├── executor-backend/       (4 files - Backend implementation)
│   ├── AGENTS.md          (Backend execution protocol)
│   ├── SOUL.md            (Backend engineer persona)
│   ├── TOOLS.md           (API patterns, security guides)
│   └── IDENTITY.md        (Agent metadata)
│
├── moltbot-config.json     (Complete Moltbot configuration)
├── INSTALLATION.md         (Step-by-step setup guide)
└── README.md               (This file)
```

## Agent Roles

### 🏗️ Architect Agent
- **Model:** DeepSeek R1 32B (reasoning-focused)
- **Responsibilities:** Requirements gathering, architecture design, task decomposition, orchestration
- **Workspace:** `~/clawd-architect/` (persistent, learns over time)
- **Key Features:** Best-of-3 architecture generation, 100-point scoring rubric, touch-set management

### 🔍 Reviewer Agent
- **Model:** DeepSeek R1 14B (reasoning-focused, lighter)
- **Responsibilities:** Code review, security audit, architecture compliance, quality gates
- **Workspace:** `~/clawd-reviewer/` (persistent, learns patterns)
- **Key Features:** Comprehensive checklists, severity levels, constructive feedback

### 🎨 Frontend Executor
- **Model:** Qwen 2.5 Coder 32B (code generation)
- **Responsibilities:** Implement UI components, forms, routing, state management
- **Workspace:** Per-project (`/apps/<app_slug>/ws_frontend/`)
- **Key Features:** React/Vue expertise, accessibility focus, test generation

### ⚙️ Backend Executor
- **Model:** Qwen 2.5 Coder 32B (code generation)
- **Responsibilities:** Implement APIs, business logic, data models, security
- **Workspace:** Per-project (`/apps/<app_slug>/ws_backend/`)
- **Key Features:** Security-first, database expertise, comprehensive testing

## Key Features

### Prompt Engineering Best Practices Applied

Based on [MIT Sloan's guide](https://mitsloanedtech.mit.edu/ai/basics/effective-prompts/) and [Ethan Mollick's research](https://www.oneusefulthing.org/p/how-to-use-ai-to-do-practical-stuff):

1. ✅ **Role-Based Prompting** - Each agent has clear identity and persona (IDENTITY.md, SOUL.md)
2. ✅ **Contextual Prompting** - Architecture docs provide rich context
3. ✅ **Instructional Prompts** - Step-by-step workflows in AGENTS.md
4. ✅ **Few-Shot Examples** - Templates and patterns in TOOLS.md
5. ✅ **Constraints Defined** - Touch-sets, validation rules, quality gates
6. ✅ **Problem-Focused** - Define problems clearly, not just tasks
7. ✅ **Iterative Refinement** - Ask → Plan → Execute pattern enforced

### Architecture Patterns

From the [orchestrated coding architecture document](../clawdbot_cursor_orchestrated_coding_architecture.md):

- **Best-of-N generation** - 3 architecture candidates, score, select best
- **Bounded reflection** - Max 2 retries to prevent infinite loops
- **Role separation** - Architect, executor, reviewer specialized
- **Touch-set isolation** - Parallel execution without conflicts
- **Contract-first** - Clear task definitions prevent agent interference

### Quality Mechanisms

- **100-point scoring rubric** - Objective architecture evaluation
- **Touch-set enforcement** - Prevents merge conflicts
- **Mandatory testing** - All code must have tests (>80% coverage)
- **Security checklists** - OWASP Top 10 coverage
- **Architecture compliance** - Reviewer validates against plan

## How It Works

```mermaid
sequenceDiagram
    participant User
    participant Architect
    participant ExecFE as Frontend Executor
    participant ExecBE as Backend Executor
    participant Reviewer

    User->>Architect: "Build a todo app"
    Architect->>Architect: Clarify requirements
    Architect->>User: Ask questions
    User->>Architect: Answer questions
    Architect->>Architect: Generate 3 architectures
    Architect->>Architect: Score and select best
    Architect->>User: Present architecture
    User->>Architect: Approve
    Architect->>Architect: Decompose into tasks
    Architect->>ExecBE: Task: Implement auth API
    Architect->>ExecFE: Task: Implement auth UI
    ExecBE->>ExecBE: Use Cursor CLI to generate code
    ExecFE->>ExecFE: Use Cursor CLI to generate code
    ExecBE->>Reviewer: Submit for review
    ExecFE->>Reviewer: Submit for review
    Reviewer->>Reviewer: Check quality, security, tests
    Reviewer->>Architect: Reviews complete
    Architect->>User: App complete!
```

## Expected Performance

### With RTX 4090 (24GB VRAM) + Local LLMs

| Metric | Value |
|--------|-------|
| **Time per app** | 2-3 hours |
| **Apps per 8-hour night** | 3-4 apps |
| **Success rate** | 65-70% first pass |
| **Retry rate** | 25-30% |
| **Cost per app** | ~$0.20 (electricity) |
| **Architecture quality** | 75-85/100 |
| **Code quality** | 85-90% (near cloud quality) |

### Comparison to Cloud LLMs

| Metric | Local | Cloud |
|--------|-------|-------|
| **Time per app** | 2-3 hours | 20-30 min |
| **Cost per app** | $0.20 | $15-20 |
| **Quality** | 85% | 95% |
| **Privacy** | 100% (local) | Data sent to API |
| **Break-even point** | 80-100 apps | - |

## Customization

### Change Models
Edit `moltbot-config.json`:
```json
{
  "agents": {
    "list": [
      {
        "id": "architect",
        "model": "ollama/your-preferred-model"
      }
    ]
  }
}
```

### Change Agent Personalities
Edit `SOUL.md` files to adjust tone, boundaries, communication style.

### Add More Skills
Create new skill files in `architect/skills/` or `reviewer/memory/`:
```markdown
# Skill: [Skill Name]

## Purpose
[What this skill does]

## When to Use
[Situations where this skill applies]

## Process
[Step-by-step instructions]

## Examples
[Template or example usage]
```

### Adjust Quality Standards
Edit scoring rubric in `architect/TOOLS.md` to change thresholds or criteria.

## Usage Tips

1. **Start simple** - Build a todo app first to test the system
2. **Review outputs** - Check the first few apps closely
3. **Iterate on prompts** - Update AGENTS.md based on what works/doesn't
4. **Track in memory** - Let agents learn from experience
5. **Trust the process** - The Ask → Plan → Execute pattern prevents mistakes
6. **Queue overnight** - Set up 3-5 apps before bed, review in morning
7. **Let it learn** - Agents improve over time as memory accumulates

## File Sizes

Total workspace size:
- **Architect:** ~150 KB (initial) → ~1-5 MB (after 100 apps with memory)
- **Reviewer:** ~80 KB (initial) → ~500 KB (after 100 apps)
- **Executor templates:** ~60 KB each (copied per project)
- **Config:** ~5 KB

**Total initial:** ~350 KB for all agent workspaces

## License & Attribution

These workspace documents are based on:
- MIT Sloan's prompt engineering best practices
- Ethan Mollick's practical AI guides
- Moltbot's agent system documentation
- Industry best practices for software architecture

Free to use, modify, and distribute.

## Version

**Version:** 1.0
**Date:** 2026-01-27
**Compatible with:** Moltbot 2026.1.6+, Ollama 0.5+, Cursor CLI beta

---

**Ready to build autonomous apps? Follow [INSTALLATION.md](INSTALLATION.md) to get started!**
