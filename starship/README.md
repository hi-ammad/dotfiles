# Starship

Spectral Pure: a minimal, single-line Tokyo Night prompt with directory icons, Git provider icons, branch information and context-sensitive runtime modules.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `starship/.config/starship.toml` | `~/.config/starship.toml` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate starship
stow --target="$HOME" --no-folding starship
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete starship
```

## Requirements

Starship, Bash, Git and a Nerd Font. Language runtime modules only render when detected and available. The installer preserves an existing manually installed Starship binary; it does not migrate it.

## Prompt layout and sources

| Module | Data source / configuration |
| --- | --- |
| Directory | Shell working directory; named folder substitutions for Documents, Downloads, Music, Pictures, Developer and Others |
| Custom Git remote | `git config --get remote.origin.url`; classifies GitHub, GitLab, Bitbucket, generic Git or fallback; no remote fetch requested |
| Git branch, state, status | Local repository state |
| Character | Previous command exit status; configured Vim-mode variants when shell mode information is available |
| Right prompt | Disabled |
| Runtime modules | Node.js, Bun, Deno, C, Rust, Go, PHP, Java, Kotlin, Haskell, Python; project detection and runtime versions |
| Docker | Active context where detected |
| Package / duration | Project metadata and command timing |

OS, time and line break are disabled. `add_newline=false` and `scan_timeout=30` (milliseconds). The latter is a scan timeout, not a measured startup cost. Go explicitly detects `go.mod`. Deep directory paths use native fish-style abbreviation with two trailing directory components. The prompt uses flat styling without filled Git badges. Palette entries cover background, surface, foreground, muted and accent colors. No Starship keymaps are configured; shell input bindings belong to Bash/FZF.

## Customize / troubleshoot

Edit `format`, `right_format`, module tables or `[palettes.tokyonight]` in `~/.config/starship.toml`. To inspect prompt cost or binary ownership:

```bash
starship explain
starship timings
type -a starship
```

Open a new shell if the prompt does not refresh. A missing language version may mean the module's detection criteria are not met. Do not install a second copy merely to change the theme. See [Bash](../bash/README.md).
