# Hyprland

Modular Lua-based Wayland compositor setup with scrolling columns, five persistent workspaces and integrated desktop utilities.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `hypr/.config/hypr/gtk/gtk-3.0/settings.ini` | `~/.config/hypr/gtk/gtk-3.0/settings.ini` |
| `hypr/.config/hypr/gtk/gtk-4.0/gtk.css` | `~/.config/hypr/gtk/gtk-4.0/gtk.css` |
| `hypr/.config/hypr/hyprland.lua` | `~/.config/hypr/hyprland.lua` |
| `hypr/.config/hypr/hyprpaper.conf` | `~/.config/hypr/hyprpaper.conf` |
| `hypr/.config/hypr/lua/autostart.lua` | `~/.config/hypr/lua/autostart.lua` |
| `hypr/.config/hypr/lua/decoration.lua` | `~/.config/hypr/lua/decoration.lua` |
| `hypr/.config/hypr/lua/env.lua` | `~/.config/hypr/lua/env.lua` |
| `hypr/.config/hypr/lua/keymap.lua` | `~/.config/hypr/lua/keymap.lua` |
| `hypr/.config/hypr/lua/layout.lua` | `~/.config/hypr/lua/layout.lua` |
| `hypr/.config/hypr/lua/monitor.lua` | `~/.config/hypr/lua/monitor.lua` |
| `hypr/.config/hypr/lua/option.lua` | `~/.config/hypr/lua/option.lua` |
| `hypr/.config/hypr/lua/rule.lua` | `~/.config/hypr/lua/rule.lua` |
| `hypr/.config/hypr/lua/workspace.lua` | `~/.config/hypr/lua/workspace.lua` |
| `hypr/.config/hypr/scripts/clipboard.sh` | `~/.config/hypr/scripts/clipboard.sh` |
| `hypr/.config/hypr/scripts/powermenu.sh` | `~/.config/hypr/scripts/powermenu.sh` |
| `hypr/.config/hypr/scripts/screenshot.sh` | `~/.config/hypr/scripts/screenshot.sh` |
| `hypr/.config/hypr/hyprlock.conf` | `~/.config/hypr/hyprlock.conf` (contents not reviewed) |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate hypr
stow --target="$HOME" --no-folding hypr
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete hypr
```

## Dependencies and startup

Hyprland with Lua configuration support, Hyprpaper, Hyprlock, Waybar, SwayNC, hyprpolkitagent, Rofi, Ghostty, LibreWolf, cliphist, wl-clipboard, grim, slurp, jq, libnotify, ddcutil and WirePlumber. The GTK and Qt themes, fonts and Bibata cursor are described in their respective package guides. LibreWolf is installed separately.

`hyprland.lua` loads the Lua modules. `env.lua` sets GTK/Qt backends, Qt6ct and cursor variables. `decoration.lua` controls square corners, opacity, blur (size 8, 3 passes), shadow and dimming. `option.lua` controls 2px inner gaps, 1px outer gaps, 1px borders, US layout, Caps Lock as Ctrl, flat pointer acceleration and key repeat. `layout.lua` sets scrolling, rightward direction, default column width 67%, wrap focus, and explicit widths 33.3/50/66.7/100%. `monitor.lua` selects preferred mode, automatic position and scale 1. `workspace.lua` marks 1–5 persistent. `rule.lua` blurs Waybar, Ghostty quick terminal, Rofi and SwayNC layers; LibreWolf receives active/inactive/fullscreen opacity 0.85/0.90/1.0. `autostart.lua` starts Hyprpaper, Waybar, SwayNC via systemd, text/image clipboard watchers, and the polkit agent; sets Bibata-Modern-Ice size 24. The nested GTK files specify Maple Mono; no separate consumer is shown in the supplied loader.

## Keybindings

Super is the Windows key. Slash-separated keys below are alternatives, not simultaneous chords.

| Key / setting | Action / purpose |
| --- | --- |
| Super + Enter | Ghostty |
| Super + B | LibreWolf |
| Super + Q | Close active window |
| Super + 1–5 | Focus numbered workspace |
| Super + Shift + 1–5 | Move window to numbered workspace |
| Super + N / P | Next / previous workspace |
| Super + Shift + N / P | Move window next / previous and follow |
| Super + H/J/K/L | Focus left/down/up/right |
| Super + Shift + H/L | Swap column left/right |
| Super + Shift + J/K | Move window down/up |
| Super + Ctrl + H/L | Previous/next width preset |
| Super + Alt + Shift + H/J/K/L | Set width 33.3/50/66.7/100% |
| Super + T | Set column width to 100% |
| Super + Z | Center column |
| Super + Shift + T | Promote window to its own column |
| Super + comma / period | Scroll tape left/right |
| Super + F | Toggle fullscreen |
| Super + V | Toggle floating |
| Super + S | Toggle scratchpad |
| Super + Shift + S | Move window to scratchpad |
| Super + D / R | Rofi apps / commands |
| Super + Shift + D | Toggle notification center |
| Super + Shift + M | Toggle DND |
| Super + C | Clipboard history |
| Super + Alt + S / F / W | Region / full / active-window screenshot |
| Super + Shift + Escape | Power menu |
| Super + F7 / F8 | DDC brightness decrease/increase by 5 |
| Super + Alt + J / K | Volume decrease/increase 5% (repeatable) |
| Super + Alt + M | Toggle mute |
| Ctrl + Shift + B, comma | Global quick terminal |
| Ctrl + Shift + B, N | Global new Ghostty window |
| Escape (in submap) | Reset submap; any unmatched key also resets |

The Ghostty submap does not activate when the active window class is `com.mitchellh.ghostty`; Ghostty handles its own prefix there. See [Ghostty](../ghostty/README.md).

## Scripts, data and outputs

| Script | Input | Output |
| --- | --- | --- |
| `clipboard.sh` | `cliphist list` via Rofi | Decoded item sent to `wl-copy` |
| `screenshot.sh region` | Slurp geometry | PNG file and Wayland clipboard |
| `screenshot.sh full` | Grim output | PNG file and Wayland clipboard |
| `screenshot.sh window` | `hyprctl activewindow -j` parsed with jq | PNG of active-window geometry |
| `powermenu.sh` | Rofi selection | Lock, suspend, logout, restart or shutdown |

Screenshots are saved in `~/Pictures/Screenshots/` with timestamped names and a restrictive umask; a notification is emitted when available. Clipboard history contains copied text/images, potentially private. Power menu confirms logout, restart and shutdown; lock avoids a duplicate Hyprlock process. The logout dispatcher is version-sensitive and has not been tested in this documentation pass. Hyprlock settings were intentionally not extracted; inspect them locally rather than publishing secrets.

## Customize / validate

Change keymaps in `lua/keymap.lua`, column widths in `lua/layout.lua`, monitor preferences in `lua/monitor.lua`, and window classes in `lua/rule.lua`. DDC brightness requires a compatible external monitor and device permissions; it is not laptop backlight support. Hyprpaper uses the wallpaper asset described in [wallpapers](../wallpapers/README.md).

```bash
hyprctl reload
hyprctl configerrors
hyprctl monitors
hyprctl binds
systemctl --user status swaync.service hyprpolkitagent.service
```

If a layer is not blurred, check its namespace, opacity and matching rule. A GPU display synchronization issue was observed on the development system and investigation deferred; the configuration is not a verified workaround.
