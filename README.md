# Midnight Pastel

A minimal, modular Sway desktop with nighttime pastel colours, pixel-art wallpapers, and native Wayland tools. Built for everyday use, not just screenshots.

[Install](#install) · [Screenshots](#screenshots) · [Keybindings](docs/keybindings.md) ·
[Wallpapers](#wallpapers)

[![Sway with Waybar, Kitty and Thunar over a lavender pixel-art skyline](screenshots/overview.png)](screenshots/overview.png)

*Kitty and Thunar over [FisherG’s lavender skyline](CREDITS.md#wallpapers).*

## Screenshots

| App launcher · `Super+Space` | Wallpaper picker · `Super+w` |
| --- | --- |
| <a href="screenshots/launcher.png"><img src="screenshots/launcher.png" width="410" alt="Fuzzel searching for a terminal over a blue pixel-art city"></a> | <a href="screenshots/wallpaper-picker.png"><img src="screenshots/wallpaper-picker.png" width="410" alt="The Pixel art wallpaper category with Random from this category selected"></a> |

[Blue desktop](screenshots/desktop.png) · [Tiled layout](screenshots/tiled.png) ·
[Power menu](screenshots/power.png) · [Lock screen](screenshots/lock.png)

## Install

For CachyOS. If you use NVIDIA, see the [driver notes](#nvidia) first.

```sh
git clone https://github.com/ibraking09/midnight-pastel.git
cd midnight-pastel
./install.sh --dry-run
```

When the preview looks right, run `./install.sh`. The default install also
updates the system (`pacman -Syu --needed`) and backs up any configuration files
it replaces to `~/.local/state/midnight-pastel/`.

Text files open in Mousepad with Midnight Pastel syntax colours and the same
JetBrains Mono font as Kitty. Use `nano` for terminal editing.

- `./install.sh --no-apps` skips the optional application packages.
- `./install.sh --no-packages` runs the desktop setup without installing packages.

To try Sway, switch to a text console with `Ctrl+Alt+F3`, sign in, and run:

```sh
sh system/sway-session
```

<details>
<summary>Optional: login screen and keyring unlock</summary>

Once the Sway session works, you can add greetd and keyring unlock:

```sh
sudo sh system/login.sh    # greetd with tuigreet, from the next boot
sudo sh system/keyring.sh  # unlock gnome-keyring with your login password
```

The keyring script backs up the original PAM config to `/etc/greetd/pam.orig`.

</details>

## Keybindings

Super is the Windows key. [Read the full shortcut list](docs/keybindings.md)
or press `Super+F1` to open it on the desktop.

| Keys | Action |
|---|---|
| `Super+Return` | Open the terminal |
| `Super+Space` | Launch an app |
| `Super+e` | Open files |
| `Super+w` | Pick a wallpaper |
| `Super+1` to `Super+4` | Switch workspaces |
| `Super+x` | Open the power menu |

## Wallpapers

Press `Super+w` to browse wallpaper categories or choose **All wallpapers**.
Choose the first entry to pick a random wallpaper from that list, or press
`Esc` to go back to the categories.
To add your own, drop them into `~/Pictures/Wallpapers`. New files appear under
**Unsorted** until you list them in `~/.config/sway/wallpaper-categories`.
Browse [`wallpapers/`](wallpapers/) for the images, or see
[artist credits](CREDITS.md) and the [wallpaper source notes](wallpapers/SOURCES.md)
for licences.

## Repo layout

| Path | What's there |
|---|---|
| [`config/sway/`](config/sway/) | Sway settings, keybindings, and scripts for menus and capture |
| [`config/waybar/`](config/waybar/) | Bar modules and styling |
| [`config/`](config/) | Other app settings, including Fuzzel, Mako, Kitty, Fish and Swaylock |
| [`local/share/gtksourceview-4/styles/`](local/share/gtksourceview-4/styles/) | Mousepad syntax colours |
| [`packages/`](packages/) | Package lists for the desktop, optional apps and NVIDIA |
| [`system/`](system/) | Session startup, greetd/tuigreet login and keyring scripts |
| [`docs/`](docs/) | Full keyboard reference |
| [`wallpapers/`](wallpapers/) | Wallpaper files and source notes |

## Customising the desktop

### Monitor

Put machine-specific settings in `~/.config/sway/conf.d/90-local.conf`. The
installer creates it once and keeps your changes. To set a different refresh
rate, run `swaymsg -t get_outputs` to find the monitor name and supported modes,
then add a line like this to `90-local.conf`:

```text
output DP-1 mode 2560x1440@165Hz
```

### NVIDIA

I tested this on an RTX 5070 with the open kernel module (driver 620), Sway
1.12, at 2560×1440 and 165 Hz. I haven't tested AMD or Intel.

- Install the driver first with CachyOS's hardware tool. Start Sway with
  `sh system/sway-session`; it adds `--unsupported-gpu` when NVIDIA's module is
  loaded.
- mpv uses `libva-nvidia-driver` for hardware decoding. I leave hardware
  decoding off in Helium because it only worked with the GPU process's sandbox
  disabled.
- Variable refresh rate is off. You can try `output <name> adaptive_sync on`
  in your local config, though it can flicker on the desktop.

### Palette and fonts

The bar, terminal and menus use JetBrainsMono Nerd Font. GTK apps use Inter,
adw-gtk3 and Papirus icons.

<details>
<summary>Colour values</summary>

| Colour | Hex | Used for |
|---|---|---|
| Base | `#191724` | Backgrounds |
| Surface | `#26233A` | Selections, separators |
| Lavender | `#C4A7E7` | Focus, accents |
| Rose | `#EBBCBA` | Audio, titles |
| Frost | `#9CCFD8` | Memory, hardware |
| Gold | `#F6C177` | Volume, warnings |
| Sage | `#A6DA95` | Network, success |
| Text | `#E0DEF4` | Text |
| Muted | `#6E6A86` | Inactive items |
| Love | `#EB6F92` | Errors |

</details>

## Small commands

| Command | Does |
|---|---|
| `upd` | Update repo, AUR and Flatpak packages; asks before removing orphans |
| `ytmp3 URL` | Save audio as MP3, for media you own or may download |
| `appimage add FILE` | Add an AppImage to the launcher (also `list`, `remove`) |

The screen locks after 10 idle minutes and turns off after 11. Fullscreen
windows and Steam or Gamescope games hold this off.

Notification popups are muted while a Steam/Proton game, Gamescope, or Sober
has focus, even in a window. Review missed notifications with `Super+n`.

## Credits and license

The colours borrow from [Rosé Pine](https://rosepinetheme.com),
[Catppuccin](https://catppuccin.com) and [Nord](https://www.nordtheme.com).
The keybindings and `appimage` come from my earlier setup,
[KIRI](https://github.com/ibraking09/kiri).

The configuration and scripts are [MIT](LICENSE). The wallpapers keep their own
licences.
