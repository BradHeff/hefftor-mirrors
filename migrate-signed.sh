#!/usr/bin/env bash
# For the original December 2026 install. Run with sudo from a verified checkout.
set -euo pipefail
[[ $EUID == 0 ]] || { echo 'Run with sudo' >&2; exit 1; }
[[ ! -d /run/archiso && ! -e /var/lib/pacman/db.lck ]] || { echo "Use an idle installed system." >&2; exit 1; }
key="$(dirname "$(realpath "$0")")/hefftor.asc"
fingerprint=35ABD7EADC13A3630E01D79D39B743A37E642A43
[[ $(sha256sum < "$key" | cut -d' ' -f1) == c9fe3a656b2f5632dce3038e5d84d55ed1b8126a1604d911e43cda3450db3ee5 ]] || { echo 'Unexpected public key' >&2; exit 1; }
conf=/etc/pacman.conf
list=/etc/pacman.d/hefftor-mirrorlist
mkdir -p /var/backups
backup=$(mktemp -d /var/backups/hefftor.XXXXXXXX)
cp -a "$conf" "$list" "$backup/"
echo "Configuration backup in $backup"
awk '
 /^\[/ {active=($0 ~ /^\[hefftor-(apps-|3p-)?repo\]$/)}
 active && /^SigLevel = Optional TrustAll$/ {print "SigLevel = Required TrustedOnly"; n++; next}
 active && /^Include = \/etc\/pacman.d\/hefftor-mirrorlist$/ {m++}
 {print}
 END {if(n!=3 || m!=3) exit 1}
' "$conf" > "$backup/new.conf" || { echo "Expected the three original Hefftor repositories. Review the configuration manually." >&2; exit 1; }
# shellcheck disable=SC2016
echo 'Server = https://repo.hefftorlinux.com/signed/$repo/$arch' > "$backup/new.list"
pacman-key --init
pacman-key --add "$key"
pacman-key --lsign-key "$fingerprint"
rollback() {
    cp -a "$backup/pacman.conf" "$conf"
    cp -a "$backup/hefftor-mirrorlist" "$list"
    echo "Restored configuration. Refresh with pacman -Syyu before installing packages." >&2
}
trap rollback EXIT
install -m644 "$backup/new.conf" "$conf"
install -m644 "$backup/new.list" "$list"
pacman -Syyu --needed hefftor-keyring hefftor-mirrors-git
trap - EXIT
pacman-key --populate hefftor
