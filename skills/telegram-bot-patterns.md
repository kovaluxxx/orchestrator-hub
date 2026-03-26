---
name: telegram-bot-patterns
description: Telegram Bot API patterns, update handling, webhook setup, command routing, inline queries, and security for Rust+Next.js stack.
---

# Telegram Bot Patterns

## Update Processing Pipeline
```
Webhook POST → Validate secret header → Deserialize Update → Route by type:
  ├── Message       → Command router / text handler
  ├── CallbackQuery → Callback data parser → handler
  ├── InlineQuery   → Search → InlineQueryResult[]
  └── ChatMember    → Membership tracking
```

## Webhook Security
1. Set secret token: `setWebhook(url, secret_token=RANDOM_STRING)`
2. Validate header: `X-Telegram-Bot-Api-Secret-Token`
3. HTTPS only, valid certificate
4. Return 200 OK fast (process async)

## Command Patterns
- `/start {deep_link_param}` — entry point, parse deep links
- Use `BotCommand` scope for per-chat command lists
- Group commands: set `BotCommandScopeAllGroupChats`

## Rate Limiting
- 30 messages/second to same chat
- 20 messages/minute to same group
- Bulk: `sendMessage` queue with tokio interval

## Keyboard Types
- `ReplyKeyboardMarkup` — persistent bottom keyboard
- `InlineKeyboardMarkup` — attached to message
- `WebAppInfo` — opens Mini App from button

## File Handling
- Max 50MB download, 20MB upload via Bot API
- Use `getFile` → download URL (valid 1 hour)
- For larger: direct upload to storage, store URL in DB
