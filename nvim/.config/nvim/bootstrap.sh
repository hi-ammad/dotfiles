#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd)"

APP="${NVIM_APPNAME:-nvim}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/$APP"

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

# Required system dependencies

dependencies=(
    nvim
    node
    bun
    git
    curl
    jq
    unzip
    tar
    find
    sha256sum
    mktemp
    install
    uname
    fd
    rg
)

# Validate environment

missing=()

for dependency in "${dependencies[@]}"; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        missing+=("$dependency")
    fi
done

if (( ${#missing[@]} > 0 )); then
    printf 'Missing dependencies:\n' >&2
    printf '  - %s\n' "${missing[@]}" >&2
    exit 1
fi

# Validate platform compatibility

[[ "$(uname -s)" == "Linux" ]] \
    || die "Only Linux is supported."

[[ "$(uname -m)" == "x86_64" ]] \
    || die "Unsupported architecture: $(uname -m)"

nvim --clean --headless \
    '+lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd("cquit 1") end' \
    '+qa' >/dev/null 2>&1 \
    || die "Neovim 0.12 or newer is required."

# Validate installation scripts

for script in install-tools.sh install-parsers.sh; do
    [[ -f "$ROOT/scripts/$script" ]] \
        || die "Missing installer: $script"

    bash -n "$ROOT/scripts/$script" \
        || die "Invalid installer syntax: $script"
done

# Installation information

printf 'Bootstrapping native Neovim...\n\n'

printf 'Application:   %s\n' "$APP"
printf 'Configuration: %s\n' "$ROOT"
printf 'Data:          %s\n' "$DATA"
printf 'Architecture:  %s\n' "$(uname -m)"
printf 'Node.js:       %s\n' "$(node --version)"
printf 'Bun:           %s\n' "$(bun --version)"

printf '\n[1/2] Installing development tools...\n\n'

bash "$ROOT/scripts/install-tools.sh"

printf '\n[2/2] Installing Tree-sitter parsers...\n\n'

bash "$ROOT/scripts/install-parsers.sh"

printf '\nBootstrap completed successfully.\n'
printf 'Start Neovim using: NVIM_APPNAME=%q nvim\n' "$APP"
