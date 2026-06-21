param(
    [Parameter(Mandatory = $true)]
    [string]$TargetDir,

    [Parameter(Mandatory = $false)]
    [ValidateSet("group-meeting", "academic-report", "thesis-defense")]
    [string]$Template = "group-meeting",

    [Parameter(Mandatory = $false)]
    [string]$TexName = "slides.tex"
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolkitRoot = Split-Path -Parent $scriptDir

if (-not [System.IO.Path]::IsPathRooted($TargetDir)) {
    $TargetDir = Join-Path (Get-Location).Path $TargetDir
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "scripts") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "templates") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "assets\SJTUBeamer") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "figures") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "results") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "notes") | Out-Null

Copy-Item (Join-Path $toolkitRoot "scripts\compile_tex.ps1") (Join-Path $TargetDir "scripts\compile_tex.ps1") -Force
Copy-Item (Join-Path $toolkitRoot "scripts\pdf_to_pptx.py") (Join-Path $TargetDir "scripts\pdf_to_pptx.py") -Force
Copy-Item (Join-Path $toolkitRoot "scripts\preview_slides.py") (Join-Path $TargetDir "scripts\preview_slides.py") -Force

Copy-Item (Join-Path $toolkitRoot "templates\*.tex") (Join-Path $TargetDir "templates") -Force
Copy-Item (Join-Path $toolkitRoot "assets\SJTUBeamer\*") (Join-Path $TargetDir "assets\SJTUBeamer") -Recurse -Force

$templatePath = Join-Path $toolkitRoot "templates\$Template.tex"
Copy-Item $templatePath (Join-Path $TargetDir $TexName) -Force

Write-Host "=== PPT Project Ready ===" -ForegroundColor Green
Write-Host "  Target:   $TargetDir"
Write-Host "  Template: $Template"
Write-Host "  Slides:   $TexName"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Put figures into figures\ or results\"
Write-Host "  2. Edit $TexName"
Write-Host "  3. Run:"
Write-Host "     powershell -ExecutionPolicy Bypass -File .\scripts\compile_tex.ps1 -TexFile $TexName"
