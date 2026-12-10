# Eza

Tokyo Night file listing palette shared with the Bash workflow.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `eza/.config/eza/theme.yml` | `~/.config/eza/theme.yml` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate eza
stow --target="$HOME" --no-folding eza
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete eza
```

## Requirements and usage

Eza, a Nerd Font for icons, Bash for the aliases, and Git repository metadata for Git status. `theme.yml` uses native Eza theme configuration, not a shell wrapper. See [Bash aliases](../bash/README.md#aliases) for the complete listing commands.

```bash
ls
lg
lt
lsize
lext
treep
```

## Color mapping

| Kind | Color |
| --- | --- |
| Normal | `#c0caf5` |
| Directory / TypeScript / Lua / CSS | `#7aa2f7` |
| Symlink / JSX / TSX / video | `#7dcfff` |
| Executable / package.json | `#9ece6a` |
| JavaScript / Python | `#e0af68` |
| JSON / YAML / TOML / images | `#bb9af7` |
| Archives / deleted Git entries | `#f7768e` |
| Ignored / temporary / compiled files | `#565f89` |

`filekinds`, `file_type`, `extensions`, `filenames`, and `git` control categories, overrides and Git-state colors. Eza reads filesystem metadata and Git status; it does not maintain a separate index. No keymaps are defined. Edit the YAML and rerun `eza`; check `type ls` if aliases do not take effect. Nerd Font glyphs and terminal truecolor determine appearance.
