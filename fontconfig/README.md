# Fontconfig

Common font-family preferences for applications using Fontconfig.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `fontconfig/.config/fontconfig/fonts.conf` | `~/.config/fontconfig/fonts.conf` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate fontconfig
stow --target="$HOME" --no-folding fontconfig
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete fontconfig
```

## Requirements

Fontconfig, Maple Mono NF, SF Compact, New York Small, Noto Sans, Noto Serif, Noto Sans Mono and Noto Color Emoji. The Apple fonts are external and subject to their own licenses; do not redistribute them with the repository.

## Font resolution

| Generic family | Preferred families |
| --- | --- |
| sans-serif | SF Compact → Noto Sans |
| system-ui | SF Compact → Noto Sans |
| serif | New York Small → Noto Serif |
| monospace | Maple Mono NF → Noto Sans Mono |
| emoji | Noto Color Emoji |

Strong aliases in `fonts.conf` express preferences, not a guarantee that every toolkit or application will use them. Applications specifying an explicit font can override these defaults. Fontconfig discovers installed fonts and maintains its own cache. No keymaps exist.

## Verify and refresh

```bash
fc-match sans-serif
fc-match serif
fc-match monospace
fc-match emoji
fc-cache -f
```

Restart affected applications after changing font settings. If a family resolves differently, verify the font is installed with `fc-list` and check the exact family spelling.
