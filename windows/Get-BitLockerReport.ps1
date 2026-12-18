<#
.SYNOPSIS
  Reports BitLocker status for every fixed drive on this computer, and whether a recovery password exists.

.DESCRIPTION
  Read-only. For each volume: protection status, encryption percentage, encryption method, and whether a
  numerical recovery password protector exists (the key you need when a PC asks for its BitLocker recovery key).
  Recovery keys themselves are NOT printed unless you pass -ShowKeys.

.EXAMPLE
  .\Get-BitLockerReport.ps1
  .\Get-BitLockerReport.ps1 -CsvPath C:\Temp\bitlocker.csv

.NOTES
  Run as Administrator. Part of https://github.com/Optanik/it-admin-scripts
  Optanik collects and vaults every BitLocker recovery key automatically: https://optanik.com
#>
[CmdletBinding()]
param(
    [string]$CsvPath,
    [switch]$ShowKeys
)

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "Run this script as Administrator."
    exit 1
}

$rows = foreach ($v in Get-BitLockerVolume) {
    $recovery = @($v.KeyProtector | Where-Object KeyProtectorType -eq 'RecoveryPassword')
    $row = [ordered]@{
        Computer            = $env:COMPUTERNAME
        Drive               = $v.MountPoint
        VolumeType          = $v.VolumeType
        Protection          = $v.ProtectionStatus
        EncryptedPercent    = $v.EncryptionPercentage
        Method              = $v.EncryptionMethod
        HasRecoveryPassword = $recovery.Count -gt 0
        Protectors          = ($v.KeyProtector.KeyProtectorType -join ', ')
    }
    if ($ShowKeys) { $row.RecoveryPassword = ($recovery.RecoveryPassword -join '; ') }
    [pscustomobject]$row
}

$rows | Format-Table -AutoSize
$missing = @($rows | Where-Object { $_.Protection -eq 'On' -and -not $_.HasRecoveryPassword })
if ($missing.Count) {
    Write-Warning "$($missing.Count) protected drive(s) have no recovery password. Add one with: Add-BitLockerKeyProtector -MountPoint C: -RecoveryPasswordProtector"
}
if ($CsvPath) {
    $rows | Export-Csv -Path $CsvPath -NoTypeInformation
    Write-Host "Saved $CsvPath"
}
