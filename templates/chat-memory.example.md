# Chat memory (updated 2026-11-30, evening)

## Goal
Add /help to the price alert bot and document how to add a coin.

## Done
- /help and /start reply with the command list; an unknown command gets "not understood" + help.
- setMyCommands on start, scoped to the owner's DM only.
- /add checks the ticker against the exchange's live symbols; unknown ones are rejected.
- Selftest passes locally and on the server; deployed, backup kept as bot.py.bak_20261130.

## Current state
Running on the server. Live /help from the owner not checked yet.

## Decisions and why
- Menu scoped to the owner: other bots share this token and must not see it.

## Key files
bot.py (COMMANDS, HELP_TEXT, handle_update), bot_config.json on the server.

## Open questions
- Exchange returns 429 at peak hours (another service on the same IP); poll interval 15 s.

## Next step
Ask the owner to send /help and confirm the menu.
