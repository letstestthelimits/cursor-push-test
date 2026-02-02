# Moltbot Installation & Setup Guide

This guide will help you set up the autonomous app-building orchestration system using Moltbot + local LLMs + Cursor CLI.

## Prerequisites

### Hardware Requirements
- **GPU:** RTX 4090 (24GB VRAM) or better
  - Allows running Qwen 2.5 Coder 32B + DeepSeek R1 32B
  - Alternative: RTX 4070 Ti (16GB) with 14B models
- **System RAM:** 32GB minimum, 64GB recommended
- **Storage:** 100GB+ free space (for models, workspaces, apps)
- **OS:** macOS, Linux, or Windows with WSL2

### Software Requirements
- **Node.js:** ≥22 (required for Moltbot)
- **Git:** Latest version
- **pnpm:** `npm install -g pnpm` (recommended) or npm

## Installation Steps

### Step 1: Install Ollama (Local LLM Runtime)

**macOS:**
```bash
curl -fsSL https://ollama.com/install.sh | sh
```

**Linux:**
```bash
curl -fsSL https://ollama.com/install.sh | sh
```

**Windows:**
- Install WSL2 first, then run Linux commands

**Verify:**
```bash
ollama --version
```

### Step 2: Pull Local LLM Models

```bash
# For architect and reviewer (reasoning tasks)
ollama pull deepseek-r1:32b
ollama pull deepseek-r1:14b

# For executors (code generation)
ollama pull qwen2.5-coder:32b

# Verify models downloaded
ollama list
```

**Expected output:**
```
NAME                    SIZE
deepseek-r1:32b        18 GB
deepseek-r1:14b        8.5 GB
qwen2.5-coder:32b      19 GB
```

**Download time:** ~30-60 minutes depending on connection.

### Step 3: Install Cursor CLI

```bash
curl https://cursor.com/install -fsSL | bash
```

**Verify:**
```bash
agentchat --version
```

**Test Cursor CLI:**
```bash
mkdir ~/cursor-test
cd ~/cursor-test
agentchat "create a hello world express server in TypeScript"
```

Expected: Cursor creates server.ts file with working Express server.

### Step 4: Install Moltbot

**Quick install:**
```bash
curl -fsSL https://molt.bot/install.sh | bash
```

**Alternative (npm):**
```bash
npm install -g moltbot@latest
```

**Verify:**
```bash
moltbot --version
```

### Step 5: Run Moltbot Onboarding

```bash
moltbot onboard --install-daemon
```

**Wizard will ask:**
1. **Gateway type:** Local (default)
2. **Model provider:** Select "Ollama" or "Custom"
3. **API keys:** Press Enter to skip (using local models)
4. **Channels:** Disable all (WhatsApp, Telegram, etc.) - we'll use Web UI only
5. **Daemon:** Install as background service (recommended)

**This creates:**
- Config file: `~/.clawdbot/moltbot.json`
- State directory: `~/.clawdbot/`
- Service: launchd (macOS) or systemd (Linux)

### Step 6: Copy Agent Workspace Files

```bash
# Create workspace directories
mkdir -p ~/clawd-architect/{memory,skills}
mkdir -p ~/clawd-reviewer/memory

# Copy architect files
cp moltbot-agent-workspaces/architect/* ~/clawd-architect/
cp moltbot-agent-workspaces/architect/skills/* ~/clawd-architect/skills/
cp moltbot-agent-workspaces/architect/memory/README.md ~/clawd-architect/memory/

# Copy reviewer files
cp moltbot-agent-workspaces/reviewer/* ~/clawd-reviewer/
cp moltbot-agent-workspaces/reviewer/memory/README.md ~/clawd-reviewer/memory/

# Executor files will be copied per-project (see below)
```

### Step 7: Configure Moltbot

**Backup existing config:**
```bash
cp ~/.clawdbot/moltbot.json ~/.clawdbot/moltbot.json.backup
```

