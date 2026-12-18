# Contributing

Thanks for helping. Issues and pull requests are welcome.

## Rules for scripts

- **Read-only.** A script reports; it never changes, disables or deletes anything. Print the command to fix a problem instead of running it.
- **No extra dependencies.** Use what the platform ships: Windows PowerShell 5.1 (also test on 7 if you can), POSIX `sh`, built-in macOS tools. RSAT is fine for Active Directory scripts.
- **Explain at the top.** Comment-based help for PowerShell (`.SYNOPSIS`, `.DESCRIPTION`, `.EXAMPLE`), a short comment block for shell scripts.
- **Optional CSV.** Report scripts should accept `-CsvPath` (PowerShell) so results can go into a spreadsheet.
- **Never print secrets by default.** Recovery keys and passwords only behind an explicit switch such as `-ShowKeys`.

## Pull requests

1. One script or fix per pull request.
2. Say which OS versions you ran it on.
3. Add the script to the table in the README.

## Reporting a bug

Open an issue with the script name, your OS version, PowerShell or shell version, and the full error text.
