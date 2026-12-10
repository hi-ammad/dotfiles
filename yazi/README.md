# Yazi

Keyboard-driven terminal file manager with Tokyo Night styling and development, media and archive actions.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `yazi/.config/yazi/keymap.toml` | `~/.config/yazi/keymap.toml` |
| `yazi/.config/yazi/theme.toml` | `~/.config/yazi/theme.toml` |
| `yazi/.config/yazi/yazi.toml` | `~/.config/yazi/yazi.toml` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate yazi
stow --target="$HOME" --no-folding yazi
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete yazi
```

## Requirements

Yazi, a Nerd Font, Neovim, Ghostty, Git, and the configured shell. VLC, zip and 7zip are optional packages required only for their associated actions. Preview capabilities depend on installed Yazi helpers and terminal support; they are not fully provisioned by this package.

## Custom keymaps

| Key / setting | Action / purpose |
| --- | --- |
| Ctrl+e | Open Neovim in current directory (blocking) |
| Ctrl+t | Open Ghostty here (orphan process) |
| e then f | Edit selected files with Neovim |
| g then r | Resolve Git root using `git rev-parse --show-toplevel`, emit cd through `ya` |
| m then p | Play selected items with VLC, no playlist enqueue |
| m then a | Add selected items to VLC playlist |
| c then z | Interactive ZIP compression (`zip -r .zip %s`) |
| c then 7 | Interactive 7z compression (`7z a .7z %s`) |
| ! | Open `$SHELL` in a blocking shell action |

Sequential keys are not simultaneous. The archive actions open editable commands with configured cursor positions; enter a proper archive name and inspect the command before running. Native Yazi mappings remain available where not overridden; consult its built-in help for version-specific defaults.

## Configuration and sources

`yazi.toml`: three panes with ratio 1:2:3, natural case-insensitive sort, directories first, hidden files and symlink targets shown, no line mode, scrolloff 5. Preview no wrap, 2-space tabs, max 1200×1600, triangle image filter, 85 quality, no image delay. Reads filesystem entries, file metadata and MIME types. Text and JSON open in Neovim; video/audio use play or enqueue VLC openers. Remaining MIME rules are native defaults. `keymap.toml` prepends mappings to native keymaps; `theme.toml` defines panes, input, status, modes, confirmation and icons by filenames/extensions/MIME. Icons are Nerd Font glyphs, not Kora SVG files.

## Customize / troubleshoot

Change opener commands, pane ratios or preview options in `yazi.toml`, key sequences in `keymap.toml`, palette and icons in `theme.toml`. Restart Yazi to apply.

```bash
yazi --version
command -v nvim ghostty git vlc zip 7z
```

If an opener is missing, install its optional dependency or adjust the command. If the Git root shortcut fails outside a repository, that is expected. Check font support if icons are missing. This package does not install or delete files selected by the user until an action is explicitly invoked.
