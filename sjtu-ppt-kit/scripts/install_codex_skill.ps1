param(
    [string]$CodexSkillHome = "$HOME\.codex\skills"
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$targetDir = Join-Path $CodexSkillHome "sjtu-ppt-kit"

New-Item -ItemType Directory -Force -Path $CodexSkillHome | Out-Null
Copy-Item $projectRoot $targetDir -Recurse -Force

Write-Host "Installed skill to: $targetDir" -ForegroundColor Green
