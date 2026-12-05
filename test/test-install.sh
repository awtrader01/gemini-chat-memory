#!/usr/bin/env bash
# Checks install.sh in a throw-away GEMINI_HOME: plugin files, install twice gives one GEMINI.md block,
# uninstall restores the user's text, a CRLF file works, and a broken marker pair stops the installer.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
GEMINI_HOME="$(mktemp -d)"
export GEMINI_HOME
trap 'rm -rf "$GEMINI_HOME"' EXIT
f="$GEMINI_HOME/GEMINI.md"
plugin="$GEMINI_HOME/config/plugins/chat-memory"
start="<!-- gemini-chat-memory:start -->"
fail() { echo "FAIL: $*" >&2; exit 1; }

printf '# My rules\n\nkeep this line\n' > "$f"
bash "$here/install.sh" --gemini-cli >/dev/null
bash "$here/install.sh" --gemini-cli --lang ru >/dev/null
for p in plugin.json rules/AGENTS.md skills/recall/SKILL.md; do [ -f "$plugin/$p" ] || fail "plugin file $p missing"; done
grep -q "Безопасность" "$plugin/rules/AGENTS.md" || fail "ru rules not in the plugin"
[ -f "$GEMINI_HOME/commands/remember.toml" ] || fail "commands not copied"
[ "$(grep -cxF "$start" "$f")" = 1 ] || fail "two installs must leave one block"
grep -q "keep this line" "$f" || fail "user text lost on install"

bash "$here/install.sh" --gemini-cli --uninstall >/dev/null
[ ! -e "$plugin" ] || fail "plugin not removed"
[ ! -e "$GEMINI_HOME/commands/remember.toml" ] || fail "commands not removed"
[ "$(cat "$f")" = "$(printf '# My rules\n\nkeep this line')" ] || fail "uninstall must restore the user's text"

printf '# CRLF rules\r\n%s\r\nold\r\n<!-- gemini-chat-memory:end -->\r\ntail line\r\n' "$start" > "$f"
bash "$here/install.sh" --gemini-cli >/dev/null
[ "$(tr -d '\r' < "$f" | grep -cxF "$start")" = 1 ] || fail "CRLF block must be replaced, not duplicated"
grep -q "tail line" "$f" || fail "CRLF text after the block lost"
grep -q "^old" "$f" && fail "old CRLF block content kept"

printf 'before\n%s\nafter the broken marker\n' "$start" > "$f"
cp "$f" "$f.orig"
if bash "$here/install.sh" --gemini-cli >/dev/null 2>&1; then fail "a start marker without an end must stop the installer"; fi
cmp -s "$f" "$f.orig" || fail "a broken file must stay unchanged"

echo "install.sh: all checks passed"
