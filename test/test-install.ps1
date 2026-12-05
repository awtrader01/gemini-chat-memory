# Checks install.ps1 in a throw-away GeminiHome: plugin files, install twice gives one GEMINI.md block,
# uninstall restores the user's text, and a broken marker pair stops the installer without changes.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$gh = Join-Path ([IO.Path]::GetTempPath()) ("gcm-test-" + [guid]::NewGuid())
New-Item -ItemType Directory $gh | Out-Null
$f = Join-Path $gh "GEMINI.md"
$plugin = Join-Path $gh "config\plugins\chat-memory"
$start = "<!-- gemini-chat-memory:start -->"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$install = Join-Path $root "install.ps1"
function Fail($m) { throw "FAIL: $m" }
function Count($t, $s) { [regex]::Matches($t, [regex]::Escape($s)).Count }
try {
  [IO.File]::WriteAllText($f, "# My rules`n`nkeep this line`n", $utf8)
  & $install -GeminiCli -GeminiHome $gh | Out-Null
  & $install -GeminiCli -GeminiHome $gh -Lang ru | Out-Null
  foreach ($p in "plugin.json", "rules\AGENTS.md", "skills\recall\SKILL.md") {
    if (-not (Test-Path (Join-Path $plugin $p))) { Fail "plugin file $p missing" }
  }
  if (-not (Test-Path (Join-Path $gh "commands\remember.toml"))) { Fail "commands not copied" }
  $t = [IO.File]::ReadAllText($f, $utf8)
  if ((Count $t $start) -ne 1) { Fail "two installs must leave one block" }
  if ($t -notmatch "keep this line") { Fail "user text lost on install" }

  & $install -GeminiCli -GeminiHome $gh -Uninstall | Out-Null
  if (Test-Path $plugin) { Fail "plugin not removed" }
  if (Test-Path (Join-Path $gh "commands\remember.toml")) { Fail "commands not removed" }
  if ([IO.File]::ReadAllText($f, $utf8) -ne "# My rules`n`nkeep this line`n") { Fail "uninstall must restore the user's text" }

  $broken = "before`n$start`nafter the broken marker`n"
  [IO.File]::WriteAllText($f, $broken, $utf8)
  $stopped = $false
  try { & $install -GeminiCli -GeminiHome $gh | Out-Null } catch { $stopped = $true }
  if (-not $stopped) { Fail "a start marker without an end must stop the installer" }
  if ([IO.File]::ReadAllText($f, $utf8) -ne $broken) { Fail "a broken file must stay unchanged" }
  Write-Host "install.ps1: all checks passed"
} finally {
  Remove-Item -Recurse -Force $gh
}
