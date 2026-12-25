# Midnight Pastel

My Sway setup for CachyOS: a plain Wayland desktop in quiet, nighttime colours.

I wanted a classic Unix desktop that stays out of the way. Each job goes to an
ordinary program with an ordinary config file, and the few scripts are short
shell. There is no custom shell, blur or animation, windows have square corners,
and there is one fixed palette everywhere.

![Desktop](screenshots/desktop.png)

![Tiled windows](screenshots/tiled.png)

| Launcher | Power menu |
|---|---|
| ![Launcher](screenshots/launcher.png) | ![Power menu](screenshots/power.png) |

![Lock screen](screenshots/lock.png)

## Components

| Job | Program |
|---|---|
| Compositor | Sway |
| Bar | Waybar |
| Launcher and menus | Fuzzel |
| Notifications | Mako |
| Wallpaper, lock, idle | swaybg, swaylock, swayidle |
| Terminal and shell | Kitty, Fish |
| Files | Thunar |
| Login screen | greetd with tuigreet |
| Audio, network, Bluetooth | pavucontrol, NetworkManager, Blueman |
| Screenshots, recording, clipboard | grim and slurp, gpu-screen-recorder, cliphist |
| System | fastfetch, btop |
| Portals, polkit, keyring | xdg-desktop-portal (wlr, gtk), polkit-gnome, gnome-keyring |

The full package lists are in [`packages/`](packages): `desktop.txt` is the
desktop itself, `apps.txt` is the applications I use with it (Helium, mpv,
Loupe, File Roller, micro and a few tools), and `nvidia.txt` is added only when
an NVIDIA card is present.

## Palette and type

| Colour | Hex | Used for |
|---|---|---|
| Base | `#191724` | Backgrounds |
| Surface | `#26233A` | Selections, separators |
| Lavender | `#C4A7E7` | Focus, accents |
| Rose | `#EBBCBA` | Media, titles |
| Frost | `#9CCFD8` | Memory, hardware |
| Gold | `#F6C177` | Volume, warnings |
| Sage | `#A6DA95` | Network, success |
| Text | `#E0DEF4` | Text |
| Muted | `#6E6A86` | Inactive items |
| Love | `#EB6F92` | Errors |

JetBrainsMono Nerd Font for the bar, terminal and menus; Inter for graphical
applications. GTK uses adw-gtk3 with Papirus icons.

## Install

For CachyOS. The script copies configuration into your home directory and
installs the packages with `pacman -Syu --needed`, which also upgrades the
system. Files you already have are backed up to
`~/.local/state/midnight-pastel/` before being replaced. It does not touch your
bootloader, kernel or graphics driver.

```sh
git clone https://github.com/ibraking09/midnight-pastel.git
cd midnight-pastel
./install.sh --dry-run   # see what it would do
./install.sh
```

`--no-apps` leaves out `apps.txt`; `--no-packages` only copies configuration.

Then try the session from a text console (Ctrl+Alt+F3):

```sh
sh system/sway-session
```

Once that works, the login screen is optional:

```sh
sudo sh system/login.sh    # greetd with tuigreet, from the next boot
sudo sh system/keyring.sh  # unlock gnome-keyring with your login password
```

The second script adds two `optional` lines to `/etc/pam.d/greetd` and keeps
the original in `/etc/greetd/pam.orig`.

### Your monitor

Settings for one machine belong in `~/.config/sway/conf.d/90-local.conf`, which
the installer creates once and never overwrites. Sway picks a monitor's
preferred mode, which is often 60 Hz. To use a faster one:

```sh
swaymsg -t get_outputs            # names and modes
# then in 90-local.conf:
output DP-1 mode 2560x1440@165Hz
```

## NVIDIA

I run this on an RTX 5070 with the open kernel module (driver 620), Sway 1.12,
at 2560x1440 and 165 Hz. That is the only machine it has been tried on.

- Sway does not officially support NVIDIA's driver. `system/sway-session` adds
  `--unsupported-gpu` when the module is loaded, so start Sway with that script
  and not with plain `sway`.
- Install the driver first, with CachyOS's hardware tool. The installer never
  changes it.
- Hardware video decoding goes through `libva-nvidia-driver`. mpv uses it.
- In Helium, GPU decoding only worked with the GPU process's sandbox switched
  off, so I leave it off.
- Variable refresh rate is off. `output <name> adaptive_sync on` turns it on,
  but it can flicker on the desktop.

