# Sets up Gemini's work folder with file-based memory:
#   <root>\GEMINI.md   rules agy / Gemini CLI loads into every job
#   <root>\JOURNAL.md  log of delegated jobs (created empty if missing)
#   <root>\.git        agy / Gemini CLI look for GEMINI.md up to the git root, so the root must be a repo
#
#   .\install.ps1                         # root = ~\gemini-work (or $env:AGY_WORK_ROOT)
#   .\install.ps1 -Root D:\ai\gemini-work
#   .\install.ps1 -Project my-game        # also creates <root>\my-game\GEMINI.md from the template
#   .\install.ps1 -Force                  # overwrite an existing root GEMINI.md (a .bak is kept)
param(
  [string]$Root = $(if ($env:AGY_WORK_ROOT) { $env:AGY_WORK_ROOT } else { Join-Path $HOME "gemini-work" }),
  [string]$Project = "",
  [switch]$Force
)
$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force $Root | Out-Null
$Root = (Resolve-Path $Root).Path

$rules = Join-Path $Root "GEMINI.md"
if ((Test-Path $rules) -and -not $Force) {
  Write-Host "Kept existing $rules (use -Force to replace it)"
} else {
  if (Test-Path $rules) { Copy-Item $rules "$rules.bak" -Force }
  Copy-Item (Join-Path $PSScriptRoot "GEMINI.md") $rules -Force
  Write-Host "Wrote $rules"
}

$journal = Join-Path $Root "JOURNAL.md"
if (-not (Test-Path $journal)) {
  [IO.File]::WriteAllText($journal, "# Gemini work journal`n", (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "Created $journal"
}

if (-not (Test-Path (Join-Path $Root ".git"))) {
  if (Get-Command git -ErrorAction SilentlyContinue) {
    git -C $Root init -q
    Write-Host "Initialised a git repository in $Root"
  } else {
    Write-Warning "git not found: run 'git init' in $Root yourself, or GEMINI.md will not load"
  }
}

if ($Project) {
  $pdir = Join-Path $Root $Project
  New-Item -ItemType Directory -Force $pdir | Out-Null
  $pfile = Join-Path $pdir "GEMINI.md"
  if (Test-Path $pfile) { Write-Host "Kept existing $pfile" }
  else {
    Copy-Item (Join-Path $PSScriptRoot "templates\project-GEMINI.md") $pfile
    Write-Host "Wrote $pfile (edit it: short project context, under ~40 lines)"
  }
}
Write-Host "Done. Gemini's work root: $Root"
