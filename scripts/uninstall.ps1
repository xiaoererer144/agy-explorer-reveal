<#
.SYNOPSIS
  Cleanly uninstall the agyreveal:// Windows HKCU URL protocol.
#>
$regBase = 'HKCU:\Software\Classes\agyreveal'
if (Test-Path $regBase) {
    Remove-Item -Path $regBase -Recurse -Force
    Write-Output "UNINSTALLED_OK: Removed $regBase"
} else {
    Write-Output "ALREADY_CLEAN: $regBase not found"
}
