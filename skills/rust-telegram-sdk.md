---
name: rust-telegram-sdk
description: Rust teloxide framework patterns, axum webhook integration, async handler patterns, and bot dispatcher configuration.
---

# Rust Telegram SDK (teloxide + axum)

## Minimal Bot Setup
```rust
use teloxide::prelude::*;

#[tokio::main]
async fn main() {
    let bot = Bot::from_env();
    teloxide::repl(bot, |bot: Bot, msg: Message| async move {
        bot.send_message(msg.chat.id, "pong").await?;
        Ok(())
    })
    .await;
}
```

## Dispatcher with Commands
```rust
use teloxide::{dispatching::dialogue::InMemStorage, prelude::*, utils::command::BotCommands};

#[derive(BotCommands, Clone)]
#[command(rename_rule = "lowercase")]
enum Command {
    Start,
    Help,
    Settings,
}

async fn start(bot: Bot, msg: Message) -> ResponseResult<()> {
    bot.send_message(msg.chat.id, "Welcome!").await?;
    Ok(())
}
```

## Webhook with axum
```rust
use axum::{Router, routing::post, extract::State, Json};
use teloxide::types::Update;

async fn webhook_handler(
    State(bot): State<Bot>,
    Json(update): Json<Update>,
) -> StatusCode {
    // Process update async
    tokio::spawn(async move { handle_update(bot, update).await });
    StatusCode::OK
}

let app = Router::new()
    .route("/webhook", post(webhook_handler))
    .with_state(bot);
```

## State Management with DI
```rust
#[derive(Clone)]
struct AppState {
    db: PgPool,
    redis: redis::Client,
    config: Arc<Config>,
}

// Inject via teloxide's dependency injection
dptree::deps![AppState { db, redis, config }]
```

## Error Handling
```rust
// Always return ResponseResult or custom error
// Never unwrap in handlers
async fn handler(bot: Bot, msg: Message, state: Arc<AppState>) -> Result<(), Box<dyn Error + Send + Sync>> {
    let result = state.db.fetch_optional(...).await?;
    match result {
        Some(data) => bot.send_message(msg.chat.id, format!("{data}")).await?,
        None => bot.send_message(msg.chat.id, "Not found").await?,
    };
    Ok(())
}
```
