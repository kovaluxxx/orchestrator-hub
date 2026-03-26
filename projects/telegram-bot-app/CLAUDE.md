# Telegram Bot App — Claude Code Instructions

## Orchestration

Use `main-orchestrator` agent as entry point for complex tasks.
For single-domain tasks, call specialist agent directly.

## Agent Routing

- Bot API / webhook / Mini App architecture → `telegram-architect`
- Rust code (handlers, services, config) → `rust-lead`
- SQL, migrations, schema, queries → `postgres-senior`
- Next.js UI, Telegram WebApp SDK → `nextjs-telegram-frontend`
- Rust code review → `rust-reviewer`
- DB review → `database-reviewer`
- Security audit → `security-reviewer`

## Rules

- Rust: no `.unwrap()` in prod, sqlx compile-time queries, `thiserror` for errors
- PostgreSQL: BIGINT for Telegram IDs, TIMESTAMPTZ always, parameterized queries
- Frontend: `Telegram.WebApp.ready()` on mount, theme vars for colors, no hardcoded tokens
- All: bot token in env only, `initData` validated server-side

## Context Management

When context grows large, orchestrator creates `CONTEXT_SNAPSHOT.md` in project root.
All agents should read it before starting work.