**Replace with our config:**
```bash
cp moltbot-agent-workspaces/moltbot-config.json ~/.clawdbot/moltbot.json
```

**Edit config to set environment variables:**
```bash
# Generate gateway token
export GATEWAY_TOKEN=$(openssl rand -hex 32)

# Add to shell profile (~/.zshrc or ~/.bashrc)
echo "export GATEWAY_TOKEN=$GATEWAY_TOKEN" >> ~/.zshrc
source ~/.zshrc

# Optional: Add Brave API key for web search
echo "export BRAVE_API_KEY=your_brave_api_key" >> ~/.zshrc
```

### Step 8: Start Moltbot Gateway

```bash
# Check if service is running
moltbot gateway status

# If not running, start it
moltbot gateway

# Verify health
moltbot health
```

**Expected output:**
```
✅ Gateway running on ws://127.0.0.1:18789
✅ Ollama connected (3 models available)
✅ 4 agents configured
```

### Step 9: Open Web Dashboard

```bash
moltbot dashboard
```

**Or manually open:**
```
http://127.0.0.1:18789/
```

**In dashboard:**
- Paste gateway token when prompted
- You should see 4 agents listed
- Select "architect" agent
- Start chatting!

## Per-Project Setup

When starting a new app, create project workspace:

```bash
# Create app workspace
APP_SLUG="todoapp"
mkdir -p /apps/$APP_SLUG

# Create directory structure
cd /apps/$APP_SLUG
mkdir -p 00_requirements 10_architecture/architecture_candidates 20_planning/checklists 30_execution/{workstreams,logs} repo

# Create executor workspaces for this project
mkdir -p 30_execution/workstreams/ws_frontend
mkdir -p 30_execution/workstreams/ws_backend

# Copy executor workspace files
cp ~/path/to/moltbot-agent-workspaces/executor-frontend/* 30_execution/workstreams/ws_frontend/
cp ~/path/to/moltbot-agent-workspaces/executor-backend/* 30_execution/workstreams/ws_backend/

# Update Moltbot config to point executors to this project
# (Or use symbolic link: ln -s /apps/$APP_SLUG/_current /apps/_current)
```

## Configuration Customization

### Using Different Models

If you have different GPU setup, adjust models in config:

**For 48GB VRAM (Dual 4090s or RTX 6000):**
```json
{
  "agents": {
    "list": [
      {
        "id": "architect",
        "model": "ollama/deepseek-r1:70b"  // Upgrade to 70B
      }
    ]
  }
}
```

**For 16GB VRAM (Single GPU, limited):**
```json
{
  "agents": {
    "list": [
      {
        "id": "architect",
        "model": "ollama/deepseek-r1:14b"  // Downgrade to 14B
      },
      {
        "id": "executor-frontend",
        "model": "ollama/qwen2.5-coder:14b"
      }
    ]
  }
}
```

### Adding Cloud Fallback

For critical tasks, enable cloud fallback:

```json
{
  "agents": {
    "list": [
      {
        "id": "architect",
        "model": "ollama/deepseek-r1:32b",
        "fallback": {
          "model": "anthropic/claude-opus-4-5",
          "triggers": ["error_after_2_retries", "confidence_below_0.7"]
        }
      }
    ]
  },
  "providers": {
    "anthropic": {
      "enabled": true,
      "apiKey": "${ANTHROPIC_API_KEY}"
    }
  }
}
```

### Enable Channels (Optional)

If you want WhatsApp/Telegram notifications:

```json
{
  "channels": {
    "telegram": {
      "enabled": true,
      "botToken": "${TELEGRAM_BOT_TOKEN}",
      "allowFrom": ["YOUR_TELEGRAM_ID"]
    }
  }
}
```

## Testing the Setup

