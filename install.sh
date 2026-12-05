#!/usr/bin/env bash
# Installs "memory between chats" for Gemini.
#
# Antigravity (the app and the agy CLI): a plugin in ~/.gemini/config/plugins/chat-memory/ with the
# rules (rules/AGENTS.md, always on) and two slash commands, /remember and /recall.
# Gemini CLI (optional, --gemini-cli): the rules as a marked block in ~/.gemini/GEMINI.md and the same
# two commands in ~/.gemini/commands/.
#
#   ./install.sh                   # Antigravity, English rules (trigger: +m / "remember chat")
#   ./install.sh --lang ru         # Russian rules (trigger: +з / «запомни чат»)
#   ./install.sh --gemini-cli      # also Gemini CLI
#   ./install.sh --uninstall       # remove (add --gemini-cli to remove the Gemini CLI part too)
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
lang="en"; cli=0; uninstall=0
home="${GEMINI_HOME:-$HOME/.gemini}"
while [ $# -gt 0 ]; do
  case "$1" in
    --lang) lang="${2:?--lang needs en or ru}"; shift 2 ;;
    --gemini-cli) cli=1; shift ;;
    --uninstall) uninstall=1; shift ;;
    *) echo "usage: $0 [--lang en|ru] [--gemini-cli] [--uninstall]" >&2; exit 1 ;;
  esac
done
case "$lang" in en|ru) ;; *) echo "--lang must be en or ru" >&2; exit 1 ;; esac
plugin="$home/config/plugins/chat-memory"

# --- Antigravity plugin ---
rm -rf "$plugin"
if [ "$uninstall" -eq 1 ]; then
  echo "Removed $plugin"
else
  mkdir -p "$plugin/rules"
  cp "$src/plugin.json" "$plugin/"
  cp "$src/rules/memory-rules.$lang.md" "$plugin/rules/AGENTS.md"
  cp -R "$src/skills" "$plugin/"
  echo "Antigravity: installed the chat-memory plugin ($lang) into $plugin"
fi

# --- Gemini CLI ---
if [ "$cli" -eq 1 ]; then
  start="<!-- gemini-chat-memory:start -->"
  end="<!-- gemini-chat-memory:end -->"
  target="$home/GEMINI.md"
  mkdir -p "$home/commands"
  touch "$target"
  # a start marker without its end marker (an edited file) would make the removal below eat everything
  # after it: stop instead and let the user fix the file
  count() { tr -d '\r' < "$target" | grep -cxF "$1" || true; }
  if [ "$(count "$start")" != "$(count "$end")" ] || [ "$(count "$start")" -gt 1 ]; then
    echo "error: the markers $start / $end in $target do not pair up; fix the file by hand" >&2
    exit 1
  fi
  cp "$target" "$target.bak"
  # the temp file sits next to the target, so the final mv is an atomic rename
  tmp="$(mktemp "$home/.GEMINI.md.XXXXXX")"
  trap 'rm -f "$tmp"' EXIT
  awk -v s="$start" -v e="$end" '
    { line = $0; sub(/\r$/, "", line) }
    line == s { skip = 1; next }
    line == e { skip = 0; next }
    !skip     { print }
  ' "$target" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' > "$tmp"
  if [ "$uninstall" -eq 1 ]; then
    rm -f "$home/commands/remember.toml" "$home/commands/recall.toml"
    echo "Gemini CLI: removed the block from $target and the /remember, /recall commands"
  else
    [ -s "$tmp" ] && printf '\n' >> "$tmp"
    { echo "$start"; tr -d '\r' < "$src/rules/memory-rules.$lang.md"; echo "$end"; } >> "$tmp"
    cp "$src"/gemini-cli/commands/*.toml "$home/commands/"
    echo "Gemini CLI: rules added to $target (backup: GEMINI.md.bak), commands /remember and /recall installed"
  fi
  mv "$tmp" "$target"
fi

[ "$uninstall" -eq 1 ] || echo "Start a new chat in Antigravity (or a new agy session) to load it."
