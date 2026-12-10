# Tmux

Native terminal multiplexer with a Tokyo Night statusline, Vim-style navigation and Wayland clipboard support.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `tmux/.config/tmux/theme.conf` | `~/.config/tmux/theme.conf` |
| `tmux/.config/tmux/tmux.conf` | `~/.config/tmux/tmux.conf` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate tmux
stow --target="$HOME" --no-folding tmux
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete tmux
```

## Requirements and workflow

Tmux, Bash, Ghostty (RGB terminal feature configured for `xterm-ghostty`), Git, sed, wl-clipboard and a Nerd Font. Start a session with `tmux new -s work`, detach with prefix+d and resume using `tmux attach -t work`. No plugin manager is configured. `.bashrc` disables software flow control for Ctrl+S.

## Keybindings

Prefix is **Ctrl+S**. Press prefix, release, then press the listed key. Uppercase keys differ from lowercase. Default Tmux bindings not overridden may still exist; use `tmux list-keys` to inspect them.

### Sessions and windows

| Key / setting | Action / purpose |
| --- | --- |
| S / R | Create / rename session |
| ( / ) | Previous / next session |
| L | Last-used session |
| d | Detach |
| X | Kill session with confirmation |
| s | Session picker |
| c / C | New / named window in current directory |
| n / p | Next / previous window |
| N / P | Swap window with next / previous |
| , | Rename window |
| & | Kill window with confirmation |
| Tab | Last-used window |
| w | Window picker |
| f | Find window by name |

### Panes and layouts

| Key / setting | Action / purpose |
| --- | --- |
| v or % | Side-by-side split |
| - or " | Top/bottom split |
| h/j/k/l | Focus left/down/up/right |
| o / ; | Next / last pane |
| q | Display pane indexes |
| z | Zoom pane |
| { / } | Swap pane up/down |
| Alt+r | Rotate panes |
| ! | Break pane into own window |
| x | Kill pane with confirmation |
| Alt+1 | Even horizontal |
| Alt+2 | Even vertical |
| Alt+3 | Main horizontal |
| Alt+4 | Main vertical |
| Alt+5 | Tiled |
| Space | Next layout |

### Clipboard, pickers and maintenance

| Key / setting | Action / purpose |
| --- | --- |
| [ | Enter copy mode |
| ] | Paste Tmux buffer |
| Alt+p | Read and paste Wayland clipboard |
| b | Buffer picker |
| Alt+c | Client picker |
| r | Reload config |
| Ctrl+s | Send prefix through to application |

### Without prefix

Ctrl+h/j/k/l selects an adjacent Tmux pane unless the current command matches nvim/vim/vi/view; in that case the key is forwarded to the editor. The supplied Neovim configuration first tries its own split, then Tmux. This is not guaranteed for every other Vim configuration.

### Copy mode (vi)

| Key / setting | Action / purpose |
| --- | --- |
| v / V | Start character / line selection |
| Ctrl+v | Toggle rectangle |
| Ctrl+c | Clear selection |
| y / Enter | Copy via copy-command and exit |
| Escape / q | Cancel |
| Mouse drag release | Copy and exit |

## Configuration and data sources

`tmux.conf` sets RGB, extended keys, zero escape time, 500ms repeat time, focus events, 1-based window/pane indexes, automatic window renumbering, 50,000 lines of scrollback, mouse and automatic window naming. Main pane dimensions are 60%. `theme.conf` defines the palette, bottom bar, pane borders, menus, picker and popup colors. The bar refreshes every 3s; session/window/pane/mode data comes from Tmux format variables, current directory from `pane_current_path`, branch from `git -C <path> branch --show-current`, clock from local time. Clipboard buffers are limited to 50, and Wayland integration uses `wl-copy` and `wl-paste`. Tmux updates WAYLAND_DISPLAY and HYPRLAND_INSTANCE_SIGNATURE in session environment; existing shells may still hold stale values. Terminal graphics passthrough is enabled.

## Reload and troubleshoot

```bash
tmux source-file ~/.config/tmux/tmux.conf
tmux show-options -g prefix
tmux list-keys
tmux show-environment WAYLAND_DISPLAY
```

If clipboard operations fail, verify a running Wayland session and `wl-copy`/`wl-paste`. If icons render as boxes, check terminal font and `tmux-256color` terminfo. Detaching leaves the session running; killing a server terminates all its sessions and is not necessary for routine reloads.