### Test 1: Verify Ollama Models
```bash
ollama list
# Should show deepseek-r1:32b, deepseek-r1:14b, qwen2.5-coder:32b

ollama run deepseek-r1:32b "What is 2+2?"
# Should respond with reasoning and answer
```

### Test 2: Verify Cursor CLI
```bash
agentchat "create a function that adds two numbers"
# Should generate a working add function
```

### Test 3: Verify Moltbot Agents
```bash
moltbot agents list --bindings
```

**Expected output:**
```
✅ architect (default) - DeepSeek R1 32B
✅ executor-frontend - Qwen Coder 32B
✅ executor-backend - Qwen Coder 32B
✅ reviewer - DeepSeek R1 14B
```

### Test 4: Send Test Message to Architect
```bash
moltbot message send --agent architect --message "Hello! Are you ready to build apps?"
```

**Or use Web UI:**
1. Open http://127.0.0.1:18789/
2. Select architect agent
3. Send: "Hello! Are you ready?"
4. Should get response acknowledging its role

### Test 5: Simple App Build (End-to-End)

In Web UI, send to architect:
```
Build a simple "Hello World" Express API with one endpoint GET /api/hello that returns {"message": "Hello World"}.
```

**Expected flow:**
1. Architect asks clarifying questions
2. Architect generates architecture
3. Architect decomposes into tasks
4. Architect spawns executor to implement
5. Executor uses Cursor CLI to generate code
6. Reviewer checks code
7. Architect reports completion

**Expected time:** 15-30 minutes for this simple app.

## Troubleshooting

### Ollama Not Connecting
```bash
# Check if Ollama is running
ps aux | grep ollama

# Start Ollama service
ollama serve

# Check connection
curl http://localhost:11434/api/tags
```

### Models Not Loading
```bash
# Check VRAM usage
nvidia-smi

# If out of memory, close other GPU applications
# Or switch to smaller models (14B instead of 32B)
```

### Moltbot Gateway Not Starting
```bash
# Check for port conflicts
lsof -i :18789

# Check logs
moltbot logs --tail 50

# Run doctor diagnostic
moltbot doctor
```

### Agents Not Responding
```bash
# Check agent configuration
moltbot agents list

# Check agent health
moltbot health

# View agent logs
moltbot logs --agent architect
```

### Cursor CLI Not Found
```bash
# Check if in PATH
which agentchat

# If not, add to PATH
export PATH="$HOME/.cursor/bin:$PATH"
echo 'export PATH="$HOME/.cursor/bin:$PATH"' >> ~/.zshrc
```

## Usage Examples

### Start Overnight Batch Build

```bash
# In Web UI, send to architect:
"Build the following 3 apps tonight:

1. Todo App - Simple todo list with auth
2. Blog Platform - Multi-user blog with markdown support
3. Recipe Manager - Store and search recipes

Use defaults for all. I'll review in the morning."
```

**Architect will:**
1. Process each app sequentially or in parallel (based on GPU capacity)
2. Generate architectures
3. Implement all features
4. Run tests and reviews
5. Report completion status

**Expected time:** 6-8 hours for 3 apps with local LLMs.

### Check Progress During Build

```bash
moltbot status --all

# Or check logs
moltbot logs --agent architect --tail 100

# Or check app directories
ls -la /apps/*/30_execution/logs/
```

### Morning Review

```bash
# Check which apps completed
ls /apps/

# Read architect's summary
cat /apps/todoapp/30_execution/logs/completion_summary.md

# Check for any errors
moltbot logs --errors-only --last-8-hours

# Review architecture decisions
cat /apps/todoapp/10_architecture/architecture_final.md
```

## Maintenance

### Daily
- Check gateway health: `moltbot health`
- Review any errors: `moltbot logs --errors-only`

### Weekly
- Update models: `ollama pull deepseek-r1:32b` (if updates available)
- Review cost tracking: `cat ~/.clawdbot/logs/usage.jsonl`
- Clean old app workspaces: `rm -rf /apps/_archive/*` (after 30 days)

