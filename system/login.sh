#!/bin/sh
# Install the greetd/tuigreet login screen. Run only after the session has been
# tested from a text console. It takes effect at the next boot.
# Undo: sudo systemctl disable greetd
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with: sudo sh $0" >&2; exit 1; }
src=$(dirname "$(readlink -f "$0")")
for bin in sway tuigreet greetd; do
    command -v "$bin" >/dev/null || { echo "missing: $bin" >&2; exit 1; }
done

current=$(systemctl show -p Id --value display-manager.service 2>/dev/null || true)
if [ -e /etc/systemd/system/display-manager.service ] && [ "$current" != greetd.service ]; then
    echo "Another login manager is enabled ($current). Disable it first:" >&2
    echo "  sudo systemctl disable $current" >&2
    exit 1
fi

install -Dm755 "$src/sway-session" /usr/local/bin/sway-session
install -Dm755 "$src/tuigreet-midnight" /usr/local/bin/tuigreet-midnight
install -Dm644 "$src/midnight-pastel.desktop" /usr/local/share/wayland-sessions/midnight-pastel.desktop
if [ -f /etc/greetd/config.toml ] && [ ! -e /etc/greetd/config.toml.orig ]; then
    cp -a /etc/greetd/config.toml /etc/greetd/config.toml.orig
fi
install -Dm644 "$src/greetd-config.toml" /etc/greetd/config.toml
systemctl enable greetd.service

echo "greetd is enabled and starts at the next boot."
echo "If it fails: Ctrl+Alt+F3, log in, then: sudo systemctl disable greetd"
