#!/usr/bin/env bash
# Install Midnight Pastel for the current user.
#
#   ./install.sh --dry-run     show what would change, change nothing
#   ./install.sh               install packages and configuration
#   --no-apps                  skip the applications in packages/apps.txt
#   --no-packages              only copy configuration
#
# Existing files that differ are copied to
# ~/.local/state/midnight-pastel/backup-<time>/ before they are replaced.
# The login screen and keyring are separate, optional steps: see the README.
set -euo pipefail

repo=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
state=$HOME/.local/state/midnight-pastel
backup=$state/backup-$(date +%Y%m%d-%H%M%S)
dry=0 apps=1 packages=1

for arg in "$@"; do
    case $arg in
        --dry-run) dry=1 ;;
        --no-apps) apps=0 ;;
        --no-packages) packages=0 ;;
        -h | --help) sed -n '2,12s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *) echo "unknown option: $arg (see --help)" >&2; exit 2 ;;
    esac
done

say() { printf '\n==> %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
die() { echo "error: $*" >&2; exit 1; }
run() { if ((dry)); then note "would run: $*"; else "$@"; fi; }

[[ $EUID -ne 0 ]] || die "run as your normal user, not root (sudo is asked for when needed)"
[[ -d $HOME ]] || die "HOME is not set"

# shellcheck source=/dev/null
os=$(. /etc/os-release && echo "$ID")
if ((packages)) && [[ $os != cachyos ]]; then
    die "package installation is written for CachyOS (found: $os). Use --no-packages to copy the configuration only."
fi

nvidia=0
for dev in /sys/bus/pci/devices/*; do
    [[ $(cat "$dev/class" 2>/dev/null) == 0x03* && $(cat "$dev/vendor" 2>/dev/null) == 0x10de ]] && nvidia=1
done

read_list() { grep -vE '^[[:space:]]*(#|$)' "$repo/packages/$1.txt"; }
wanted=()
mapfile -t wanted < <(read_list desktop)
((apps)) && mapfile -t -O "${#wanted[@]}" wanted < <(read_list apps)
((nvidia)) && mapfile -t -O "${#wanted[@]}" wanted < <(read_list nvidia)

say "Midnight Pastel"
note "configuration goes into $HOME; replaced files are backed up first"
if ((packages)); then
    note "${#wanted[@]} packages will be checked; pacman upgrades the system at the same time (-Syu)"
fi
if ((nvidia)); then
    note "NVIDIA GPU found. This script does not install or change graphics drivers."
    [[ -e /sys/module/nvidia_drm ]] ||
        note "WARNING: nvidia_drm is not loaded. Install NVIDIA's driver with CachyOS's hardware tool first."
fi
if ! ((dry)); then
    read -r -p "Continue? [y/N] " answer
    [[ $answer == [yY]* ]] || die "nothing changed"
fi

if ((packages)); then
    say "Packages"
    run sudo pacman -Syu --needed "${wanted[@]}"
fi

# --- files -----------------------------------------------------------------
save() { # keep a copy of a file before it changes
    local rel=${1#"$HOME"/}
    mkdir -p "$backup/$(dirname "$rel")"
    cp -a "$1" "$backup/$rel"
}

put() { # source destination
    local src=$1 dest=$2
    if [[ -e $dest ]] && cmp -s "$src" "$dest"; then
        return
    fi
    if ((dry)); then
        if [[ -e $dest ]]; then note "would replace (with backup): $dest"; else note "would add: $dest"; fi
        return
    fi
    if [[ -e $dest || -L $dest ]]; then
        save "$dest"
        rm -f "$dest" # never write through an existing symlink
        note "replaced $dest"
    fi
    install -D -m "$(stat -c %a "$src")" "$src" "$dest"
}

say "Configuration"
while IFS= read -r -d '' file; do
    rel=${file#"$repo"/config/}
    [[ $rel == sway/local.conf.example ]] && continue
    put "$file" "$HOME/.config/$rel"
done < <(find "$repo/config" -type f -print0 | sort -z)
put "$repo/local/bin/appimage" "$HOME/.local/bin/appimage"
for file in "$repo"/local/share/applications/*.desktop; do
    name=${file##*/}
    put "$file" "$HOME/.local/share/applications/$name"
done

# Super+F1 opens the keybinding reference
if ! ((dry)); then
    mkdir -p "$HOME/.config/midnight-pastel"
    cat "$repo/docs/keybindings.md" >"$HOME/.config/midnight-pastel/keys.md"
fi

# Settings for this machine only: created once, never overwritten
local_conf=$HOME/.config/sway/conf.d/90-local.conf
if [[ ! -e $local_conf ]]; then
    if ((dry)); then
        note "would add: $local_conf"
    else
        install -D -m 644 "$repo/config/sway/local.conf.example" "$local_conf"
        layout=$(localectl status 2>/dev/null | awk -F': *' '/X11 Layout/{print $2}') || layout=
        if [[ $layout =~ ^[a-z,]+$ ]]; then
            printf 'input type:keyboard xkb_layout %s\n' "$layout" >>"$local_conf"
        fi
    fi
fi

