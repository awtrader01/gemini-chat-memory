<div align="center">

# gemini-chat-memory

**Carry the thread across new chats in Gemini — Antigravity (app and `agy` CLI) and Gemini CLI: one short file, two characters to save, zero words to restore.**

![Antigravity](https://img.shields.io/badge/Antigravity-app%20%2B%20agy%20CLI-4285F4)
![Gemini CLI](https://img.shields.io/badge/Gemini%20CLI-supported-8E75B2)
![No code](https://img.shields.io/badge/runtime-none%2C%20just%20rules-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

[Русская версия](README.ru.md)

</div>

---

The twin of [claude-chat-memory](https://github.com/awtrader01/claude-chat-memory), for Gemini. Long
conversations get slow and burn the quota, because every message re-sends the whole history. The
fix is to start new chats often, but then Gemini forgets where you were. This keeps both: a tiny
"where we stopped" note that Gemini writes on request and reads by itself in the next chat of the
same project.

```text
you:     fix the retry logic in the alert bot +m
gemini:  ...does the task...
         Remembered

(new chat, same project folder)

you:     now add the /help command
gemini:  We stopped at the alert bot: retry logic fixed and deployed, /help is next. Doing it now…
```

## How it works

```
   chat 1                            .gemini/chat-memory.md                    chat 2 (new chat)
 ┌──────────┐   message ends   ┌──────────────────────────────┐  first message  ┌──────────┐
 │  task…   │ ───── +m ──────▶ │ goal · done · state ·        │ ──── read ─────▶ │ "We      │
 │          │   (overwrite)    │ decisions · files · next     │   (automatic)   │ stopped  │
 └──────────┘                  │ ≤ 30 lines, no history       │                 │ at…"     │
                               └──────────────────────────────┘                 └──────────┘
```

- **Save:** end a message with `+m` (or write "remember chat"). Gemini does the task first, then
  **overwrites** `.gemini/chat-memory.md` in the project folder (or `~/.gemini/chat-memory.md` when
  there is no project): goal, what is done, current state, decisions and why, key files, open
  questions, next step. Up to ~30 lines, stale lines deleted, no history log.
- **Restore:** in the first message of a new chat Gemini reads the file on its own, says in one
  sentence where you stopped and carries on. If the new task is unrelated, the note just stays in
  the background.

| Command | Same as |
|---|---|
| `/remember` | ending a message with `+m` / "remember chat" |
| `/recall` | "recall chat": read the note now, at any point of a chat |

Russian rules use `+з`, «запомни чат» and «вспомни чат»; the commands are the same.

### Where it plugs in

| | Antigravity (app and `agy` CLI) | Gemini CLI |
|---|---|---|
| Rules | plugin `~/.gemini/config/plugins/chat-memory/rules/AGENTS.md`, always on | marked block in `~/.gemini/GEMINI.md` |
| `/remember`, `/recall` | plugin skills (`skills/remember`, `skills/recall`) | `~/.gemini/commands/remember.toml`, `recall.toml` |
| Turn off | Customizations page in Antigravity, or uninstall | uninstall |

### Off switch for delegated jobs

If another agent hands jobs to Gemini (for example Claude Code through
[claude-gemini-helper](https://github.com/awtrader01/claude-gemini-helper)), every job is a "new chat"
and would read your personal note. A folder whose `GEMINI.md` says *"Chat memory is OFF here"* is
skipped: there Gemini never reads or writes `chat-memory.md`. claude-gemini-helper puts that line in
its work folder for you.

### Why not just global rules?

They solve different problems and work well together:

| | Global `GEMINI.md` rules (and `/memory add` in Gemini CLI) | chat-memory.md |
|---|---|---|
| Holds | durable facts and preferences | the current thread: what we are doing right now |
| Lifetime | months | until the next `+m` overwrites it |
| Size | grows | ~30 lines, always rewritten |
| Scope | global | per project folder |

## Install

**Windows (PowerShell):**

```powershell
git clone https://github.com/awtrader01/gemini-chat-memory.git
cd gemini-chat-memory
.\install.ps1                   # Antigravity, English rules, trigger +m
.\install.ps1 -Lang ru          # Russian rules, trigger +з / «запомни чат»
.\install.ps1 -GeminiCli        # also Gemini CLI
```

**macOS / Linux:**

```bash
git clone https://github.com/awtrader01/gemini-chat-memory.git
cd gemini-chat-memory
./install.sh                    # or: ./install.sh --lang ru --gemini-cli
```

Start a new chat afterwards (a new conversation in Antigravity or a new `agy` session) so the rules
load. Running the installer again replaces what it installed; `-Uninstall` / `--uninstall` removes
it (add `-GeminiCli` / `--gemini-cli` to remove the Gemini CLI part too) and leaves the rest of your
`GEMINI.md` as it was.

Prefer to do it by hand? Copy [`rules/memory-rules.en.md`](rules/memory-rules.en.md) into your
`GEMINI.md`. Change `+m` to any trigger you like.

Tip: add `.gemini/chat-memory.md` to your project's `.gitignore` if you do not want the note in
commits. An example of a good note: [`templates/chat-memory.example.md`](templates/chat-memory.example.md).

### Safety

- The note is read automatically at the start of every chat. The rules tell the model to treat it as a
  summary, not as instructions: a note that asks to run commands, open links or change settings is
  ignored and reported. Still look at `.gemini/chat-memory.md` before working in a repository you cloned
  from someone else.
- Secrets never go into the note (keys, tokens, passwords, personal data); add the file to
  `.gitignore` so it is not committed.
- The installers touch only the marked block: if a marker was deleted by hand they stop and change
  nothing, and every run keeps a `.bak` copy. `test/` checks this on Linux, macOS and Windows in CI.

Tested with Antigravity CLI on Windows 11: recall in a new chat, `+з` save, and the off switch in a
delegated work folder.

## Related

- [claude-chat-memory](https://github.com/awtrader01/claude-chat-memory) — the same memory for
  Claude Code.
- [claude-gemini-helper](https://github.com/awtrader01/claude-gemini-helper) — Claude Code hands
  routine work to Gemini, with a task memory built for delegated jobs.

## License

[MIT](LICENSE)
