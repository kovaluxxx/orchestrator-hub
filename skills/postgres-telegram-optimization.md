---
name: postgres-telegram-optimization
description: PostgreSQL optimization patterns for Telegram bots — JSONB for dynamic data, partitioning for messages, session storage, and high-throughput insert patterns.
---

# PostgreSQL for Telegram Bots

## Schema Essentials
- Telegram user IDs are BIGINT (up to 2^52)
- Chat IDs are BIGINT (can be negative for groups)
- Message IDs are INTEGER per-chat
- Use TIMESTAMPTZ, never TIMESTAMP

## JSONB Patterns
```sql
-- Store flexible Telegram user data
metadata JSONB DEFAULT '{}'
-- Index for containment
CREATE INDEX idx_meta ON tg_users USING GIN (metadata jsonb_path_ops);
-- Query
WHERE metadata @> '{"premium": true}'
-- Update single key (merge, not replace)
SET metadata = metadata || '{"key": "value"}'::jsonb
-- Remove key
SET metadata = metadata - 'old_key'
```

## Message Partitioning
```sql
-- Partition by month for message tables
CREATE TABLE messages (...) PARTITION BY RANGE (created_at);
-- Auto-create: use pg_partman or cron job
SELECT create_parent('public.messages', 'created_at', 'native', 'monthly');
```

## Session Store (alternative to Redis)
```sql
CREATE UNLOGGED TABLE bot_sessions (
    user_id    BIGINT PRIMARY KEY,
    state      TEXT NOT NULL,
    data       JSONB DEFAULT '{}',
    expires_at TIMESTAMPTZ NOT NULL DEFAULT now() + interval '24 hours'
);
-- UNLOGGED = faster writes, lost on crash (acceptable for sessions)
-- Cleanup expired
DELETE FROM bot_sessions WHERE expires_at < now();
```

## Batch Insert (high-throughput)
```sql
-- Use unnest for bulk inserts from Rust/sqlx
INSERT INTO messages (chat_id, user_id, content, created_at)
SELECT * FROM unnest($1::bigint[], $2::bigint[], $3::text[], $4::timestamptz[]);
```

## Connection Pool Sizing
```
App instances * pool_size < max_connections - 10 (reserved)
Example: 3 instances * 15 pool = 45 < 100 - 10 = 90 ✓
```
