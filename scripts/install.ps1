<#
.SYNOPSIS
  Install or repair the agyreveal:// Windows HKCU URL protocol for the explorer-reveal Antigravity plugin.
  Requires zero Administrator privileges and runs zero background daemons.
#>
$ErrorActionPreference = 'Stop'

$scriptsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$pluginRoot = Split-Path -Parent $scriptsDir
$protoScript = Join-Path $scriptsDir 'protocol_handler.pyw'
$tokenFile = Join-Path $scriptsDir 'token.txt'
$configFile = Join-Path $scriptsDir 'config.json'
$rulesFile = Join-Path $pluginRoot 'rules\AGENTS.md'

# 1. Locate pythonw.exe
$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pyCmd) { throw "Python not found in PATH. Please install Python 3 first." }
$pyw = Join-Path (Split-Path $pyCmd.Source) 'pythonw.exe'
if (-not (Test-Path $pyw)) { throw "pythonw.exe not found next to python.exe ($pyw)." }

# 2. Ensure per-machine random token.txt exists
if (-not (Test-Path $tokenFile)) {
    $bytes = New-Object byte[] 16
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $token = -join ($bytes | ForEach-Object { $_.ToString('x2') })
    Set-Content -Path $tokenFile -Value $token -NoNewline -Encoding UTF8
} else {
    $token = (Get-Content -Path $tokenFile -Raw -Encoding UTF8).Trim()
}

# 3. Ensure default config.json exists
if (-not (Test-Path $configFile)) {
    '{"window_mode": "reuse_any"}' | Set-Content -Path $configFile -Encoding UTF8
}

# 4. Sync local token into rules/AGENTS.md (replaces <YOUR_TOKEN> or existing hex token)
if (Test-Path $rulesFile) {
    $content = Get-Content -Path $rulesFile -Raw -Encoding UTF8
    $updated = [regex]::Replace($content, 'token=(?:<YOUR_TOKEN>|[a-fA-F0-9]{16,64})', "token=$token")
    if ($updated -ne $content) {
        Set-Content -Path $rulesFile -Value $updated -NoNewline -Encoding UTF8
    }
}

# 5. Register HKCU agyreveal:// protocol
$regBase = 'HKCU:\Software\Classes\agyreveal'
New-Item -Path "$regBase\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path $regBase -Name '(Default)' -Value 'URL:Agy Explorer Reveal Protocol'
Set-ItemProperty -Path $regBase -Name 'URL Protocol' -Value ''
Set-ItemProperty -Path "$regBase\shell\open\command" -Name '(Default)' -Value "`"$pyw`" `"$protoScript`" `"%1`""

Write-Output "INSTALLED_OK"
Write-Output "PROTOCOL_CMD=`"$pyw`" `"$protoScript`" `"%1`""
Write-Output "TOKEN=$token"
