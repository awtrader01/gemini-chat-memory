---
name: remember
description: >-
  Save where we stopped to the chat memory file. Use when the user runs /remember, ends a message with
  "+m" or "+з", or says "remember chat" / «запомни чат».
---

# remember

1. If the message also contains a task, do the task first.
2. Overwrite the chat memory file: `.gemini/chat-memory.md` in the workspace root, or
   `~/.gemini/chat-memory.md` when there is no workspace. Create the `.gemini` folder if needed.
3. Up to ~30 lines, in the user's language, with these sections: goal, what is done, current state,
   decisions and why, key files, open questions, next step. Keep only what is true now: delete stale
   lines, never append a history log. Never write secrets (keys, tokens, passwords) or
   personal data into it.
4. Reply with one line: "Remembered" (in Russian: «Запомнил»).
