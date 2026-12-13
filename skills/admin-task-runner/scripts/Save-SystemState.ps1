<#
.SYNOPSIS
    Captures a point-in-time snapshot of system state (services, installed
    programs, processes, listening ports, scheduled tasks) as CSV/text files.
.PARAMETER OutDir
    Directory to write the snapshot files into (created if missing).
.PARAMETER Label
    Filename prefix, e.g. "before" or "after", so paired snapshots are easy to diff.
#>
param(
    [Parameter(Mandatory)] [string]$OutDir,
    [string]$Label = "state"
)

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Get-CimInstance Win32_Service |
    Select-Object Name, DisplayName, State, StartMode, StartName |
    Export-Csv (Join-Path $OutDir "$Label-services.csv") -NoTypeInformation

Get-ItemProperty `
    HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, `
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', `
    HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* `
    -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName } |
    Select-Object DisplayName, DisplayVersion, Publisher, InstallDate |
    Sort-Object DisplayName |
    Export-Csv (Join-Path $OutDir "$Label-installed-programs.csv") -NoTypeInformation

Get-Process |
    Select-Object Name, Id, Path, StartTime |
    Export-Csv (Join-Path $OutDir "$Label-processes.csv") -NoTypeInformation

Get-ScheduledTask |
    Select-Object TaskName, TaskPath, State |
    Export-Csv (Join-Path $OutDir "$Label-scheduled-tasks.csv") -NoTypeInformation

netstat -ano | Out-File (Join-Path $OutDir "$Label-netstat.txt") -Encoding utf8

Get-LocalUser -ErrorAction SilentlyContinue |
    Select-Object Name, Enabled, LastLogon |
    Export-Csv (Join-Path $OutDir "$Label-local-users.csv") -NoTypeInformation

Write-Output "System state '$Label' saved to $OutDir"
