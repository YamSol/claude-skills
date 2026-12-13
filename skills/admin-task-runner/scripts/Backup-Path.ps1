<#
.SYNOPSIS
    Backs up a single file, folder, or registry key before it gets modified,
    so a specific change can be undone without relying on a full restore point.
.PARAMETER Path
    A filesystem path, or a registry path (HKLM:\..., HKCU:\..., etc.).
.PARAMETER BackupDir
    Directory to copy the backup into (created if missing).
#>
param(
    [Parameter(Mandatory)] [string]$Path,
    [Parameter(Mandatory)] [string]$BackupDir
)

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

if ($Path -match '^HK(LM|CU|CR|U|CC):') {
    $leaf = ($Path -split '[\\/]')[-1]
    $regFile = Join-Path $BackupDir "$leaf.reg"
    $regPath = $Path `
        -replace '^HKLM:', 'HKEY_LOCAL_MACHINE' `
        -replace '^HKCU:', 'HKEY_CURRENT_USER' `
        -replace '^HKCR:', 'HKEY_CLASSES_ROOT' `
        -replace '^HKU:',  'HKEY_USERS' `
        -replace '^HKCC:', 'HKEY_CURRENT_CONFIG'
    & reg export $regPath $regFile /y | Out-Null
    Write-Output "Registry key backed up: $Path -> $regFile"
} elseif (Test-Path $Path -PathType Container) {
    $dest = Join-Path $BackupDir (Split-Path $Path -Leaf)
    Copy-Item -Path $Path -Destination $dest -Recurse -Force
    Write-Output "Folder backed up: $Path -> $dest"
} elseif (Test-Path $Path) {
    Copy-Item -Path $Path -Destination $BackupDir -Force
    Write-Output "File backed up: $Path -> $BackupDir"
} else {
    Write-Warning "Path not found, nothing to back up: $Path"
}
