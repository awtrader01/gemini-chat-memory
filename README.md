<div align="center">

# gemini-task-memory

**File-based memory for Gemini (Antigravity CLI / Gemini CLI) as a worker: rules it loads by itself, progress it writes down, and short memos instead of expensive long conversations.**

![Gemini](https://img.shields.io/badge/Gemini-Antigravity%20%7C%20Gemini%20CLI-4285F4)
![No code](https://img.shields.io/badge/runtime-none%2C%20just%20files-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

[Русская версия](README.ru.md)

</div>

---

When an agent (Claude Code, a script, you) hands jobs to Gemini through `agy -p` or `gemini -p`, two
things hurt:

1. **Every message re-sends the whole conversation.** A conversation that once looked at a video or a
   pile of big files costs hundreds of thousands of tokens on every follow-up.
2. **A new conversation knows nothing**, so every brief repeats the same rules, and a job stopped
   halfway loses its progress.

This repo fixes both with plain files that the CLI loads by itself. Conversations stay short and
disposable; what matters lives on disk.

## The layers

```
~/gemini-work/                  ← git repo: the CLI loads GEMINI.md files up to the git root
├── GEMINI.md                   ← 1. rules for EVERY job (loaded automatically)
├── JOURNAL.md                  ← 4. one entry per delegated job: time, tokens, result
└── my-game/
    ├── GEMINI.md               ← 2. project context, ≤40 lines (loaded automatically)
    └── levels-11-20/           ← one folder per task
        ├── level_10.json       ←    the example to copy
        ├── STATUS.md           ← 3. Gemini writes it after every stage
        └── NOTES.md            ← 3. memo for a fresh conversation (≤30 lines)
```

| # | File | Who writes it | What it gives |
|---|---|---|---|
| 1 | [`GEMINI.md`](GEMINI.md) | you, once | Stay in the task folder, no exploring, work in stages, update `STATUS.md`, reply in ≤3 lines. Briefs no longer repeat this |
| 2 | [`<project>/GEMINI.md`](templates/project-GEMINI.md) | the lead agent, one line at a time | Conventions learned once (engine, file formats, style) instead of in every brief |
| 3 | [`STATUS.md`](templates/STATUS.md) | Gemini, after each stage | A job can be stopped at any stage and resumed by a **new** conversation that reads it |
| 3 | [`NOTES.md`](templates/NOTES.md) | the lead agent | What an expensive conversation found (a video, big files), in ≤30 lines, so the next one does not re-watch it |
| 4 | [`JOURNAL.md`](templates/JOURNAL.md) | the lead agent, append-only | Seconds, tokens, what review found: the data to judge whether delegating pays off |

### The rules that make it work

- **New task = new conversation + new folder.** Reuse a `conversation_id` only for 1-2 fix rounds of
  the same task.
- **Start fresh** when a conversation's input passes ~150k tokens or after 2 fix rounds: a short brief
  "read `STATUS.md` and these files, then do X".
- **A follow-up about the same video or big files is a new task**, fed by `NOTES.md` and a few key
  frames, never by continuing the conversation that watched them.
- **Big task, independent stages:** each stage is its own fresh conversation in the same folder,
  reading `STATUS.md` instead of history.
- **Never let a job read earlier task folders or the journal.** If it needs an earlier result, copy
  that one file in.

## Install

**Windows (PowerShell):**

```powershell
git clone https://github.com/awtrader01/gemini-task-memory.git
cd gemini-task-memory
.\install.ps1                    # ~\gemini-work (or $env:AGY_WORK_ROOT)
.\install.ps1 -Project my-game   # also a project GEMINI.md from the template
```

**macOS / Linux:**

```bash
git clone https://github.com/awtrader01/gemini-task-memory.git
cd gemini-task-memory
./install.sh                     # or: ./install.sh --root ~/ai/gemini-work --project my-game
```

The installer creates the work root, copies `GEMINI.md` (an existing one is kept unless you pass
`-Force` / `--force`, then a `.bak` is saved), creates `JOURNAL.md` and runs `git init` there. The
git repo matters: Antigravity and Gemini CLI look for `GEMINI.md` from the current folder up to the
git root, so without it the root rules do not load.

Then run each job in its own task folder inside the root, for example `agy -p "…"` with the task
folder as the current directory.

## Related

- [claude-chat-memory](https://github.com/awtrader01/claude-chat-memory) — the same idea for Claude
  Code itself: a "where we stopped" note that survives `/clear`.
- [claude-gemini-helper](https://github.com/awtrader01/claude-gemini-helper) — an MCP server and
  skills that let Claude Code delegate to Gemini and follow these rules automatically.

## License

[MIT](LICENSE)
