# Free IT admin scripts for Windows, Linux and macOS

Small, read-only scripts that answer the questions IT teams and MSPs ask every week: is this machine patched, is BitLocker on and is there a recovery key, who is a local admin, and which computers in Active Directory are dead.

Every script only **reads and reports**. Nothing is changed, disabled or deleted. Copy one, read it, run it.

| Script | Platform | What it tells you |
|---|---|---|
| [`windows/Get-PatchStatus.ps1`](windows/Get-PatchStatus.ps1) | Windows | Last update installed, updates still waiting (with severity), and whether a reboot is pending |
| [`windows/Get-BitLockerReport.ps1`](windows/Get-BitLockerReport.ps1) | Windows | BitLocker status of every drive and whether a recovery password exists (CSV export) |
| [`windows/Get-LocalAdmins.ps1`](windows/Get-LocalAdmins.ps1) | Windows | Every member of the local Administrators group, local or domain |
| [`windows/Find-StaleADComputers.ps1`](windows/Find-StaleADComputers.ps1) | Active Directory | Enabled computer accounts with no sign-in for N days (CSV export) |
| [`linux/patch-status.sh`](linux/patch-status.sh) | Linux | Pending and security updates and whether a reboot is needed (apt, dnf/yum, zypper, pacman) |
| [`macos/patch-status.sh`](macos/patch-status.sh) | macOS | macOS version, waiting updates and which need a restart |

## Run them

**Windows** (PowerShell as Administrator):

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Get-PatchStatus.ps1
.\windows\Get-BitLockerReport.ps1 -CsvPath C:\Temp\bitlocker.csv
.\windows\Find-StaleADComputers.ps1 -Days 90
```

**Linux and macOS:**

```sh
sh linux/patch-status.sh
sh macos/patch-status.sh
```

## Doing this on more than a few machines?

Running scripts one PC at a time stops working at about ten computers. [Optanik](https://optanik.com) is an RMM that does all of this across a whole fleet from one browser console: patch status and patching for Windows, Linux and macOS, every BitLocker recovery key collected and vaulted, rotating local admin passwords, inventory, and your own scripts run on any group of machines.

- **Free for homelabs and personal use up to 30 computers**, and free on one machine for a business, no credit card: [create an account](https://app.optanik.com/login?mode=register&type=personal)
- Try it first with no sign-up: [live demo](https://demo.optanik.com)

## Free security update trackers

Updated automatically from the vendors' own feeds:

- [Microsoft Patch Tuesday](https://optanik.com/patch-tuesday): this month's Windows updates, exploited vulnerabilities first
- [Linux security updates](https://optanik.com/linux-security-updates): Ubuntu USNs and Red Hat RHSAs
- [macOS security updates](https://optanik.com/macos-security-updates): Apple's security releases

## Contributing

Issues and pull requests are welcome. Scripts must stay read-only, need no extra modules beyond what the platform ships (RSAT for the AD script), and explain themselves in a comment at the top.

## License

[MIT](LICENSE)
