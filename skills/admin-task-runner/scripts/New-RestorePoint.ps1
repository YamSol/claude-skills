<#
.SYNOPSIS
    Creates a Windows System Restore point, bypassing the default 24-hour throttle.
.PARAMETER Description
    Label shown in System Restore / rstrui.exe for this checkpoint.
#>
param(
    [string]$Description = "Claude admin task $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
)

$ErrorActionPreference = 'Stop'

try {
    Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue

    # Consumer Windows throttles Checkpoint-Computer to one restore point per 24h.
    # Temporarily zero the throttle so this call always produces a fresh point,
    # then restore whatever value was there before.
    $regPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $prevFrequency = $null
    if (Test-Path $regPath) {
        $prevFrequency = (Get-ItemProperty -Path $regPath -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    }
    New-ItemProperty -Path $regPath -Name SystemRestorePointCreationFrequency -Value 0 -PropertyType DWord -Force | Out-Null

    Checkpoint-Computer -Description $Description -RestorePointType MODIFY_SETTINGS

    if ($null -ne $prevFrequency) {
        Set-ItemProperty -Path $regPath -Name SystemRestorePointCreationFrequency -Value $prevFrequency
    } else {
        Remove-ItemProperty -Path $regPath -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue
    }

    Write-Output "Restore point created: $Description"
    Get-ComputerRestorePoint | Sort-Object CreationTime | Select-Object -Last 1 |
        Select-Object SequenceNumber, Description, CreationTime, RestorePointType
} catch {
    Write-Warning "Restore point creation failed: $($_.Exception.Message)"
    Write-Warning "System Restore may be disabled for this drive, or this SKU (e.g. Server) may not support it."
}
