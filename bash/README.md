# Bash

Interactive shell setup with shared history, fuzzy navigation and a consistent terminal workflow.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `bash/.bash_logout` | `~/.bash_logout` |
| `bash/.bash_profile` | `~/.bash_profile` |
| `bash/.bashrc` | `~/.bashrc` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate bash
stow --target="$HOME" --no-folding bash
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete bash
```

## Requirements

Bash, fzf, zoxide, eza, Starship, Fastfetch and Neovim. NVM and Bun are optional separately installed runtimes. The shell checks for optional integrations before initializing them.

## Startup flow

`.bash_profile` sources `.bashrc`. The latter exports `EDITOR=nvim`, `VISUAL`, `NVM_DIR=~/.nvm` and `BUN_INSTALL=~/.bun`, prepends Bun and local binary directories, then deduplicates PATH while preserving order. Interactive-only code runs after the shell guard. Software flow control is disabled on terminals (`stty -ixon`) so Tmux can use Ctrl+S. NVM and its completion are sourced if present. Starship initializes the prompt, with a simple fallback when unavailable. `.bash_logout` has no active commands.

## Navigation and history

| Input | Behaviour |
| --- | --- |
| Ctrl+R | Synchronize history, then open FZF history search |
| Ctrl+T | FZF default file selector |
| Alt+C | FZF default directory selector |
| `cd query` | Zoxide-ranked directory jump |
| `cdi` | Interactive Zoxide selection |

FZF defaults are supplied by `fzf --bash`; only Ctrl+R is explicitly rebound here. Zoxide uses its own persistent directory database (normally under the XDG data directory), shared across shells. Bash appends new commands to `$HISTFILE` and reloads the file at every prompt and immediately before Ctrl+R. History limits are 10,000 in memory and 20,000 on disk; `ignoredups:ignorespace` suppresses consecutive duplicates and commands beginning with a space. History is not a secure secret store. Commands from other shells appear after they have been written to the shared file. Concurrent sessions can still race; this is not a transactional history database.

## Aliases

| Alias | Expansion (conditional where applicable) |
| --- | --- |
| `grep` | `grep --color=auto` |
| `ls` | `eza --icons=auto --group-directories-first` |
| `lg` | `ls -lah --git` |
| `ld` | `eza -D --icons=auto` |
| `lf` | `eza -f --icons=auto` |
| `lt` | `eza -lh --icons=auto --sort=modified --reverse` |
| `lsize` | `eza -lh --icons=auto --sort=size --reverse` |
| `lext` | `eza -lh --icons=auto --sort=extension` |
| `tree` | `eza -T --icons=auto --level=3 --group-directories-first` |
| `treea` | `tree -a` |
| `treed` | `tree -D` |
| `treep` | `tree --ignore-glob="node_modules\|.git\|dist\|build\|.next\|coverage\|.cache\|.turbo"` |
| `ls` | `ls --color=auto` |
| `l` | `ls` |
| `ll` | `ls -lh` |
| `la` | `ls -a` |
| `lla` | `ls -lah` |

The eza aliases use icons and directory-first listing; GNU ls is the fallback. See [eza](../eza/README.md).

## Fastfetch integration

Normal interactive terminals display Fastfetch on startup, excluding Tmux and sessions with `GHOSTTY_QUICK_TERMINAL` set. The wrapper uses a built-in Arch logo inside Tmux instead of the configured PNG. This affects startup output, not shared history.

## Customize and validate

Edit `.bashrc` to change PATH entries, aliases, history limits or startup integrations. Start a new shell to apply changes cleanly.

```bash
bash -n ~/.bashrc
exec bash
printf '%s\n' "$HISTFILE"
type -a starship fastfetch cd
zoxide query -l
```

If Ctrl+S freezes output, Ctrl+Q resumes it; check `stty -a`. If history is not shared, verify both shells use the same writable HISTFILE. Do not paste raw history into public issues. A new Tmux server may need updated environment variables after changing sessions.