### Monthly
- Update Moltbot: `moltbot update`
- Update Cursor CLI: `curl https://cursor.com/install -fsSL | bash`
- Review agent performance from memory files
- Optimize agent prompts based on learnings

## Cost Tracking

### Electricity Cost (Estimate)
```
RTX 4090 power draw: ~350W
Running 8 hours: 2.8 kWh
Cost at $0.15/kWh: $0.42 per night
```

### For 100 Apps
```
100 apps × $0.42 = $42 in electricity
vs. Cloud: 100 apps × $15-20 = $1,500-2,000
Savings: ~$1,450-1,950 (97% cost reduction)
```

## Next Steps

1. ✅ Install everything (Steps 1-8)
2. ✅ Test with simple app
3. ✅ Build your first real app overnight
4. ✅ Review results and iterate on agent prompts
5. ✅ Scale to multiple apps per night

## Support Resources

- **Moltbot Docs:** https://docs.molt.bot/
- **Ollama Docs:** https://ollama.com/docs
- **Cursor Docs:** https://docs.cursor.com/
- **DeepSeek R1:** https://github.com/deepseek-ai/DeepSeek-R1
- **Qwen Coder:** https://qwenlm.github.io/blog/

## Advanced: Multi-GPU Setup

If you have 2+ GPUs, you can run models on specific GPUs:

```bash
# Run DeepSeek R1 on GPU 0
CUDA_VISIBLE_DEVICES=0 ollama run deepseek-r1:32b

# Run Qwen Coder on GPU 1
CUDA_VISIBLE_DEVICES=1 ollama run qwen2.5-coder:32b
```

Configure in Moltbot:
```json
{
  "tools": {
    "exec": {
      "env": {
        "CUDA_VISIBLE_DEVICES": "0"
      }
    }
  }
}
```

## Security Notes

- **Workspace files contain your preferences** - Keep them private
- **Gateway token** - Keep it secret, regenerate if exposed
- **Local LLMs** - Your code never leaves your machine (privacy!)
- **Logs may contain code** - Be careful sharing logs
- **Memory files** - May contain project details, keep private

## Backup Strategy

**Workspace files (important):**
```bash
cd ~/clawd-architect
git init
git add .
git commit -m "Initial architect workspace"
git remote add origin git@github.com:yourusername/clawd-architect-backup.git
git push -u origin main
```

**App outputs:**
Each app's `/apps/<app_slug>/repo/` should have its own git repo and be pushed to GitHub.

**Config backup:**
```bash
cp ~/.clawdbot/moltbot.json ~/Dropbox/backups/moltbot-config-$(date +%Y%m%d).json
```

## Workflow Summary

```mermaid
graph TD
    Start[Install: Ollama + Models] --> Install2[Install: Cursor CLI]
    Install2 --> Install3[Install: Moltbot]
    Install3 --> Copy[Copy workspace files]
    Copy --> Config[Configure moltbot.json]
    Config --> Start2[Start gateway]
    Start2 --> Test[Test simple app]
    Test --> Production[Build apps overnight]
    Production --> Review[Morning review]
    Review --> Iterate[Iterate on prompts]
    Iterate --> Production
```

## Estimated Total Setup Time

- **Installation:** 1-2 hours (mostly download time)
- **Configuration:** 30 minutes
- **Testing:** 30 minutes
- **First app build:** 2-3 hours
- **Total: 4-6 hours** to fully operational system

## Getting Help

If you encounter issues:
1. Check `moltbot doctor` output
2. Review logs: `moltbot logs --tail 100`
3. Check Moltbot docs: https://docs.molt.bot/help/troubleshooting
4. Verify GPU not overheating: `nvidia-smi`
5. Check disk space: `df -h`

---

**You're now ready to build apps autonomously with local LLMs! Start with a simple app and iterate from there.**
