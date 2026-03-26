#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$CLAUDE_DIR/agents"
PROJECT_PATH="${1:-}"

echo "=== Orchestrator Hub Installer ==="
echo ""

# 1. Install agents globally
echo "[1/3] Installing agents to $AGENTS_DIR ..."
mkdir -p "$AGENTS_DIR"

for agent in "$REPO_DIR"/agents/*.md; do
    name=$(basename "$agent")
    cp "$agent" "$AGENTS_DIR/$name"
    echo "  + $name"
done
echo "  Done. Agents are available in all projects."
echo ""

# 2. Determine project path
if [ -z "$PROJECT_PATH" ]; then
    echo "[2/3] No project path given. Skipping project-specific setup."
    echo "  Usage: ./install.sh /path/to/your/project"
    echo ""
else
    # Convert path to Claude projects format: /opt/my-project → -opt-my-project
    ABS_PATH="$(cd "$PROJECT_PATH" 2>/dev/null && pwd || echo "$PROJECT_PATH")"
    PROJECTS_KEY=$(echo "$ABS_PATH" | sed 's|/|-|g')
    PROJECTS_DIR="$CLAUDE_DIR/projects/$PROJECTS_KEY"

    echo "[2/3] Setting up project: $ABS_PATH"
    echo "  Claude projects dir: $PROJECTS_DIR"

    # Install skills
    SKILLS_DIR="$PROJECTS_DIR/skills"
    mkdir -p "$SKILLS_DIR"
    echo ""
    echo "  Installing skills..."
    for skill in "$REPO_DIR"/skills/*.md; do
        name=$(basename "$skill")
        cp "$skill" "$SKILLS_DIR/$name"
        echo "    + $name"
    done

    # Copy templates to project root
    echo ""
    echo "  Copying templates to project..."
    mkdir -p "$ABS_PATH/docs"
    if [ ! -f "$ABS_PATH/CONTEXT_SNAPSHOT.md" ]; then
        cp "$REPO_DIR/templates/CONTEXT_SNAPSHOT.md" "$ABS_PATH/CONTEXT_SNAPSHOT.md"
        echo "    + CONTEXT_SNAPSHOT.md"
    else
        echo "    ~ CONTEXT_SNAPSHOT.md (already exists, skipped)"
    fi
    if [ ! -f "$ABS_PATH/docs/ATOMIC_REQUIREMENTS.md" ]; then
        cp "$REPO_DIR/templates/ATOMIC_REQUIREMENTS.md" "$ABS_PATH/docs/ATOMIC_REQUIREMENTS.md"
        echo "    + docs/ATOMIC_REQUIREMENTS.md"
    else
        echo "    ~ docs/ATOMIC_REQUIREMENTS.md (already exists, skipped)"
    fi

    # Copy CLAUDE.md if project config exists
    PROJECT_CONFIG="$REPO_DIR/projects/telegram-bot-app/CLAUDE.md"
    if [ -f "$PROJECT_CONFIG" ] && [ ! -f "$ABS_PATH/CLAUDE.md" ]; then
        cp "$PROJECT_CONFIG" "$ABS_PATH/CLAUDE.md"
        echo "    + CLAUDE.md"
    fi

    echo ""
    echo "  Done. Skills and templates installed for $ABS_PATH"
fi

# 3. Summary
echo ""
echo "[3/3] Summary"
echo "  Agents (global):  $(ls "$AGENTS_DIR"/main-orchestrator.md "$AGENTS_DIR"/telegram-architect.md "$AGENTS_DIR"/rust-lead.md "$AGENTS_DIR"/postgres-senior.md "$AGENTS_DIR"/nextjs-telegram-frontend.md 2>/dev/null | wc -l)/5 installed"
if [ -n "$PROJECT_PATH" ]; then
    echo "  Skills (project):  $(ls "$SKILLS_DIR"/*.md 2>/dev/null | wc -l)/4 installed"
fi
echo ""
echo "=== Installation complete ==="
echo ""
echo "Usage:"
echo "  In Claude Code, agents are available via Agent tool:"
echo "    subagent_type: main-orchestrator    (Opus — coordinator)"
echo "    subagent_type: telegram-architect   (Haiku — Bot API)"
echo "    subagent_type: rust-lead            (Haiku — Rust backend)"
echo "    subagent_type: postgres-senior      (Haiku — PostgreSQL)"
echo "    subagent_type: nextjs-telegram-frontend (Haiku — Next.js UI)"
