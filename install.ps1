# Installs "memory between chats" for Gemini.
#
# Antigravity (the app and the agy CLI): a plugin in ~/.gemini/config/plugins/chat-memory/ with the
# rules (rules/AGENTS.md, always on) and two slash commands, /remember and /recall.
# Gemini CLI (optional, -GeminiCli): the rules as a marked block in ~/.gemini/GEMINI.md and the same
# two commands in ~/.gemini/commands/.
#
#   .\install.ps1                  # Antigravity, English rules (trigger: +m / "remember chat")
#   .\install.ps1 -Lang ru         # Russian rules (trigger: +з / «запомни чат»)
#   .\install.ps1 -GeminiCli       # also Gemini CLI
#   .\install.ps1 -Uninstall       # remove (add -GeminiCli to remove the Gemini CLI part too)
param(
  [ValidateSet("en", "ru")] [string]$Lang = "en",
  [switch]$GeminiCli,
  [switch]$Uninstall,
  [string]$GeminiHome = $(Join-Path $HOME ".gemini")
)
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$src = $PSScriptRoot
$plugin = Join-Path $GeminiHome "config\plugins\chat-memory"

# --- Antigravity plugin ---
if (Test-Path $plugin) { Remove-Item -Recurse -Force $plugin }
if ($Uninstall) { Write-Host "Removed $plugin" }
else {
  New-Item -ItemType Directory -Force (Join-Path $plugin "rules") | Out-Null
  Copy-Item (Join-Path $src "plugin.json") $plugin
  Copy-Item (Join-Path $src "rules\memory-rules.$Lang.md") (Join-Path $plugin "rules\AGENTS.md")
  Copy-Item -Recurse (Join-Path $src "skills") $plugin
  Write-Host "Antigravity: installed the chat-memory plugin ($Lang) into $plugin"
}

# --- Gemini CLI ---
if ($GeminiCli) {
  $start = "<!-- gemini-chat-memory:start -->"
  $end = "<!-- gemini-chat-memory:end -->"
  $target = Join-Path $GeminiHome "GEMINI.md"
  New-Item -ItemType Directory -Force $GeminiHome | Out-Null
  $text = ""
  if (Test-Path $target) {
    $text = [IO.File]::ReadAllText($target, $utf8)
    Copy-Item $target "$target.bak" -Force
  }
  $pattern = "(?s)\r?\n?" + [regex]::Escape($start) + ".*?" + [regex]::Escape($end) + "\r?\n?"
  $text = [regex]::Replace($text, $pattern, "`n").TrimEnd()
  $commands = Join-Path $GeminiHome "commands"
  if ($Uninstall) {
    foreach ($c in "remember.toml", "recall.toml") { Remove-Item (Join-Path $commands $c) -ErrorAction SilentlyContinue }
    Write-Host "Gemini CLI: removed the block from $target and the /remember, /recall commands"
  } else {
    $rules = [IO.File]::ReadAllText((Join-Path $src "rules\memory-rules.$Lang.md"), $utf8).Trim()
    if ($text) { $text += "`n`n" }
    $text += "$start`n$rules`n$end"
    New-Item -ItemType Directory -Force $commands | Out-Null
    Copy-Item (Join-Path $src "gemini-cli\commands\*.toml") $commands -Force
    Write-Host "Gemini CLI: rules added to $target (backup: GEMINI.md.bak), commands /remember and /recall installed"
  }
  [IO.File]::WriteAllText($target, $text + "`n", $utf8)
}

if (-not $Uninstall) { Write-Host "Start a new chat in Antigravity (or a new agy session) to load it." }
