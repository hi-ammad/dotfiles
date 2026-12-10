# Native Neovim

[Back to dotfiles](../README.md)

A minimal, modular, pluginless Neovim configuration built with native Neovim APIs.

Designed for JavaScript, TypeScript, React, Next.js, Node.js, and Bun development without relying on a plugin manager or third-party Neovim plugins.

## Philosophy

- Native APIs over external editor plugins.
- Explicit configuration over unnecessary abstractions.
- Readable and maintainable Lua.
- Asynchronous execution where appropriate.
- Reproducible dependency installation.
- Separation of configuration, data, state, and cache.
- Performance optimization guided by measurement.

## Features

- Native LSP configuration and completion.
- Native LSP snippet support.
- Tree-sitter syntax highlighting.
- Asynchronous file finder using fd.
- Asynchronous live grep using ripgrep.
- Custom floating picker with search highlighting.
- Quickfix integration for live grep results.
- Netrw-based file explorer.
- Biome formatting and linting.
- Custom colorscheme.
- Event-driven statusline.
- Cached Git branch information.
- Native diagnostics and location lists.
- Persistent undo.
- TypeScript compiler integration.
- Reproducible dependency bootstrap.

## Requirements

- Neovim 0.12 or newer.
- Linux x86_64 for the configured parser binaries.
- Node.js.
- Bun.
- Git.
- fd.
- ripgrep.
- curl.
- jq.
- unzip.
- tar.
- GNU coreutils and findutils.
- wl-clipboard for Wayland clipboard integration.

### Arch Linux

```bash
sudo pacman -Syu --needed \
  neovim nodejs git fd ripgrep \
  curl jq unzip tar coreutils \
  findutils wl-clipboard
```

Install Bun separately if it is not already available.

## Installation

Back up your existing Neovim configuration before installing.

```bash
stow --target="$HOME" --no-folding --simulate nvim
stow --target="$HOME" --no-folding nvim
bash ~/.config/nvim/bootstrap.sh
nvim
```

The bootstrap script installs editor-managed language servers, formatting tools, Tree-sitter parsers, and queries.

System dependencies must be installed separately.

## Architecture

```text
nvim/
├── after/
│   └── ftplugin/
├── colors/
│   └── native.lua
├── compiler/
│   └── native_tsc.lua
├── lsp/
├── lua/
│   ├── core/
│   └── utils/
├── packages/
│   ├── package.json
│   ├── bun.lock
│   └── binaries.json
├── scripts/
│   ├── install-tools.sh
│   └── install-parsers.sh
├── bootstrap.sh
├── init.lua
└── README.md
```

| Directory | Responsibility |
|---|---|
| core | Editor options, mappings, commands, and feature modules |
| utils | Shared path, buffer, and window utilities |
| lsp | Language server configurations |
| colors | Native colorscheme |
| compiler | Compiler and errorformat configuration |
| after | Filetype-specific configuration |
| packages | Dependency manifests and lockfiles |
| scripts | Dependency installation |

## Language Servers

| Server | Languages |
|---|---|
| TypeScript | JavaScript, TypeScript, JSX, TSX |
| HTML | HTML |
| CSS | CSS, SCSS, Less |
| JSON | JSON, JSONC |
| Tailwind CSS | Tailwind CSS |
| Bash | Shell scripts |
| YAML | YAML |
| Emmet | HTML and stylesheet abbreviations |
| Docker | Dockerfile |
| Biome | Supported JavaScript, TypeScript, JSON, and CSS workflows |

Language servers are activated according to filetypes and project configuration.

## Keymaps

The leader key is Space.

### General

| Key | Action |
|---|---|
| Leader + w | Save file |
| Leader + q | Quit window |
| Leader + Q | Quit Neovim |
| Escape | Clear search highlighting |
| Ctrl + a | Select entire buffer |
| Ctrl + d | Scroll down and center |
| Ctrl + u | Scroll up and center |

### Windows

| Key | Action |
|---|---|
| Ctrl + h | Focus left window |
| Ctrl + j | Focus lower window |
| Ctrl + k | Focus upper window |
| Ctrl + l | Focus right window |

These directional mappings first navigate Neovim splits, then adjacent Tmux panes when available. Floating windows are not traversed by this helper.
| Leader + sv | Vertical split |
| Leader + sh | Horizontal split |
| Leader + se | Equalize windows |
| Leader + sx | Close split |
| Leader + rk | Increase window height |
| Leader + rj | Decrease window height |
| Leader + rh | Decrease window width |
| Leader + rl | Increase window width |

### Buffers and Tabs

| Key | Action |
|---|---|
| Shift + l | Next buffer |
| Shift + h | Previous buffer |
| Leader + bd | Delete buffer |
| Leader + tn | New tab |
| Leader + tx | Close tab |
| Leader + tl | Next tab |
| Leader + th | Previous tab |

### Navigation

