<#
.SYNOPSIS
  Lists every member of the local Administrators group on this computer.

.DESCRIPTION
  Read-only. Works on domain-joined and standalone PCs. Uses the ADSI WinNT provider instead of
  Get-LocalGroupMember, which throws on orphaned domain SIDs and can be slow on domain PCs.

.EXAMPLE
  .\Get-LocalAdmins.ps1

.NOTES
  Part of https://github.com/Optanik/it-admin-scripts
  Optanik rotates a unique local admin password on every managed Windows PC: https://optanik.com
#>
$sid = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544')
$groupName = $sid.Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
$group = [ADSI]"WinNT://$env:COMPUTERNAME/$groupName,group"

$group.psbase.Invoke('Members') | ForEach-Object {
    $path = $_.GetType().InvokeMember('ADsPath', 'GetProperty', $null, $_, $null)
    $class = $_.GetType().InvokeMember('Class', 'GetProperty', $null, $_, $null)
    $parts = $path -replace '^WinNT://', '' -split '/'
    [pscustomobject]@{
        Computer = $env:COMPUTERNAME
        Member   = $parts[-1]
        Source   = if ($parts.Count -ge 3 -or $parts[0] -eq $env:COMPUTERNAME) { 'Local' } else { $parts[0] }
        Type     = $class
    }
} | Format-Table -AutoSize