On AMD and Intel the session script skips the NVIDIA settings, though I haven't
tested either.

## Keybindings

Super is the Windows key. Super+F1 shows this list on the desktop.

### Apps and menus
| Keys | Action |
|---|---|
| Super+Return | Terminal |
| Super+Space | Launcher (type to search) |
| Super+e | Files |
| Super+b | Browser (Helium, or Firefox) |
| Super+w | Wallpaper picker |
| Super+v | Clipboard history (Enter copies, Delete removes) |
| Super+n | Notifications |
| Super+Shift+n | Night light |
| Super+i | Network menu |
| Super+Shift+b | Bluetooth menu |
| Super+x | Power menu: `l` lock, `s` suspend, `e` log out, `r` restart, `p` shut down |
| Super+F1 | This list |

### Session
| Keys | Action |
|---|---|
| Super+Escape | Lock |
| Super+Shift+c | Reload Sway |
| Super+Shift+d | Dismiss notifications |

### Windows
| Keys | Action |
|---|---|
| Super+q | Close |
| Super+Shift+q | Force-kill, after a yes/no (unsaved work is lost) |
| Super+f | Fullscreen |
| Super+Shift+f | Tabbed or split |
| Super+Shift+Space | Float or tile |
| Super+p | Pin a floating window to all workspaces |
| Alt+Tab | Next window on this workspace |
| Super+h j k l or arrows | Focus |
| Super+Shift+h j k l or arrows | Move |
| Super+Ctrl+h j k l or arrows | Resize |
| Super+left or right drag | Move or resize with the mouse |

### Tiling
| Keys | Action |
|---|---|
| Super+Alt+h, Super+Alt+v | Split beside or below |
| Super+o | Toggle split direction |
| Super+t, Super+Shift+t | Tabbed, stacking |
| Super+` | Switch between floating and tiled |
| Super+a | Focus parent |
| Super+r | Resize mode (Esc leaves) |
| Super+s | Scratchpad |
| Super+Alt+s | Send to scratchpad |

### Workspaces
Four of them: 1 browsing, 2 communication, 3 gaming, 4 everything else.

| Keys | Action |
|---|---|
| Super+1 to 4 | Go there; press again to go back |
| Super+Shift+1 to 4 | Move a window there |
| Super+scroll | Previous or next |
| Super+Tab | Last workspace |

### Capture
| Keys | Action |
|---|---|
| Print, Super+Shift+s | Screenshot a region |
| Shift+Print, Super+Print | Screenshot the monitor or window |
| Super+Shift+r | Start or stop recording |

Screenshots go to `~/Pictures/Screenshots` and the clipboard, recordings to
`~/Videos/Recordings`.

### Audio and media
| Keys | Action |
|---|---|
| Super+d | Audio device picker |
| Volume and media keys | As labelled |
| Super+Alt+Up, Down, m | Volume up, down, mute |
| Super+Alt+Space, Left, Right | Play or pause, previous, next |

Left-click the Waybar volume indicator to open the picker, middle-click for
the full mixer, or right-click to toggle mute.

### Terminal
| Keys | Action |
|---|---|
| Ctrl+t, Ctrl+w | New tab, close tab |

## Small commands

| Command | Does |
|---|---|
| `upd` | Update repo, AUR and Flatpak packages; asks before removing orphans |
| `ytmp3 URL` | Save audio as MP3, for media you own or may download |
| `appimage add FILE` | Add an AppImage to the launcher (also `list`, `remove`) |

The screen locks after 10 idle minutes and turns off after 11. Fullscreen
windows and Steam or Gamescope games hold this off.

## Wallpapers and credits

The [`wallpapers/`](wallpapers/) folder includes the original set listed in
[CREDITS.md](CREDITS.md) and my desktop collection, with attribution and
private-use notes in [SOURCES.md](wallpapers/SOURCES.md).
The night cityscape in the screenshots is by
[CraftPix.net](https://opengameart.org/content/night-city-pixel-art-background)
(OGA-BY 3.0). Drop your own images into `~/Pictures/Wallpapers` and they show up
in the picker.

The colours borrow from [Rosé Pine](https://rosepinetheme.com),
[Catppuccin](https://catppuccin.com) and [Nord](https://www.nordtheme.com).
The keybindings and `appimage` come from my earlier setup,
[KIRI](https://github.com/ibraking09/kiri).

## License

The configuration and scripts are [MIT](LICENSE). The wallpapers keep their own
licences.