| Key | Action |
|---|---|
| Leader + e | Toggle file explorer |
| Leader + ff | Find files |
| Leader + fg | Live grep |
| Leader + fb | Find buffers |
| Leader + fh | Find help |

### Picker

| Key | Action |
|---|---|
| Ctrl + n | Next result |
| Ctrl + p | Previous result |
| Enter | Open selected result |
| Ctrl + q | Export supported search results to Quickfix |
| Escape / Ctrl + c | Close picker |
| Up / Down | Previous / next result |

### LSP

| Key | Action |
|---|---|
| gd | Go to definition |
| gD | Go to declaration |
| gi | Go to implementation |
| gy | Go to type definition |
| gr | Find references |
| K | Hover documentation |
| Leader + ls | Signature help (normal/insert mode) |
| Leader + rn | Rename symbol |
| Leader + ca | Code actions |
| Leader + ds | Document symbols |
| Leader + ws | Workspace symbols |
| Leader + ih | Toggle inlay hints |
| Leader + cd | Show diagnostics |
| Leader + dl | Diagnostic location list |
| ]d | Next diagnostic |
| [d | Previous diagnostic |

### Completion

| Key | Action |
|---|---|
| Ctrl + n | Next completion |
| Ctrl + p | Previous completion |
| Ctrl + y | Accept completion |
| Ctrl + e | Cancel completion |
| Tab | Next completion or snippet placeholder |
| Shift + Tab | Previous completion or snippet placeholder |

### Formatting and Linting

| Key | Action |
|---|---|
| Leader + cf | Format buffer |
| Leader + uf | Toggle automatic formatting |
| Leader + cl | Apply available Biome fixes |
| Leader + co | Organize imports |

### Quickfix and Location Lists

| Key | Action |
|---|---|
| Leader + xq | Toggle Quickfix |
| Leader + xl | Toggle location list |
| Leader + xd | Buffer diagnostics |
| Leader + xw | Workspace-wide known diagnostics |
| Leader + xe | Error diagnostics |
| ]q | Next Quickfix entry |
| [q | Previous Quickfix entry |
| ]l | Next location list entry |
| [l | Previous location list entry |

### Editing and utility buffers

| Mode | Key | Action |
| --- | --- | --- |
| Normal | n / N | Next / previous search match, centered |
| Visual | `<` / `>` | Indent left / right and retain selection |
| Visual | J / K | Move selected lines down / up |
| Visual | Leader + p | Paste without replacing register |
| Normal / visual | Leader + d | Delete without yanking |
| Terminal | Escape twice | Exit terminal input mode |
| Netrw | q | Close explorer |
| Netrw | Ctrl + r | Refresh explorer |
| Netrw | Ctrl + l | Navigate right |
| Help, man, quickfix, health, lspinfo | q | Close utility window |

The global leader and local leader are Space. Native completion defaults and explicitly configured mappings are distinguished: Tab and Shift+Tab are customized; Ctrl+n/p/y/e are native completion controls. LSP mappings apply after server attachment; support for individual actions depends on the server.

## Data flow and implementation

| Module | Responsibility / data source |
| --- | --- |
| `core/options.lua` | Global options, 2-space indentation, smart-case search, global statusline, persistent undo, swap disabled, writebackup enabled |
| `core/autocmds.lua` | Yank highlight, restore cursor mark, checktime, utility/terminal buffers, comment continuation disabled |
| `core/finder.lua` | `fd` NUL-delimited file results; `rg --json` literal case-insensitive live grep; buffer API; help tags |
| `core/picker.lua` | Native fuzzy matching and floating buffers, 120ms debounce, 1000-result cap, quickfix export when supported |
| `core/netrw.lua` | Native explorer with file icons via extmarks, 25% width |
| `core/icons.lua` | Nerd Font icon and color mappings by file name/extension |
| `core/quickfix.lua` | Quickfix/location lists from compiler, grep and diagnostic APIs |
| `core/completion.lua` | Native autocomplete with omnifunc, buffer/window sources and snippet jumps |
| `core/lsp.lua` | Server registration, attach-time mappings and diagnostics |
| `core/format.lua` | Biome-only synchronous formatting on save (3s timeout), per-buffer toggle |
| `core/lint.lua` | Biome fix-all and organize-import code actions |
| `core/statusline.lua` | Native mode, buffer, diagnostics, LSP and cursor state; async cached Git branch |
| `core/treesitter.lua` | Filetype mapping, parser loading, highlight query validation |
| `core/tmux.lua` | Split-first navigation with Tmux fallback |
| `utils/path.lua` | XDG paths and project-first executable lookup bounded by Git root |
| `utils/buffer.lua`, `utils/window.lua` | Buffer/window helpers |
| `compiler/native_tsc.lua` | `bun run tsc --noEmit --pretty false` and TypeScript errorformat |

Search starts at Neovim's current working directory, excludes `.git`, `node_modules`, `.next`, `dist`, `build`, and `coverage`, and includes hidden files subject to tool ignore rules. Live grep caps results at 1000, cancels stale processes, and exports matches with file, line and column. The picker is centered (30% width, 40% height), not left aligned. The netrw sidebar is separate. The statusline caches Git branch by repository and refreshes on editor events; it is not a live Git diff monitor.

TypeScript selects a project-local TypeScript 7+ compiler exposing `--lsp --stdio` when detected; otherwise it uses the installed isolated typescript-language-server and fallback TypeScript 6.0.3. Server enablement still checks for the isolated server executable. Biome prefers project-local executables and attaches only with `biome.json` or `biome.jsonc`; formatting and lint actions require an attached capable Biome client. `:make` uses the configured TypeScript compiler for TS/TSX buffers and the project must support the command.

## Commands

| Command | Action |
|---|---|
| Config | Open configuration entry point |
| Paths | Display configuration and runtime paths |
| CopyPath | Copy current file path |
| TrimWhitespace | Remove trailing whitespace |
| Term | Open a terminal split |
| LintFix | Apply available Biome fixes |

## Dependency Management

Language server versions are pinned in `packages/package.json`.

Transitive dependencies are recorded in `packages/bun.lock`.

Tree-sitter parser archives are verified using SHA-256 checksums. Queries are retrieved from a pinned Git commit.

To reinstall managed dependencies:

```bash
cd ~/.config/nvim
bash bootstrap.sh
```

Dependency updates are intentional rather than automatic.

## Managed versions

| Tool | Pinned version |
| --- | --- |
| @biomejs/biome | 2.6.10 |
| @olrtg/emmet-language-server | 2.8.0 |
| @tailwindcss/language-server | 0.16.0 |
| bash-language-server | 5.8.1 |
| dockerfile-language-server-nodejs | 0.15.0 |
| typescript | 6.0.3 |
| typescript-language-server | 6.1.0 |
| vscode-langservers-extracted | 4.10.0 |
| yaml-language-server | 2.0.0 |


The parser manifest names a Linux x86_64 archive with an expected SHA-256 and a pinned query repository commit. Bootstrap is explicit; no package manager installs these at editor startup. Run `bash ~/.config/nvim/scripts/check.sh` for the supplied checks. Inspect downloaded dependencies and upstream licenses before installation.

## Runtime Directories

The configuration follows XDG Base Directory conventions.

| Directory | Purpose |
|---|---|
| ~/.config/nvim | Configuration source |
| ~/.local/share/nvim | Language servers, parsers, and queries |
| ~/.local/state/nvim | Persistent undo, logs, and editor state |
| ~/.cache/nvim | Cached downloads |

Actual paths depend on the XDG environment and NVIM_APPNAME.

Tools are under `stdpath("data")/tools`, binaries under `bin` and `tools/node_modules/.bin`, parser files under `parser`, queries under `queries`. Persistent undo is under `stdpath("state")/undo`; swap and backup directories exist even though normal swap and persistent backup are disabled. `writebackup` is enabled. `:Paths` prints the effective values.

Restart Neovim to reload the full configuration. To remove only managed links, run `stow --target="$HOME" --no-folding --delete nvim` from the dotfiles root; runtime data is not removed. The existing nested README remains a separate file in the config tree.

## Health Checks

```vim
:checkhealth
:checkhealth vim.lsp
:checkhealth vim.treesitter
:checkhealth vim.provider
:checkhealth vim.deprecated
```

## Performance

Startup profiling:

```bash
nvim --startuptime /tmp/nvim-startup.log
```

Headless startup benchmark:

```bash
hyperfine --warmup 5 --runs 30 \
  'nvim --clean --headless -i NONE +qa' \
  'nvim --headless -i NONE +qa'
```

Hyperfine is an optional benchmarking utility.

No fixed startup time or memory consumption is guaranteed. Performance depends on hardware, projects, language servers, and runtime versions.

## Troubleshooting

Start with a clean Neovim environment:

```bash
nvim --clean
```

Inspect startup messages:

```vim
:messages
```

Inspect active language servers:

```vim
:lua vim.print(vim.lsp.get_clients({ bufnr = 0 }))
```

Inspect highlighting and syntax trees:

```vim
:Inspect
:InspectTree
```

## Design Boundaries

This configuration intentionally avoids:

- Plugin managers.
- Third-party Neovim plugins.
- Custom session management.
- Dedicated Git integration plugins.
- Automatic dependency updates.
- Custom snippet engines.

External language servers, command-line tools, and Tree-sitter artifacts remain necessary dependencies.

## References

- [Neovim Documentation](https://neovim.io/doc/user/)
- [Neovim Source Code](https://github.com/neovim/neovim)
- [LuaJIT](https://luajit.org/)
- [Tree-sitter](https://tree-sitter.github.io/tree-sitter/)
- [Biome](https://biomejs.dev/)
- [Bun](https://bun.sh/)

## Author

Syed Ammad Hussain

- [GitHub](https://github.com/hi-ammad)
- [Website](https://ammad.dev)
- [LinkedIn](https://linkedin.com/in/hi-ammad)
