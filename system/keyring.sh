#!/bin/sh
# Unlock gnome-keyring with the login password (greetd only).
# Adds two "optional" PAM lines, so a keyring failure cannot block login.
# Run: sudo sh system/keyring.sh
# Undo: sudo install -m644 /etc/greetd/pam.orig /etc/pam.d/greetd
set -eu
file=${1:-/etc/pam.d/greetd}
backup=${2:-/etc/greetd/pam.orig}

[ -e /usr/lib/security/pam_gnome_keyring.so ] || {
    echo "gnome-keyring is not installed" >&2; exit 1; }
if grep -q pam_gnome_keyring "$file"; then
    echo "already set up, nothing changed"; exit 0
fi

mkdir -p "$(dirname "$backup")"
[ -e "$backup" ] || cp "$file" "$backup"

new=$(mktemp)
trap 'rm -f "$new"' EXIT
awk '
    { print }
    $1 == "auth" && $2 == "include" {
        print "auth       optional     pam_gnome_keyring.so"; a++ }
    $1 == "session" && $2 == "include" {
        print "session    optional     pam_gnome_keyring.so auto_start"; s++ }
    END { exit !(a == 1 && s == 1) }
' "$file" > "$new" || {
    echo "unexpected layout in $file, nothing changed" >&2; exit 1; }

install -m644 "$new" "$file"
echo "done; log out and back in"
