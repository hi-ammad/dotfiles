# Qt6ct

Tokyo Night custom palette for Qt6 apps using the qt6ct platform theme.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `qt6ct/.config/qt6ct/colors/tokyonight.conf` | `~/.config/qt6ct/colors/tokyonight.conf` |
| `qt6ct/.config/qt6ct/qt6ct.conf` | `~/.config/qt6ct/qt6ct.conf` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate qt6ct
stow --target="$HOME" --no-folding qt6ct
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete qt6ct
```

## Requirements and settings

Qt6ct, Qt6 Wayland support, Kora Tokyo Night and the configured fonts. Hyprland sets `QT_QPA_PLATFORM=wayland;xcb`, `QT_QPA_PLATFORMTHEME=qt6ct` and disables Qt Wayland window decorations.

`qt6ct.conf` enables a custom palette at `$HOME/.config/qt6ct/colors/tokyonight.conf`, Fusion style, standard dialogs, Kora Tokyo Night icons, SF Compact Text 11 general and Maple Mono NF 12 fixed font. Single-click activation, dialog icons, menu icons, shortcuts in context menus and raster widgets are enabled. `colors/tokyonight.conf` supplies palette colors. The path is portable across usernames; there is no need to rewrite it to an absolute user path. This assumes the default `~/.config` location.

## Verify and customize

```bash
printf '%s\n' "$QT_QPA_PLATFORMTHEME"
qt6ct
```

Inspect the color scheme selection and a newly launched Qt6 application. File availability was verified, but rendering after the path change was not independently tested. Save through the GUI only if you intend to change the linked repository configuration. No custom keymaps. Restart Qt applications after editing. Qt5 or applications selecting a different platform theme are outside this package's scope.
