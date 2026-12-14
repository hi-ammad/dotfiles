# Spectral Glass

A minimal, keyboard-driven Arch Linux environment built around Hyprland, Tokyo Night and native tooling. Designed for consistency, simplicity and maintainability.

## Philosophy

- Keep configuration simple and explicit.
- Prefer native features over unnecessary plugins.
- Avoid duplicated assets and dependencies.
- Use Git as the source of truth and GNU Stow for deployment.

## Features

- Lua-based Hyprland scrolling layout with five persistent workspaces and integrated desktop utilities.
- Spectral Identity Waybar with Roman workspaces, CAVA, resource gauges and adaptive status.
- Ghostty and Tmux with shared Bash history, FZF and Zoxide integration.
- Native Neovim configuration with LSP, Tree-sitter, custom picker, Biome and persistent undo.
- Tokyo Night appearance across GTK, Qt, terminals and browser, with a lightweight Kora overlay.

- Local Arche Search powered by SearXNG.
- Proton VPN CLI status indicator with cached configuration in Waybar.
- Optional workstation security and encrypted DNS.

## Deployment status

Clean configuration deployment has been tested using an isolated HOME and Git-visible repository files only.

- 100 configuration symlinks deployed.
- Zero broken symlinks.
- Repeated deployment completed without conflicts.
- Missing wallpaper generated automatically.
- Private wallpaper and Fastfetch logo excluded from Git.

This validates configuration deployment, not a complete fresh Arch Linux installation.

## Documentation

Each package has its own guide covering requirements, configuration files, deployment paths, custom shortcuts, data sources, customization and troubleshooting where applicable.

| Package guide | Purpose |
| --- | --- |
| [bash](bash/README.md) | Shell, aliases and shared history |
| [btop](btop/README.md) | System monitor |
| [eza](eza/README.md) | File listings |
| [fastfetch](fastfetch/README.md) | System summary |
| [fontconfig](fontconfig/README.md) | Font fallback |
| [ghostty](ghostty/README.md) | Terminal and quick terminal |
| [gtk](gtk/README.md) | GTK settings and external CSS |
| [hypr](hypr/README.md) | Compositor, shortcuts and scripts |
| [icons](icons/README.md) | Kora overlay |
| [librewolf](librewolf/README.md) | Browser profile |
| [mimeapps](mimeapps/README.md) | Default applications |
| [nvim](nvim/README.md) | Native editor, keymaps and tooling |
| [packages](packages/README.md) | Dependency manifests |
| [qt6ct](qt6ct/README.md) | Qt6 theme |
| [rofi](rofi/README.md) | Launcher and menus |
| [searxng](searxng/README.md) | Local Arche Search |
| [system](system/README.md) | Workstation security |
| [starship](starship/README.md) | Shell prompt |
| [swaync](swaync/README.md) | Notifications |
| [tmux](tmux/README.md) | Terminal multiplexer |
| [wallpapers](wallpapers/README.md) | Wallpaper assets |
| [waybar](waybar/README.md) | Status bar and metric sources |
| [xsettingsd](xsettingsd/README.md) | X11 appearance |
| [yazi](yazi/README.md) | File manager |

### Arche AI — Local Intelligence

Optional CPU-based local AI powered by llama.cpp.

- Local inference with a 9B quantized model.
- 32K context and hardware-tuned CPU execution.
- Hardened, manually managed systemd service.
- Loopback-only API with restricted external networking.
- Spectral Glass WebUI customization.

See [Arche AI documentation](arche-ai/README.md)
for installation, benchmarks, configuration and limitations.

## Installation

Target: an existing Arch Linux installation with a regular user account. The installer does not install Arch, configure a bootloader or set up a display manager. Back up existing configurations, review this repository and the package manifests, and keep the clone in a permanent directory (Stow links depend on it).

From the repository root:

```bash
./install.sh --help
./install.sh --packages
./install.sh --aur
```

`--packages` performs a full Arch upgrade with `pacman -Syu --needed`. `--aur` requires an existing yay or paru; review AUR build files before installing. The installer preserves a manually installed Starship executable if detected. Optional applications, external themes, LibreWolf, and Node/Bun are not automatically installed by these commands. See [package manifests](packages/README.md).

### External themes and assets

