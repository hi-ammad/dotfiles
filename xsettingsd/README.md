# Xsettingsd

XSettings appearance defaults for applications using the X11/XWayland settings protocol.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `xsettingsd/.config/xsettingsd/xsettingsd.conf` | `~/.config/xsettingsd/xsettingsd.conf` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate xsettingsd
stow --target="$HOME" --no-folding xsettingsd
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete xsettingsd
```

## Requirements and settings

Xsettingsd (if using this configuration), installed Tokyo Night GTK, Kora Tokyo Night and Bibata cursor. This file sets `Net/ThemeName`, `Net/IconThemeName`, `Gtk/CursorThemeName`, freedesktop sound theme, event sounds on, input-feedback sounds off, antialiasing/hinting on, hintslight and RGB subpixel order. It does not define keybindings. XSettings values are served by the daemon to compatible X11 clients, not a universal Wayland theme service.

No xsettingsd launch is present in the supplied Hyprland autostart and the root manifest does not explicitly list xsettingsd. If desired, verify the installed package and avoid starting a second XSettings manager where GNOME already provides one. Restart the relevant daemon/applications after edits. Inspect `pgrep -a xsettingsd`; a linked config alone does not prove the service is active. See [GTK](../gtk/README.md).
