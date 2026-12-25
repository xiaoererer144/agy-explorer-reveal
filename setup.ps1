<#
.SYNOPSIS
  One-click setup for Explorer Reveal (Antigravity Plugin) on Windows.
  Copies the plugin into %USERPROFILE%\.gemini\config\plugins\explorer-reveal
  (if running from a separate clone directory) and registers the HKCU agyreveal:// protocol.
#>
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$targetDir = Join-Path $env:USERPROFILE '.gemini\config\plugins\explorer-reveal'

$normRepo = ([IO.Path]::GetFullPath($repoRoot)).TrimEnd('\').ToLowerInvariant()
$normTarget = ([IO.Path]::GetFullPath($targetDir)).TrimEnd('\').ToLowerInvariant()

if ($normRepo -ne $normTarget) {
    Write-Host "[1/2] Installing plugin files to $targetDir ..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    foreach ($item in @('plugin.json', 'README.md', 'CHANGELOG.md', 'LICENSE', 'assets', 'rules', 'skills', 'scripts')) {
        $src = Join-Path $repoRoot $item
        if (Test-Path $src) {
            Copy-Item -Path $src -Destination (Join-Path $targetDir $item) -Recurse -Force
        }
    }
} else {
    Write-Host "[1/2] Already located in Antigravity plugin directory." -ForegroundColor Cyan
}

Write-Host "[2/2] Registering Windows native agyreveal:// protocol (HKCU, no admin required)..." -ForegroundColor Cyan
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $targetDir 'scripts\install.ps1')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "Explorer Reveal plugin installed successfully!" -ForegroundColor Green
Write-Host "If the plugin does not appear in Antigravity's Plugins sidebar immediately, restart Antigravity once." -ForegroundColor DarkGray