Install the original [Kora](https://github.com/bikass/kora) at `~/.icons/kora` and [Tokyo Night GTK](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme) at `~/.themes/Tokyonight-Dark` following reviewed upstream instructions. See [icons](icons/README.md) for linking the overlay and [GTK](gtk/README.md) for linking GTK4 stylesheets and assets. Install licensed fonts separately. Do not distribute third-party assets without permission.

### Configuration deployment

```bash
./install.sh --stow
```

This performs a Stow simulation before deploying the explicit configuration package list. If there are conflicts, back up and resolve them manually; do not use `--adopt` or `stow */` indiscriminately. The installer excludes `icons`, `librewolf` and `packages` from Stow. Link the icon overlay and GTK4 assets as documented, and configure the browser profile separately if desired. The package README files belong to the repository, not the deployed home directory.

### Editor and browser

For Neovim, install Node.js and Bun separately, then run `bash ~/.config/nvim/bootstrap.sh` on supported Linux x86_64. See [Neovim](nvim/README.md) for tool versions, installation paths and full keymaps. For LibreWolf, follow the [profile guide](librewolf/README.md); never link an unverified browser profile or publish private browsing data.

### Verification

```bash
./install.sh --check
```

The check validates package presence, external assets and Stow conflicts, not all possible runtime behaviours. Nonzero means at least one check failed. All required package dependencies and external asset checks passed on the development workstation. Hyprland and GTK portal services initialized successfully after reboot. The full fresh-install workflow has not been tested. Qt palette rendering and Hyprpaper startup after portability changes still need verification. Hyprland automatically selects preferred monitor mode and position at scale 1; review scale, layout and DDC/CI brightness commands on other hardware.

## Design System

Spectral Glass uses the Tokyo Night palette with native,
application-specific configuration.

| Token | Color |
| --- | --- |
| Dark | `#16161e` |
| Background | `#1a1b26` |
| Surface | `#24283b` |
| Selection | `#292e42` |
| Border | `#414868` |
| Foreground | `#c0caf5` |
| Muted | `#9aa5ce` |
| Inactive | `#565f89` |
| Blue | `#7aa2f7` |
| Cyan | `#7dcfff` |
| Purple | `#bb9af7` |
| Green | `#9ece6a` |
| Yellow | `#e0af68` |
| Orange | `#ff9e64` |
| Red | `#f7768e` |

### Visual Identity

| Property | Configuration |
| --- | --- |
| Geometry | Square corners |
| Floating borders | Single line |
| Terminal | Maple Mono NF |
| Status bar | Maple Mono NF |
| Desktop typography | SF Compact |
| Browser typography | SF Compact |
| Icons | Kora Tokyo Night |
| Transparency | Application-specific |
| Blur | Application-specific |

Applications retain native theme formats and intentional
color variations. No runtime theme generator or background
theme service is required.

## Engineering Architecture

| Component | Implementation |
| --- | --- |
| Desktop | Native Lua-based Hyprland configuration |
| Deployment | GNU Stow with conflict detection |
| Shell | Bash with shared persistent history |
| Prompt | Starship |
| Navigation | FZF and Zoxide |
| Multiplexer | Tmux with application-aware navigation |
| Editor | Pluginless Neovim |
| Search | Asynchronous fd and ripgrep |
| Language intelligence | Native LSP |
| Code quality | Biome |
| Syntax highlighting | Tree-sitter |
| Statusline | Event-driven cached state |
| Browser | LibreWolf with native CSS |
| Content filtering | uBlock Origin |
| Validation | Python and native application checks |
| CI | GitHub Actions |

## Validation

Run from the repository root:

```bash
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/validate.py --strict
./scripts/check-runtime.sh
./scripts/test-install.sh
```

| Script | Responsibility |
| --- | --- |
| `scripts/validate.py` | Static configuration validation |
| `scripts/test_validate.py` | Validator regression tests |
| `scripts/check-runtime.sh` | Native configuration validation |
| `scripts/test-nvim.lua` | Neovim behavioural regression tests |
| `scripts/test-install.sh` | Isolated Arch deployment tests |

### Verified Development Environment

| Check | Result |
| --- | --- |
| Dependency and deployment check | Passed (exit 0) |
| Python regression tests | 21 passed |
| Neovim behavioural tests | 8 passed |
| Native configuration checks | 6 passed |
| Static validation | 569 passed, 0 failures, 0 warnings, 91 skipped |
| Desktop deployment | 100 valid relative symlinks |
| LibreWolf deployment | 6 required symlinks |
| Optional browser stylesheet | 7 total symlinks |
| Repeated deployment | Passed |
| Existing file protection | Passed |
| GitHub Actions | Passed before final documentation changes |

Unsupported file formats are reported as skipped.

GitHub Actions executes static validation and Python
regression tests. Native runtime and installer integration
tests are executed locally.

Installer integration tests use temporary home directories
and committed configuration files with the current installer.

Neovim headless startup averaged approximately 15 ms in
a small local benchmark. This is a measured observation,
not a guaranteed startup time.

## Security and Privacy

The development workstation uses Proton VPN with WireGuard,
a standard kill switch, encrypted DNS and a stateful firewall.
Initial leak tests were performed with the previous permanent mode.
The current CLI configuration permits manual disconnection;
unexpected tunnel failure protection remains unverified.
These tests do not guarantee complete anonymity.


- Read-only GitHub Actions repository permissions.
- Disabled checkout credential persistence.
- Immutable checkout action commit pinning.
- Exact Neovim dependency versions.
- Frozen Bun dependency lockfile.
- Disabled package installation lifecycle scripts.
- SHA-256 verification of Tree-sitter parser archives.
- Commit-pinned Tree-sitter queries.
- Commit-pinned browser scriptlet resources.
- Private asset exclusion from Git.
- Existing configuration conflict protection.
- Historical credential-pattern screening.
- Relative symlink validation.

Review upstream software, AUR build files and project-local
executables before trusting them.

Repository screening covers common credential patterns.
It is not a comprehensive security or dependency
vulnerability assessment.

LibreWolf fingerprinting settings intentionally prioritize
keyboard compatibility while retaining available fingerprinting
protections. See the browser documentation for details.

## Known Limitations

- A complete fresh Arch Linux installation remains unverified.
- Native configuration checks do not cover every interactive behaviour.
- Hardware-specific monitor and brightness settings may require adjustment.
- Persistent idle I/O pressure was resolved locally by selecting Ghostty's epoll backend.
- A separate AMDGPU boot-time REG_WAIT warning remains unresolved.
- Large-project Neovim search memory usage is not comprehensively tested.
- Actual language-server attachment and Git refresh races require further testing.
- Tree-sitter archive availability depends on upstream.
- Parser archive checksum mismatches intentionally stop installation.
- YouTube internal player APIs may change upstream.
- Third-party dependency vulnerabilities have not been comprehensively audited.
- External themes and fonts require separate installation and licensing review.

- Fresh-machine Arche Search deployment remains unverified.
- Browser fingerprinting remains possible; letterboxing is optional.
- Disk encryption and Secure Boot remain separate tasks.

## Version History

See [CHANGELOG.md](CHANGELOG.md) for notable changes.

## Maintenance

Edit linked configuration files normally; Git tracks the repository copy.

```bash
git status
git diff
stow --target="$HOME" --no-folding --restow waybar
```

To remove managed links for a package without deleting the source:

```bash
stow --target="$HOME" --no-folding --delete waybar
```

Use each guide's reload instructions. Runtime caches, browser state, shell history and installed editor tools are not backups of your configuration. Keep separate backups of personal data. Persistent idle I/O pressure was resolved locally by selecting Ghostty's epoll backend. No GPU driver fix or universal performance improvement is claimed.

## Credits and licensing

- [Hyprland](https://github.com/hyprwm/Hyprland)
- [Tokyo Night](https://github.com/folke/tokyonight.nvim)
- [Kora](https://github.com/bikass/kora)
- [Tokyo Night GTK](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme)
- [GNU Stow](https://www.gnu.org/software/stow/)

Third-party assets retain their respective licenses. The Kora overlay includes its license and authorship information. The original configurations and documentation are licensed under the [MIT License](LICENSE). See [Third-Party Notices](THIRD_PARTY_NOTICES.md) for applicable third-party licensing information. Personal wallpaper and Fastfetch logo assets are excluded from Git. Keep personal files and secrets out of Git.

## Author

Syed Ammad

[Website](https://ammad.tech) · [GitHub](https://github.com/hi-ammad)

## System Security

Spectral includes an optional minimal Arch Linux
workstation security configuration:

- Stateful nftables firewall.
- Encrypted DNS with redundant Cloudflare Security endpoints.
- Malware domain filtering.
- Minimal kernel hardening.

System configuration is separate from GNU Stow and
requires explicit administrator deployment.

See [System Security](system/README.md) for installation,
verification, rollback and limitations.
