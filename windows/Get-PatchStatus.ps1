<#
.SYNOPSIS
  Shows how up to date this Windows computer is: last update installed, updates waiting, and a pending reboot.

.DESCRIPTION
  Read-only. Uses the Windows Update Agent to search for updates that are not installed yet (this can take a
  minute), lists recently installed hotfixes, and checks the usual pending-reboot flags.

.EXAMPLE
  .\Get-PatchStatus.ps1
  .\Get-PatchStatus.ps1 -SkipSearch     # fast: no online search for missing updates

.NOTES
  Part of https://github.com/Optanik/it-admin-scripts
  This month's Microsoft updates, explained: https://optanik.com/patch-tuesday
#>
[CmdletBinding()]
param([switch]$SkipSearch)

$os = Get-CimInstance Win32_OperatingSystem
$hotfixes = Get-HotFix | Where-Object InstalledOn | Sort-Object InstalledOn -Descending
$last = $hotfixes | Select-Object -First 1

$reboot = $false
$reasons = @()
if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') { $reboot = $true; $reasons += 'Component Based Servicing' }
if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') { $reboot = $true; $reasons += 'Windows Update' }
$pfro = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue
if ($pfro -and $pfro.PendingFileRenameOperations) { $reboot = $true; $reasons += 'Pending file renames' }

Write-Host "Computer:        $env:COMPUTERNAME"
Write-Host "Windows:         $($os.Caption) $($os.Version) (build $($os.BuildNumber))"
Write-Host "Last boot:       $($os.LastBootUpTime)"
if ($last) {
    $days = [int]((Get-Date) - $last.InstalledOn).TotalDays
    Write-Host "Last update:     $($last.HotFixID) on $($last.InstalledOn.ToString('yyyy-MM-dd')) ($days days ago)"
} else {
    Write-Host "Last update:     none recorded"
}
Write-Host "Reboot pending:  $(if ($reboot) { 'YES (' + ($reasons -join ', ') + ')' } else { 'no' })"

if (-not $SkipSearch) {
    Write-Host "`nSearching for missing updates (this can take a minute)..."
    try {
        $searcher = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
        $result = $searcher.Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
        if ($result.Updates.Count -eq 0) {
            Write-Host "No missing updates."
        } else {
            Write-Host "$($result.Updates.Count) update(s) waiting:"
            foreach ($u in $result.Updates) {
                $sev = if ($u.MsrcSeverity) { $u.MsrcSeverity } else { '-' }
                Write-Host ("  [{0}] {1}" -f $sev, $u.Title)
            }
        }
    } catch {
        Write-Warning "Could not search Windows Update: $($_.Exception.Message)"
    }
}

Write-Host "`nLast 5 installed updates:"
$hotfixes | Select-Object -First 5 HotFixID, Description, @{n='InstalledOn';e={$_.InstalledOn.ToString('yyyy-MM-dd')}} | Format-Table -AutoSize
