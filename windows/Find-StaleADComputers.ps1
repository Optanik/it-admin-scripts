<#
.SYNOPSIS
  Finds Active Directory computer accounts that have not signed in for a number of days.

.DESCRIPTION
  Read-only. Uses lastLogonTimestamp, which replicates between domain controllers (it can lag by up to
  about 14 days, so use 30+ days). Nothing is disabled or deleted; review the list first.
  Needs the ActiveDirectory module (RSAT) and a domain account that can read computer objects.

.EXAMPLE
  .\Find-StaleADComputers.ps1 -Days 90
  .\Find-StaleADComputers.ps1 -Days 60 -CsvPath C:\Temp\stale.csv

.NOTES
  Part of https://github.com/Optanik/it-admin-scripts
#>
[CmdletBinding()]
param(
    [int]$Days = 90,
    [string]$SearchBase,
    [string]$CsvPath
)

Import-Module ActiveDirectory -ErrorAction Stop
$cutoff = (Get-Date).AddDays(-$Days)
$params = @{
    Filter     = { Enabled -eq $true }
    Properties = 'lastLogonTimestamp', 'OperatingSystem', 'Description', 'whenCreated'
}
if ($SearchBase) { $params.SearchBase = $SearchBase }

$stale = Get-ADComputer @params | ForEach-Object {
    $last = if ($_.lastLogonTimestamp) { [DateTime]::FromFileTime($_.lastLogonTimestamp) } else { $null }
    if (-not $last -or $last -lt $cutoff) {
        [pscustomobject]@{
            Name              = $_.Name
            LastLogon         = if ($last) { $last.ToString('yyyy-MM-dd') } else { 'never' }
            DaysSince         = if ($last) { [int]((Get-Date) - $last).TotalDays } else { $null }
            OperatingSystem   = $_.OperatingSystem
            Created           = $_.whenCreated.ToString('yyyy-MM-dd')
            DistinguishedName = $_.DistinguishedName
        }
    }
} | Sort-Object { if ($_.DaysSince -eq $null) { [int]::MaxValue } else { $_.DaysSince } } -Descending

Write-Host "$(@($stale).Count) enabled computer(s) with no sign-in for $Days+ days"
$stale | Format-Table Name, LastLogon, DaysSince, OperatingSystem -AutoSize
if ($CsvPath) { $stale | Export-Csv -Path $CsvPath -NoTypeInformation; Write-Host "Saved $CsvPath" }
