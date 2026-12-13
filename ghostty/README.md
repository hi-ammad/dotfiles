# Ghostty

Spectral Glass terminal using Tokyo Night colors, Maple Mono and a centered quick terminal.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `ghostty/.config/ghostty/config` | `~/.config/ghostty/config` |
| `ghostty/.config/ghostty/style.css` | `~/.config/ghostty/style.css` |
| `ghostty/.config/ghostty/themes/cyberdream` | `~/.config/ghostty/themes/cyberdream` |
| `ghostty/.config/ghostty/themes/cyberdream-light` | `~/.config/ghostty/themes/cyberdream-light` |
| `ghostty/.config/ghostty/themes/rosepine` | `~/.config/ghostty/themes/rosepine` |
| `ghostty/.config/ghostty/themes/rosepine-custom` | `~/.config/ghostty/themes/rosepine-custom` |
| `ghostty/.config/ghostty/themes/tokyo-night` | `~/.config/ghostty/themes/tokyo-night` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate ghostty
stow --target="$HOME" --no-folding ghostty
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete ghostty
```

## Requirements

Ghostty, Maple Mono NF, a supported GTK/Wayland compositor, Bash (for this repository's shell integration) and optionally Tmux.

## Appearance and behaviour

| Setting | Value |
| --- | --- |
| Theme | `themes/tokyo-night` |
| Background | `#191724` from the active theme |
| Foreground | `#c0caf5` |
| Opacity / blur | 0.75 / enabled |
| Font | Maple Mono NF 14; liga, calt, dlig |
| Cursor | Blinking underline, cell foreground/background colors |
| Window decoration | None |
| Padding | 4 horizontal, 2 vertical, balanced |
| Quick terminal | Center, 40% × 40%, no auto-hide |
| Quick terminal layer / namespace | top / mine-terminal |
| Shaders | Disabled |
| Async I/O backend | epoll |

`style.css` removes GTK window background and gives the quick terminal a square 1px border. Other included palettes are cyberdream, cyberdream-light, rosepine and rosepine-custom; only Tokyo Night is loaded. The shell integration disables cursor overrides. New windows inherit working directory and close confirmation is enabled.

## Keybindings

| Key | Action |
| --- | --- |
| F12 | Toggle fullscreen |
| Ctrl+Shift+B then r | Reload configuration |
| Ctrl+Shift+B then comma | Toggle quick terminal |
| Ctrl+Shift+B then n | New window |
| Mouse selection | Copy to both clipboard selections |

The comment in the config header mentions a different reload shortcut; the explicit prefix mapping above is authoritative. Outside Ghostty, Hyprland provides global comma/n actions via a submap. The regular terminal receives a shell and PTY output; Tmux can multiplex this output without needing another terminal window. Shell history belongs to Bash, not Ghostty.

## Async I/O compatibility

The development workstation exhibited persistent idle I/O pressure
with the previous asynchronous backend. Selecting `async-backend = epoll`
resolved the observed pressure locally.

Changing this setting requires a full application restart.
This is a compatibility workaround, not a universal performance guarantee.

Reference: https://ghostty.org/docs/config/reference#async-backend

## Customize and troubleshoot

Edit `config` to change font size, opacity or the selected `config-file`; edit the palette file for ANSI colors. The compositor's blur and layer rules also affect the quick terminal. Reload with the custom prefix. Inspect effective settings and available bindings locally:

```bash
ghostty +show-config
ghostty +list-keybinds
fc-match 'Maple Mono NF'
```

For a solid quick terminal, inspect GTK CSS, the `mine-terminal` layer rule and compositor blur. Shaders remain intentionally disabled. See [Hyprland](../hypr/README.md) and [Tmux](../tmux/README.md).