# Fish: keep an existing config.fish untouched
if [[ ! -e $HOME/.config/fish/config.fish ]]; then
    if ((dry)); then
        note "would add: $HOME/.config/fish/config.fish"
    else
        mkdir -p "$HOME/.config/fish"
        cat >"$HOME/.config/fish/config.fish" <<'EOF'
test -r /usr/share/cachyos-fish-config/cachyos-config.fish
and source /usr/share/cachyos-fish-config/cachyos-config.fish
EOF
    fi
fi

say "Wallpapers"
walls=$HOME/Pictures/Wallpapers
for file in "$repo"/wallpapers/*.{png,jpg}; do
    [[ -e $walls/${file##*/} ]] || run install -D -m 644 "$file" "$walls/${file##*/}"
done
run install -D -m 644 "$repo/CREDITS.md" "$walls/midnight-pastel-CREDITS.md"
if [[ ! -e $state/wallpaper ]]; then
    run mkdir -p "$state"
    run ln -sfn "$walls/pixel-city-windows.png" "$state/wallpaper"
fi

say "Appearance"
setting() { # schema key value
    command -v gsettings >/dev/null || return 0
    if ((dry)); then
        note "would set: $1 $2 $3"
        return
    fi
    local old
    old=$(gsettings get "$1" "$2" 2>/dev/null) || return 0
    mkdir -p "$backup"
    printf 'gsettings set %s %s "%s"\n' "$1" "$2" "$old" >>"$backup/restore-gsettings.sh"
    gsettings set "$1" "$2" "$3" || note "could not set $2"
}
iface=org.gnome.desktop.interface
setting $iface gtk-theme adw-gtk3-dark
setting $iface icon-theme Papirus-Dark
setting $iface font-name 'Inter 11'
setting $iface document-font-name 'Inter 11'
setting $iface monospace-font-name 'JetBrainsMono Nerd Font 11'
setting $iface color-scheme prefer-dark
setting $iface cursor-theme Adwaita
# Waybar already shows Bluetooth, so no second icon in the tray
setting org.blueman.general plugin-list "['!StatusNotifierItem']"

if ((apps)); then
    put "$repo/local/share/gtksourceview-4/styles/midnight-pastel.xml" \
        "${XDG_DATA_HOME:-$HOME/.local/share}/gtksourceview-4/styles/midnight-pastel.xml"
    mousepad_view=org.xfce.mousepad.preferences.view
    setting "$mousepad_view" color-scheme midnight-pastel
    setting "$mousepad_view" font-name 'JetBrainsMono Nerd Font 11.5'
    setting "$mousepad_view" use-default-monospace-font false

    say "Default applications"
    mimeapps=$HOME/.config/mimeapps.list
    if [[ -e $mimeapps ]] && ! ((dry)); then save "$mimeapps"; fi
    associate() { # desktop-file mime-type...
        local app=$1
        shift
        if ((dry)); then
            note "would open $1 (and similar) with $app"
        elif [[ -e /usr/share/applications/$app || -e $HOME/.local/share/applications/$app ]]; then
            xdg-mime default "$app" "$@" || note "could not set defaults for $app"
        fi
    }
    associate thunar.desktop inode/directory
    associate helium.desktop x-scheme-handler/http x-scheme-handler/https text/html application/pdf
    associate org.gnome.Loupe.desktop image/png image/jpeg image/webp image/gif image/svg+xml
    associate mpv.desktop video/mp4 video/x-matroska video/webm audio/mpeg audio/flac audio/ogg
    associate org.gnome.FileRoller.desktop application/zip application/x-7z-compressed application/x-compressed-tar
    mousepad=org.xfce.mousepad.desktop
    associate "$mousepad" text/plain text/markdown text/x-log text/x-python text/x-csrc text/x-chdr \
        application/x-shellscript application/json application/toml application/yaml application/xml

    old_launcher=$HOME/.local/share/applications/micro.desktop
    if [[ -f $old_launcher ]] && grep -Fxq 'Exec=kitty -e micro %F' "$old_launcher" &&
        { ((dry)) || [[ $(xdg-mime query default text/plain) == "$mousepad" ]]; }; then
        if ! ((dry)); then save "$old_launcher"; fi
        run rm -f -- "$old_launcher"
    fi
fi

if ((dry)); then
    say "Dry run finished: nothing was changed"
    exit 0
fi

systemctl --user daemon-reload 2>/dev/null || true
if command -v sway >/dev/null; then
    say "Checking the Sway configuration"
    flag=()
    ((nvidia)) && flag=(--unsupported-gpu)
    # sway -C exits 0 even for a broken file, so look at what it says
    report=$(WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 sway -C "${flag[@]}" 2>&1) || report+=$'\nError(s) loading config'
    if grep -qE 'Error on line|Error\(s\) loading config' <<<"$report"; then
        note "sway reports a problem:"
        grep 'Error on line' <<<"$report" || true
    else
        note "ok"
    fi
fi

say "Done"
[[ -d $backup ]] && note "previous files: $backup"
note "Test the session from a text console:  sh $repo/system/sway-session"
note "Then, if you want the login screen:    sudo sh $repo/system/login.sh"
