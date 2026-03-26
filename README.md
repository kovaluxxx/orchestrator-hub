# Orchestrator Hub

Multi-agent orchestration system for Claude Code. Contains reusable agents, skills, and project templates.

## Structure

```
orchestrator-hub/
├── agents/                    # Agent definitions (copy to ~/.claude/agents/)
│   ├── main-orchestrator.md   # Opus — coordinator, context compression, validation
│   ├── telegram-architect.md  # Haiku — Bot API, webhooks, Mini App
│   ├── rust-lead.md           # Haiku — Rust backend (teloxide, axum, sqlx)
│   ├── postgres-senior.md     # Haiku — PostgreSQL schema, queries, perf
│   └── nextjs-telegram-frontend.md  # Haiku — Next.js Mini App UI
│
├── skills/                    # Skill definitions (copy to project skills/)
│   ├── telegram-bot-patterns.md
│   ├── rust-telegram-sdk.md
│   ├── postgres-telegram-optimization.md
│   └── nextjs-telegram-miniapp.md
│
├── templates/                 # Project templates
│   ├── CONTEXT_SNAPSHOT.md    # Context compression format
│   └── ATOMIC_REQUIREMENTS.md # Feature requirements format
│
├── projects/                  # Project configs (which skills each project uses)
│   └── telegram-bot-app/
│       ├── PROJECT.md         # Project definition + skill manifest
│       └── CLAUDE.md          # Claude Code project instructions
│
└── install.sh                 # One-command installer
```

## Quick Start

```bash
# Install agents globally + set up a project
./install.sh

# Or install to specific project
./install.sh /path/to/my-project
```

## How It Works

1. **Agents** are global — installed once to `~/.claude/agents/`, available everywhere
2. **Skills** are per-project — copied to `~/.claude/projects/<project>/skills/`
3. **Templates** are copied into project root for use during development
4. **Projects** define which skills they need via `PROJECT.md` manifest

## Adding a New Project

1. Create `projects/<project-name>/PROJECT.md`
2. List required skills in the manifest
3. Run `./install.sh /path/to/project`

## Agent Models

| Agent | Model | Cost | Use Case |
|---|---|---|---|
| main-orchestrator | Opus 4.6 | $$$ | Coordination, decisions, compression |
| telegram-architect | Haiku 4.5 | $ | Architecture, design |
| rust-lead | Haiku 4.5 | $ | Rust implementation |
| postgres-senior | Haiku 4.5 | $ | Database work |
| nextjs-telegram-frontend | Haiku 4.5 | $ | Frontend UI |
