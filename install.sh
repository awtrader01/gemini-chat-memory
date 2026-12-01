#!/usr/bin/env bash
# Sets up Gemini's work folder with file-based memory:
#   <root>/GEMINI.md   rules agy / Gemini CLI loads into every job
#   <root>/JOURNAL.md  log of delegated jobs (created empty if missing)
#   <root>/.git        agy / Gemini CLI look for GEMINI.md up to the git root, so the root must be a repo
#
#   ./install.sh                          # root = ~/gemini-work (or $AGY_WORK_ROOT)
#   ./install.sh --root ~/ai/gemini-work
#   ./install.sh --project my-game        # also creates <root>/my-game/GEMINI.md from the template
#   ./install.sh --force                  # overwrite an existing root GEMINI.md (a .bak is kept)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="${AGY_WORK_ROOT:-$HOME/gemini-work}"
project=""
force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="${2:?--root needs a path}"; shift 2 ;;
    --project) project="${2:?--project needs a name}"; shift 2 ;;
    --force) force=1; shift ;;
    *) echo "usage: $0 [--root PATH] [--project NAME] [--force]" >&2; exit 1 ;;
  esac
done

mkdir -p "$root"
root="$(cd "$root" && pwd)"

if [ -f "$root/GEMINI.md" ] && [ "$force" -eq 0 ]; then
  echo "Kept existing $root/GEMINI.md (use --force to replace it)"
else
  [ -f "$root/GEMINI.md" ] && cp "$root/GEMINI.md" "$root/GEMINI.md.bak"
  cp "$here/GEMINI.md" "$root/GEMINI.md"
  echo "Wrote $root/GEMINI.md"
fi

if [ ! -f "$root/JOURNAL.md" ]; then
  echo "# Gemini work journal" > "$root/JOURNAL.md"
  echo "Created $root/JOURNAL.md"
fi

if [ ! -e "$root/.git" ]; then
  if command -v git >/dev/null 2>&1; then
    git -C "$root" init -q
    echo "Initialised a git repository in $root"
  else
    echo "warning: git not found: run 'git init' in $root yourself, or GEMINI.md will not load" >&2
  fi
fi

if [ -n "$project" ]; then
  mkdir -p "$root/$project"
  if [ -f "$root/$project/GEMINI.md" ]; then
    echo "Kept existing $root/$project/GEMINI.md"
  else
    cp "$here/templates/project-GEMINI.md" "$root/$project/GEMINI.md"
    echo "Wrote $root/$project/GEMINI.md (edit it: short project context, under ~40 lines)"
  fi
fi
echo "Done. Gemini's work root: $root"
