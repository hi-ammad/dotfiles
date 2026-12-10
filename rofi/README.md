# Rofi

Keyboard-first application, command and window launcher with dedicated clipboard and power menus.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `rofi/.config/rofi/clipboard.rasi` | `~/.config/rofi/clipboard.rasi` |
| `rofi/.config/rofi/colors.rasi` | `~/.config/rofi/colors.rasi` |
| `rofi/.config/rofi/config.rasi` | `~/.config/rofi/config.rasi` |
| `rofi/.config/rofi/powermenu.rasi` | `~/.config/rofi/powermenu.rasi` |
| `rofi/.config/rofi/theme.rasi` | `~/.config/rofi/theme.rasi` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate rofi
stow --target="$HOME" --no-folding rofi
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete rofi
```

## Requirements

Rofi, Maple Mono NF, Kora Tokyo Night, Hyprland and the desktop scripts in [Hyprland](../hypr/README.md). Clipboard mode requires cliphist and wl-clipboard; power actions require Hyprlock/systemd/Hyprland as appropriate.

## Launch and keymaps

| Key / setting | Action / purpose |
| --- | --- |
| Super+D | Application launcher (`rofi -show drun`) |
| Super+R | Command launcher (`rofi -show run`) |
| Super+C | Clipboard picker via Hyprland script |
| Super+Shift+Esc | Power menu via Hyprland script |
| Up / Ctrl+k | Previous result |
| Down / Ctrl+j | Next result |
| Enter | Accept selection |
| Escape | Cancel |

The window mode is available through `rofi -show window` but has no dedicated global mapping in the supplied Hyprland configuration. `config.rasi` enables fuzzy matching, sorting, icons, and names modes Apps, Run and Windows. Application mode reads installed desktop entries; run mode reads commands; window mode uses the compositor/backend's window list. Custom clipboard and power menus get rows from their calling scripts, not a separate Rofi database.

## Appearance

`colors.rasi` defines shared colors. `theme.rasi` uses a centered 480px glass window, Maple Mono NF 13, seven rows and 24px icons. `clipboard.rasi` and `powermenu.rasi` style the separate dmenu workflows. Hyprland's `rofi` layer rule provides blur. Change colors or row count in these Rasi files; reopen Rofi to apply. Use `rofi -show drun` to test; check icon theme and layer rules for missing icons or blur.
