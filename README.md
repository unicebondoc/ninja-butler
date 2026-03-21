# 🥷 Ninja Butler

> *"As you wish, master."*

A highly skilled digital ninja butler operating in the shadows — witty, sarcastic, and deadly efficient. Ninja Butler is a local-first AI personal assistant built on [OpenClaw](https://github.com/openclaw), powered by [Ollama](https://ollama.com) with MiniMax Text 2.7 for fast, cost-efficient AI execution on Linux.

---

## What It Does

Ninja Butler acts as a proactive digital secretary — managing your daily life through natural language via Telegram.

- 🗓️ **Task management** — Create, list, and manage tasks via TickTick integration
- 🌤️ **Weather lookups** — Local weather via shell script
- 🐙 **GitHub queries** — Check repo status, issues, and activity
- 🧠 **Memory system** — Persistent daily notes and long-term curated memory via OpenClaw's native memory backend
- 💓 **Heartbeat system** — Proactive check-ins: tasks, weather, calendar, mentions
- 📱 **Telegram interface** — Full natural language control from your phone

---

## Model

| Command | Model | Use Case |
|---------|-------|----------|
| Default | `minimax-m2.7:cloud` via Ollama | Fast, cost-efficient, primary model |

> Previously benchmarked against Qwen 2.5 (32b/7b) and GPT-4o-mini. MiniMax Text 2.7 won on speed, cost, and response quality for personal assistant workloads.

---

## Architecture

```
ninja-butler/
├── IDENTITY.md       # Who Ninja Butler is — personality, name, vibe
├── SOUL.md           # Model config and startup settings
├── AGENTS.md         # Core agent rules — memory, tools, red lines
├── HEARTBEAT.md      # Proactive check-in schedule and tasks
├── TOOLS.md          # Local setup notes (paths, project IDs — personalise this)
├── get_weather.sh    # Weather lookup shell script
├── skills/
│   ├── github/       # GitHub skill — repo queries, status checks
│   └── ticktick/     # TickTick skill — task management via TypeScript
└── memory/           # Session memory (gitignored — personal data)
    └── .gitkeep
```

---

## Tech Stack

- **[OpenClaw](https://github.com/openclaw)** — Local AI agent framework with native memory backend
- **[Ollama](https://ollama.com)** — LLM inference engine
- **MiniMax Text 2.7** — Primary model (`minimax-m2.7:cloud`)
- **Telegram Bot API** — Primary interface
- **TypeScript + Bun** — TickTick integration scripts
- **Shell (bash)** — Weather and utility scripts
- **Zorin OS (Linux)** — Host OS on repurposed iMac

---

## Setup

### Prerequisites

```bash
# Install Ollama (Linux)
curl -fsSL https://ollama.com/install.sh | sh

# Pull model
ollama pull minimax-m2.7:cloud

# Install Bun (for TickTick scripts)
curl -fsSL https://bun.sh/install | bash

# Install OpenClaw
npm install -g openclaw
```

### Configure

```bash
# Clone the repo
git clone https://github.com/unicebondoc/ninja-butler.git
cd ninja-butler

# Edit TOOLS.md with your TickTick project IDs and local paths

# Optional: create USER.md with your name and preferences (gitignored — see AGENTS.md)
```

### Run

```bash
# Start OpenClaw pointing to this workspace
openclaw --workspace ./ninja-butler
```

---

## Memory System

Ninja Butler uses **OpenClaw's native memory backend** — no external database required.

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

- **Local-first** — Runs entirely on-device, no data leaves your machine by default
- **Privacy by design** — Memory and personal config are gitignored
- **Proactive, not reactive** — Heartbeat system enables check-ins without prompting
- **Telegram-native** — Designed for mobile-first use via Telegram bot
- **Extensible** — Add new skills by dropping a folder into `skills/`

---

## Author

**Unice Bondoc**  
AI Engineer | Master of ICT Graduate | Western Sydney University  
[unicebondoc.com](https://unicebondoc.com) · [LinkedIn](https://linkedin.com/in/unicebondoc) · [GitHub](https://github.com/unicebondoc)
