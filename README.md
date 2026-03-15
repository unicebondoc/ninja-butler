# 🥷 Ninja Butler

> *"As you wish, master."*

A highly skilled digital ninja butler operating in the shadows — witty, sarcastic, and deadly efficient. Ninja Butler is a local-first AI personal assistant built on [OpenClaw](https://github.com/openclaw), powered by [Ollama](https://ollama.com) with Qwen 2.5 for private, offline-capable AI execution.

---

## What It Does

Ninja Butler acts as a proactive digital secretary — managing your daily life through natural language with zero cloud dependency by default.

- 🗓️ **Task management** — Create, list, and manage tasks via TickTick integration
- 🌤️ **Weather lookups** — Local weather via shell script
- 🐙 **GitHub queries** — Check repo status, issues, and activity
- 📓 **Memory system** — Persistent daily notes and long-term curated memory across sessions
- 💓 **Heartbeat system** — Proactive check-ins: emails, calendar, weather, mentions
- 🎭 **Multi-platform** — Works in terminal, Discord, WhatsApp, Slack
- 🔄 **Multi-model switching** — Switch between local and cloud LLMs on the fly

---

## Model Modes

| Command | Model | Use Case |
|---|---|---|
| `/home` | `ollama/qwen2.5:32b` | Powerful tasks, plugged in |
| `/light` | `ollama/qwen2.5:7b` | Fast daily tasks, default |
| `/travel` | `openai/gpt-4o-mini` | Cloud mode, on battery |

---

## Architecture

```
ninja-butler/
├── IDENTITY.md       # Who Ninja Butler is — personality, name, vibe
├── SOUL.md           # Model modes and startup config
├── AGENTS.md         # Core agent rules — memory, tools, red lines
├── HEARTBEAT.md      # Proactive check-in schedule and tasks
├── TOOLS.md          # Local setup notes (paths, project IDs — personalise this)
├── get_weather.sh    # Weather lookup shell script
├── skills/
│   ├── github/       # GitHub skill — repo queries, status checks
│   └── ticktick/     # TickTick skill — task management via Bun/TypeScript
└── memory/           # Session memory (gitignored — personal data)
    └── .gitkeep
```

---

## Tech Stack

- **[OpenClaw](https://github.com/openclaw)** — Local AI agent framework
- **[Ollama](https://ollama.com)** — Local LLM inference engine
- **Qwen 2.5 7b / 32b** — Primary local models
- **OpenAI GPT-4o-mini** — Cloud fallback
- **TypeScript + Bun** — TickTick integration scripts
- **Shell (zsh/bash)** — Weather and utility scripts

---

## Setup

### Prerequisites

```bash
# Install Ollama
brew install ollama

# Pull models
ollama pull qwen2.5:7b
ollama pull qwen2.5:32b

# Install Bun (for TickTick scripts)
curl -fsSL https://bun.sh/install | bash

# Install OpenClaw
npm install -g openclaw  # or follow OpenClaw docs
```

### Configure

```bash
# Clone the repo
git clone https://github.com/unicebondoc/ninja-butler.git
cd ninja-butler

# Copy and personalise your local config
cp TOOLS.md.example TOOLS.md
# Edit TOOLS.md with your TickTick project IDs and local paths

# Create your USER.md (gitignored — personal context for the butler)
cp USER.md.example USER.md
# Edit with your name, preferences, and context
```

### Run

```bash
# Start OpenClaw pointing to this workspace
openclaw --workspace ./ninja-butler

# Switch models at runtime
/light    # fast local
/home     # powerful local
/travel   # cloud
```

---

## Memory System

Ninja Butler maintains two layers of memory:

- **Daily logs** (`memory/YYYY-MM-DD.md`) — Raw session notes, auto-created each day
- **Long-term memory** (`MEMORY.md`) — Curated insights, decisions, and context (gitignored)

Memory files are excluded from git to protect privacy. The `memory/` folder structure is preserved via `.gitkeep`.

---

## Skills

### TickTick
Full task management integration via TypeScript scripts using the TickTick API. Add tasks to inbox or specific lists, list all tasks, and manage projects.

### GitHub
Query repository status, recent commits, open issues, and activity directly through natural language.

---

## Key Design Principles

- **Local-first** — Runs entirely on-device by default, no data leaves your machine
- **Privacy by design** — Memory and personal config are gitignored
- **Proactive, not reactive** — Heartbeat system enables check-ins without prompting
- **Multi-platform** — Adapts formatting for terminal, Discord, WhatsApp, Slack
- **Extensible** — Add new skills by dropping a folder into `skills/`

---

## Author

**Unice Bondoc**  
AI Engineer | Master of ICT Graduate | Western Sydney University  
[unicebondoc.com](https://unicebondoc.com) · [LinkedIn](https://linkedin.com/in/unicebondoc) · [GitHub](https://github.com/unicebondoc)
