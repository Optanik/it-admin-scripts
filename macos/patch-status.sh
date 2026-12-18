#!/bin/sh
# Shows how up to date this Mac is: macOS version, waiting software updates, and which need a restart.
# Read-only. The update check asks Apple's servers and can take a minute.
#   sh patch-status.sh
# Part of https://github.com/Optanik/it-admin-scripts
# Apple security releases, explained: https://optanik.com/macos-security-updates
set -u

echo "Host:     $(scutil --get ComputerName 2>/dev/null || hostname)"
echo "macOS:    $(sw_vers -productName) $(sw_vers -productVersion) (build $(sw_vers -buildVersion))"
echo "Model:    $(sysctl -n hw.model)"
echo "Uptime:   $(uptime | sed 's/.*up \([^,]*\),.*/\1/')"
last=$(defaults read /Library/Preferences/com.apple.SoftwareUpdate LastSuccessfulDate 2>/dev/null)
echo "Last check: ${last:-unknown}"
echo
echo "Checking Apple for updates..."
out=$(softwareupdate --list 2>&1)
if printf '%s\n' "$out" | grep -q "No new software available"; then
    echo "No updates waiting."
    exit 0
fi
count=$(printf '%s\n' "$out" | grep -c '^\* Label:')
restart=$(printf '%s\n' "$out" | grep -c 'Action: restart')
echo "$count update(s) waiting, $restart need a restart:"
printf '%s\n' "$out" | grep -E '^\* Label:|Title:' | sed 's/^/  /'
