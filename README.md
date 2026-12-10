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

## Deployment status

Clean configuration deployment has been tested using an isolated HOME and Git-visible repository files only.

- 99 configuration symlinks deployed.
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
| [starship](starship/README.md) | Shell prompt |
| [swaync](swaync/README.md) | Notifications |
| [tmux](tmux/README.md) | Terminal multiplexer |
| [wallpapers](wallpapers/README.md) | Wallpaper assets |
| [waybar](waybar/README.md) | Status bar and metric sources |
| [xsettingsd](xsettingsd/README.md) | X11 appearance |
| [yazi](yazi/README.md) | File manager |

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

The check validates package presence, external assets and Stow conflicts, not all possible runtime behaviours. Nonzero means at least one check failed. On the development system, breeze-icons, qt6-wayland and xdg-desktop-portal-hyprland were still missing; installation was deferred. The full fresh-install workflow has not been tested. Qt palette rendering and Hyprpaper startup after portability changes still need verification. Hyprland automatically selects preferred monitor mode and position at scale 1; review scale, layout and DDC/CI brightness commands on other hardware.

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

Use each guide's reload instructions. Runtime caches, browser state, shell history and installed editor tools are not backups of your configuration. Keep separate backups of personal data. A persistent AMDGPU display-related I/O stall was observed during performance review; diagnosis was deferred. No claim of a verified GPU fix or guaranteed performance is made.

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
