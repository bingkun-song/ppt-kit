param(
    [Parameter(Mandatory = $true)]
    [string]$TexFile,

    [Parameter(Mandatory = $false)]
    [string]$WorkDir = (Get-Location).Path
)

$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $false

function Add-PathIfExists {
    param([string]$PathEntry)
    if ((Test-Path $PathEntry) -and (-not (($env:Path -split ';') -contains $PathEntry))) {
        $env:Path = "$PathEntry;$env:Path"
    }
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$beamerDir = Join-Path $projectRoot "assets\SJTUBeamer"

Add-PathIfExists "C:\Users\Administrator\AppData\Local\Programs\MiKTeX\miktex\bin\x64"
Add-PathIfExists "C:\Strawberry\perl\bin"
Add-PathIfExists "C:\Strawberry\perl\site\bin"
Add-PathIfExists "C:\Strawberry\c\bin"

if (-not (Get-Command xelatex -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: xelatex not found in PATH." -ForegroundColor Red
    Write-Host "Install MiKTeX and reopen your terminal." -ForegroundColor Yellow
    exit 1
}

if (-not (Get-Command latexmk -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: latexmk not found in PATH." -ForegroundColor Red
    Write-Host "Install MiKTeX + Perl and reopen your terminal." -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path "$beamerDir\beamerthemesjtubeamer.sty")) {
    Write-Host "ERROR: SJTUBeamer assets not found: $beamerDir" -ForegroundColor Red
    exit 1
}

$texPath = Join-Path $WorkDir $TexFile
if (-not (Test-Path $texPath)) {
    Write-Host "ERROR: .tex file not found: $texPath" -ForegroundColor Red
    exit 1
}

Write-Host "=== Compiling Beamer Presentation ===" -ForegroundColor Cyan
Write-Host "  Source: $TexFile"
Write-Host "  WorkDir: $WorkDir"
Write-Host ""

Write-Host "[1/3] Deploying SJTUBeamer resources ..." -ForegroundColor Gray

$styFiles = @(
    "beamerthemesjtubeamer.sty",
    "beamercolorthemesjtubeamer.sty",
    "beamerfontthemesjtubeamer.sty",
    "beamerinnerthemesjtubeamer.sty",
    "beamerouterthemesjtubeamer.sty",
    "sjtuvi.sty",
    "sjtucover.sty"
)

foreach ($file in $styFiles) {
    Copy-Item (Join-Path $beamerDir $file) (Join-Path $WorkDir $file) -Force
}

$viSrc = Join-Path $beamerDir "vi"
$viDst = Join-Path $WorkDir "vi"
if (-not (Test-Path $viDst)) {
    Copy-Item $viSrc $viDst -Recurse -Force
}

$latexmkrcSrc = Join-Path $beamerDir "latexmkrc"
$latexmkrcDst = Join-Path $WorkDir "latexmkrc"
if ((Test-Path $latexmkrcSrc) -and (-not (Test-Path $latexmkrcDst))) {
    Copy-Item $latexmkrcSrc $latexmkrcDst -Force
}

Write-Host "[2/3] Compiling (latexmk -xelatex) ..." -ForegroundColor Gray

Push-Location $WorkDir
try {
    $quotedTexFile = '"' + $TexFile + '"'
    $output = & cmd.exe /d /c "latexmk -xelatex -interaction=nonstopmode -file-line-error $quotedTexFile 2>&1"
    $exitCode = $LASTEXITCODE
    $output | ForEach-Object {
        if ($_ -notmatch "security risk: running with elevated privileges") {
            Write-Host $_
        }
    }
} finally {
    Pop-Location
}

$pdfName = [System.IO.Path]::ChangeExtension($TexFile, ".pdf")
$pdfPath = Join-Path $WorkDir $pdfName

Write-Host "[3/3] Checking output ..." -ForegroundColor Gray

if ($exitCode -eq 0 -and (Test-Path $pdfPath)) {
    Write-Host ""
    Write-Host "=== Compilation SUCCEEDED ===" -ForegroundColor Green
    Write-Host "  Output: $pdfPath" -ForegroundColor Cyan

    $logName = [System.IO.Path]::ChangeExtension($TexFile, ".log")
    $logPath = Join-Path $WorkDir $logName
    if (Test-Path $logPath) {
        $overfulls = Select-String -Path $logPath -Pattern "Overfull \\[hv]box"
        if ($overfulls) {
            Write-Host ""
            Write-Host "*** OVERFLOW WARNINGS ***" -ForegroundColor Yellow
            $shown = @{}
            foreach ($match in $overfulls) {
                $line = $match.Line.Trim()
                if ($line -match "Overfull \\hbox") {
                    $type = "H-overflow (too wide)"
                    $fix = "shrink width, smaller font, or fewer columns"
                } else {
                    $type = "V-overflow (too tall)"
                    $fix = "reduce items, smaller font, or split frame"
                }
                $amount = ""
                if ($line -match "by (\d+\.?\d*pt)") {
                    $amount = "($($Matches[1]))"
                }
                $key = "$type$amount"
                if (-not $shown[$key]) {
                    Write-Host "  [$type] $amount" -ForegroundColor Yellow
                    Write-Host "    Fix: $fix" -ForegroundColor DarkGray
                    $shown[$key] = $true
                }
            }
        } else {
            Write-Host "  [OK] No overflow detected" -ForegroundColor DarkGray
        }
    }
    exit 0
}

Write-Host ""
Write-Host "=== Compilation FAILED (exit code: $exitCode) ===" -ForegroundColor Red

$logName = [System.IO.Path]::ChangeExtension($TexFile, ".log")
$logPath = Join-Path $WorkDir $logName
if (Test-Path $logPath) {
    Write-Host ""
    Write-Host "Recent errors:" -ForegroundColor Yellow
    Select-String -Path $logPath -Pattern "^!" | Select-Object -Last 5 | ForEach-Object {
        Write-Host "  $_" -ForegroundColor Yellow
    }
}
exit $exitCode
