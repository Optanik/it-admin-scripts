#!/bin/sh
# Shows how up to date this Linux machine is: pending updates, security updates, and whether a reboot is needed.
# Read-only (it refreshes the package index only when run as root). Works with apt, dnf/yum, zypper and pacman.
#   sh patch-status.sh
# Part of https://github.com/Optanik/it-admin-scripts
# Ubuntu and Red Hat security notices, explained: https://optanik.com/linux-security-updates
set -u

. /etc/os-release 2>/dev/null || true
echo "Host:     $(hostname)"
echo "System:   ${PRETTY_NAME:-unknown} (kernel $(uname -r))"
echo "Uptime:   $(uptime -p 2>/dev/null || uptime)"
root=0; [ "$(id -u)" = 0 ] && root=1

if command -v apt-get >/dev/null 2>&1; then
    [ $root = 1 ] && apt-get update -qq >/dev/null 2>&1
    list=$(apt list --upgradable 2>/dev/null | grep -v '^Listing')
    total=$(printf '%s\n' "$list" | grep -c . )
    security=$(printf '%s\n' "$list" | grep -c -- '-security')
    echo "Manager:  apt"
elif command -v dnf >/dev/null 2>&1 || command -v yum >/dev/null 2>&1; then
    pm=$(command -v dnf >/dev/null 2>&1 && echo dnf || echo yum)
    total=$($pm -q check-update 2>/dev/null | grep -cE '^[[:alnum:]_.+-]+\.[[:alnum:]_]+[[:space:]]')
    security=$($pm -q updateinfo list --security 2>/dev/null | grep -c .)
    list=$($pm -q check-update 2>/dev/null | grep -E '^[[:alnum:]_.+-]+\.[[:alnum:]_]+[[:space:]]')
    echo "Manager:  $pm"
elif command -v zypper >/dev/null 2>&1; then
    list=$(zypper -q list-updates 2>/dev/null | grep '^v ')
    total=$(printf '%s\n' "$list" | grep -c .)
    security=$(zypper -q list-patches --category security 2>/dev/null | grep -c '| security')
    echo "Manager:  zypper"
elif command -v pacman >/dev/null 2>&1; then
    if command -v checkupdates >/dev/null 2>&1; then list=$(checkupdates 2>/dev/null); else list=$(pacman -Qu 2>/dev/null); fi
    total=$(printf '%s\n' "$list" | grep -c .)
    security="n/a (Arch has no security channel)"
    echo "Manager:  pacman"
else
    echo "No supported package manager found (apt, dnf, yum, zypper, pacman)." >&2
    exit 1
fi

echo "Updates:  $total pending"
echo "Security: $security"

need=no
if [ -f /var/run/reboot-required ]; then
    need="yes (/var/run/reboot-required)"
elif command -v needs-restarting >/dev/null 2>&1; then
    needs-restarting -r >/dev/null 2>&1 || need="yes (needs-restarting)"
else
    running=$(uname -r)
    if [ -d /usr/lib/modules ] && [ ! -d "/usr/lib/modules/$running" ]; then
        need="yes (running kernel $running is no longer installed)"
    fi
fi
echo "Reboot:   $need"

if [ "$total" -gt 0 ] 2>/dev/null; then
    echo
    echo "First 20 pending:"
    printf '%s\n' "$list" | head -20 | sed 's/^/  /'
fi
