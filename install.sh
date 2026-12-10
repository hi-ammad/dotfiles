#!/usr/bin/env bash
# Arch Linux dotfiles installer

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

cd "$ROOT"

STOW_PACKAGES=(
    bash btop eza fastfetch fontconfig
    ghostty gtk hypr mimeapps nvim qt6ct
    rofi starship swaync tmux wallpapers
    waybar xsettingsd yazi
)

info() {
    printf '[INFO] %s\n' "$*"
}

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null ||
        fail "Missing command: $1"
}

read_packages() {
    awk 'NF && $1 !~ /^#/ {print $1}' "$1"
}

check_environment() {
    [[ $EUID -ne 0 ]] ||
        fail "Do not run this installer as root."

    [[ -f /etc/arch-release ]] ||
        fail "This installer targets Arch Linux."
}

check_packages() {
    local manifest="$1"
    local package
    local missing=0

    while IFS= read -r package; do
        if pacman -Q "$package" >/dev/null 2>&1; then
            printf '[OK] %s\n' "$package"
        elif [[ "$package" == starship ]] &&
             command -v starship >/dev/null; then
            printf '[OK] starship (manual installation)\n'
        else
            printf '[MISSING] %s\n' "$package"
            missing=1
        fi
    done < <(read_packages "$manifest")

    return "$missing"
}

install_packages() {
    local -a packages=()
    local package

    require_command sudo

    while IFS= read -r package; do
        if [[ "$package" == starship ]] &&
           command -v starship >/dev/null &&
           ! pacman -Q starship >/dev/null 2>&1; then
            info "Preserving manually installed Starship"
            continue
        fi

        packages+=("$package")
    done < <(read_packages packages/official.txt)

    ((${#packages[@]})) || return 0

    sudo pacman -Syu --needed -- "${packages[@]}"
}

install_aur() {
    local -a packages=()
    local helper

    if command -v yay >/dev/null; then
        helper=yay
    elif command -v paru >/dev/null; then
        helper=paru
    else
        fail "Install yay or paru before installing AUR packages."
    fi

    mapfile -t packages < <(
        read_packages packages/aur.txt
    )

    ((${#packages[@]})) || return 0

    "$helper" -S --needed -- "${packages[@]}"
}

check_assets() {
    local missing=0

    for asset in \
        "$HOME/.icons/kora/index.theme" \
        "$HOME/.icons/kora-tokyonight/index.theme" \
        "$HOME/.themes/Tokyonight-Dark/index.theme" \
        "$HOME/.config/gtk-4.0/gtk.css" \
        "$HOME/.config/gtk-4.0/gtk-dark.css" \
        "$HOME/.config/gtk-4.0/assets"; do

        if [[ -r "$asset" ]]; then
            printf '[OK] %s\n' "$asset"
        else
            printf '[MISSING] %s\n' "$asset"
            missing=1
        fi
    done

    return "$missing"
}

check_stow() {
    require_command stow

    stow \
        --dir="$ROOT" \
        --target="$HOME" \
        --no-folding \
        --simulate \
        "${STOW_PACKAGES[@]}"
}

ensure_wallpaper() {
    local wallpaper="$HOME/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png"

    [[ -r "$wallpaper" ]] && return 0

    require_command python3

    python3 - "$wallpaper" <<'PYTHON'
import struct
import sys
import zlib
from pathlib import Path

path = Path(sys.argv[1])
path.parent.mkdir(parents=True, exist_ok=True)

def chunk(kind, data):
    return (
        struct.pack(">I", len(data))
        + kind + data
        + struct.pack(">I", zlib.crc32(kind + data))
    )

width, height = 1920, 1080
row = bytes([0]) + bytes.fromhex("1a1b26") * width

png = (
    bytes.fromhex("89504e470d0a1a0a")
    + chunk(b"IHDR", struct.pack(
        ">IIBBBBB", width, height, 8, 2, 0, 0, 0
    ))
    + chunk(b"IDAT", zlib.compress(row * height))
    + chunk(b"IEND", b"")
)

with path.open("xb") as file:
    file.write(png)
PYTHON

    info "Generated Tokyo Night fallback wallpaper"
}

deploy_stow() {
    info "Checking configuration conflicts"

    check_stow ||
        fail "Resolve Stow conflicts before deployment."

    stow \
        --dir="$ROOT" \
        --target="$HOME" \
        --no-folding \
        "${STOW_PACKAGES[@]}"

    ensure_wallpaper

    info "Configuration deployment complete"
    info "Review external theme setup in README.md"
}

check_all() {
    local failed=0

    printf '\n===== OFFICIAL PACKAGES =====\n'
    check_packages packages/official.txt || failed=1

    printf '\n===== AUR PACKAGES =====\n'
    check_packages packages/aur.txt || failed=1

    printf '\n===== EXTERNAL THEMES =====\n'
    check_assets || failed=1

    printf '\n===== STOW SIMULATION =====\n'
    check_stow || failed=1

    return "$failed"
}

usage() {
    cat <<'HELP'
Usage: ./install.sh [option]

Options:
  --check      Check dependencies, themes and Stow conflicts
  --packages   Install official packages and update Arch
  --aur        Install required AUR packages
  --stow       Deploy configuration symlinks
  --help       Show this help

External themes, browser profiles and optional applications
must be configured separately.

Existing configuration files are never forcibly adopted.
HELP
}

case "${1:---help}" in
    --help|-h)
        usage
        ;;
    --check)
        check_environment
        check_all
        ;;
    --packages)
        check_environment
        install_packages
        ;;
    --aur)
        check_environment
        install_aur
        ;;
    --stow)
        check_environment
        deploy_stow
        ;;
    *)
        usage
        exit 1
        ;;
esac
