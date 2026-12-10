# Native Neovim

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
sudo pacman -S --needed \
  neovim nodejs git fd ripgrep \
  curl jq unzip tar coreutils \
  findutils wl-clipboard
```

Install Bun separately if it is not already available.

## Installation

Back up your existing Neovim configuration before installing.

```bash
# Run from the Spectral Glass repository root.

stow --target="$HOME" --no-folding --simulate nvim

# Resolve existing configuration conflicts first.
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
| scripts | Dependency installation and health checks |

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
| Escape | Close picker |

### LSP

| Key | Action |
|---|---|
| gd | Go to definition |
| gD | Go to declaration |
| gi | Go to implementation |
| gy | Go to type definition |
| gr | Find references |
| K | Hover documentation |
| Leader + ls | Signature help |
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

Dependencies are installed using:

```bash
bun install --frozen-lockfile --ignore-scripts
```

Biome prefers project-local executables where available.

TypeScript supports a native workspace server and an
isolated legacy language-server fallback.

Other configured language servers use isolated,
editor-managed executables.

The Tree-sitter parser archive is checksum-pinned,
but its upstream URL is mutable. A checksum mismatch
intentionally stops installation.

## Runtime Directories

The configuration follows XDG Base Directory conventions.

| Directory | Purpose |
|---|---|
| ~/.config/nvim | Configuration source |
| ~/.local/share/nvim | Language servers, parsers, and queries |
| ~/.local/state/nvim | Persistent undo, logs, and editor state |
| ~/.cache/nvim | Cached downloads |

Actual paths depend on the XDG environment and NVIM_APPNAME.

## Health Checks

```vim
:checkhealth
:checkhealth native
:checkhealth vim.lsp
:checkhealth vim.treesitter
:checkhealth vim.provider
:checkhealth vim.deprecated
```

## Resource Lifecycle

The native editor uses:

- Shared buffer validation utilities.
- Protected picker initialization and cleanup.
- Debounced asynchronous searches.
- Cancellation of superseded search processes.
- Generation-based stale callback protection.
- Event-driven statusline updates.
- Repository-level Git branch caching.
- Buffer lifecycle cache cleanup.
- Coalesced Netrw icon refreshes.

No third-party Neovim plugins or testing frameworks
are required.

## Regression Tests

From the dotfiles repository root:

```bash
./scripts/check-runtime.sh
```

The native validator runs Neovim in an isolated
XDG environment and executes behavioural tests.

| Test | Responsibility |
| --- | --- |
| Regular buffer detection | File buffer validation |
| Scratch buffer exclusion | Finder correctness |
| Modified buffer protection | Unsaved changes |
| Picker filtering and cleanup | Selection and resource lifecycle |
| Debounce and stale callbacks | Asynchronous search correctness |
| Late callback after closure | Closed resource protection |
| Statusline rendering | Valid statusline output |
| Modified indicator | Buffer modification state |

The test suite does not comprehensively cover actual
language-server attachment, interactive rendering,
large-project search memory usage or Git refresh races.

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
