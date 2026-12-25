param(
    [Parameter(Mandatory=$true)][string]$TargetPath,
    [ValidateSet('reuse_any', 'reuse_same', 'new_window')][string]$Mode = 'reuse_any'
)

$ErrorActionPreference = 'SilentlyContinue'

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinFocus {
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
}
"@

function Activate-Window([IntPtr]$hwnd) {
    if ($hwnd -eq [IntPtr]::Zero) { return }
    if ([WinFocus]::IsIconic($hwnd)) {
        [WinFocus]::ShowWindow($hwnd, 9) | Out-Null # SW_RESTORE
    }
    [WinFocus]::SetForegroundWindow($hwnd) | Out-Null
}

function Select-FileInWindow($win, [string]$fileName) {
    if (-not $fileName) { return }
    try {
        $item = $win.Document.Folder.ParseName($fileName)
        if ($item) {
            # 29 = SVSI_SELECT(1) | SVSI_DESELECTOTHERS(4) | SVSI_ENSUREVISIBLE(8) | SVSI_FOCUSED(16)
            $win.Document.SelectItem($item, 29)
        }
    } catch {}
}

$isDir = Test-Path -LiteralPath $TargetPath -PathType Container
$folderPath = if ($isDir) { $TargetPath } else { Split-Path -Parent $TargetPath }
$fileName = if ($isDir) { '' } else { Split-Path -Leaf $TargetPath }
$normFolder = $folderPath.TrimEnd('\').ToLowerInvariant()

if ($Mode -eq 'new_window') {
    if ($isDir) {
        Start-Process explorer.exe -ArgumentList "`"$TargetPath`""
    } else {
        Start-Process explorer.exe -ArgumentList "/select,`"$TargetPath`""
    }
    Write-Output "NEW_WINDOW"
    exit 0
}

$shell = New-Object -ComObject Shell.Application
$wins = @($shell.Windows() | Where-Object { $_.FullName -like '*explorer.exe' })

# 1. Check if any open Explorer window/tab is already showing the exact target folder
foreach ($w in $wins) {
    try {
        $p = $w.Document.Folder.Self.Path
        if ($p -and ($p.TrimEnd('\').ToLowerInvariant() -eq $normFolder)) {
            Activate-Window ([IntPtr]$w.HWND)
            Select-FileInWindow $w $fileName
            Write-Output "REUSED_SAME"
            exit 0
        }
    } catch {}
}

# 2. If mode is reuse_any and there is an existing Explorer window, navigate it in-place
if ($Mode -eq 'reuse_any' -and $wins.Count -gt 0) {
    $win = $wins[$wins.Count - 1]
    try {
        $win.Navigate2($folderPath)
        Activate-Window ([IntPtr]$win.HWND)
        if ($fileName) {
            for ($i = 0; $i -lt 25; $i++) {
                Start-Sleep -Milliseconds 60
                $cur = $null
                try { $cur = $win.Document.Folder.Self.Path } catch {}
                if ($cur -and ($cur.TrimEnd('\').ToLowerInvariant() -eq $normFolder)) {
                    Select-FileInWindow $win $fileName
                    break
                }
            }
        }
        Write-Output "REUSED_NAVIGATED"
        exit 0
    } catch {}
}

# 3. Fallback: no existing reusable window -> open a fresh Explorer window
if ($isDir) {
    Start-Process explorer.exe -ArgumentList "`"$TargetPath`""
} else {
    Start-Process explorer.exe -ArgumentList "/select,`"$TargetPath`""
}
Write-Output "OPENED_FIRST"
