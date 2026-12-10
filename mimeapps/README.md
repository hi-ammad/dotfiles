# MIME associations

User-level default applications for browser links, PNG files and directories.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `mimeapps/.config/mimeapps.list` | `~/.config/mimeapps.list` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate mimeapps
stow --target="$HOME" --no-folding mimeapps
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete mimeapps
```

## Requirements and mappings

LibreWolf, Loupe and Nautilus must provide their corresponding `.desktop` entries. The configuration additionally references a Claude CLI URL handler, which is not installed by this repository and is optional. Remove the mapping locally if unused.

| File type / protocol | Desktop entry |
| --- | --- |
| HTML, XHTML, related HTML extensions | `librewolf.desktop` |
| HTTP, HTTPS, about, unknown, chrome | `librewolf.desktop` |
| PNG | `org.gnome.Loupe.desktop` |
| Directory | `org.gnome.Nautilus.desktop` |
| claude-cli scheme | `claude-code-url-handler.desktop` |

`[Default Applications]` selects defaults; `[Added Associations]` registers the listed browser/PNG associations. XDG-aware applications resolve these associations against installed desktop entries; no keybindings are defined. This file can affect GNOME as well as Hyprland.

## Verify / customize

```bash
xdg-mime query default text/html
xdg-mime query default image/png
xdg-mime query default inode/directory
xdg-settings get default-web-browser
```

Edit the linked `mimeapps.list` or use the desktop's default-app tool (which may change the repository-managed file). Keep a backup of previous associations, and use installed desktop entry names rather than executable names. Changes generally apply on subsequent opens.
