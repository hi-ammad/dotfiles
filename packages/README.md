# Package manifests

Dependency inventory consumed by the root installer and reviewed separately from configuration files.

[Back to dotfiles](../README.md)

## Files

| Manifest | Purpose |
| --- | --- |
| `official.txt` | Arch repository packages |
| `aur.txt` | Required AUR packages |
| `optional.txt` | Optional applications and language fonts |
| `themes.txt` | Upstream theme URLs, not installable package names |

The installer reads the first whitespace-delimited field on nonempty non-comment lines. Keep one package per line; `themes.txt` is informational. The optional list mixes official and AUR packages and is not automatically installed.

## Installation workflow

From repository root, run the installer as a regular user:

```bash
./install.sh --help
./install.sh --packages
./install.sh --aur
./install.sh --stow
./install.sh --check
```

`--packages` uses `sudo pacman -Syu --needed` (full system upgrade); `--aur` needs an existing yay or paru and does not install an AUR helper. `--check` returns nonzero on missing package, asset or Stow conflict. `--stow` simulates deployment before linking and never adopts existing files. It does not install packages or external themes. The manually installed Starship exception accepts an executable on PATH and skips native installation when appropriate; it does not verify version or provenance.

External dependencies: Kora and Tokyo Night GTK, profile-specific LibreWolf setup, Node/Bun for Neovim and optional tools are separate. Review AUR PKGBUILDs and font licensing. Do not treat optional app entries as mandatory; install only needed tools from the appropriate source. Current test system lacked breeze-icons, qt6-wayland and xdg-desktop-portal-hyprland, so a check failure for these is expected until installed. Do not use Stow on `packages/`.

## Current inventory

### official


```text
# Desktop
hyprland
hyprlock
hyprpaper
hyprpolkitagent
waybar
rofi
swaync
qt6ct
nwg-look
nautilus

# Terminal and shell
ghostty
tmux
starship
eza
zoxide
fzf
fd
fastfetch
btop
yazi

# Desktop utilities
cava
cliphist
wl-clipboard
grim
slurp
ddcutil
networkmanager
wireplumber
pipewire
pavucontrol
resvg

# Development and configuration
git
stow
python
neovim
tree-sitter-cli
jq
base-devel

# Fonts and fallback icons
noto-fonts
hicolor-icon-theme
breeze-icons
ripgrep
curl
unzip
libnotify
pacman-contrib

noto-fonts-emoji
fontconfig
gtk3
gtk4
qt6-wayland
loupe

# Runtime dependencies
bash
perl
pipewire-pulse
xdg-desktop-portal-hyprland
xdg-desktop-portal-gtk
```
### aur


```text
apple-fonts
maplemono-nf
bibata-cursor-theme-bin
```
### optional


```text
github-cli
git-delta
lazygit
brave-origin-bin
mongodb-bin
mongodb-compass-bin
mongosh-bin
postman-bin
visual-studio-code-bin
vlc
zip
7zip

# Optional language fonts
noto-fonts-cjk
```
### themes


```text
# Original Kora icon theme
https://github.com/bikass/kora

# Tokyo Night GTK theme
https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme
```
