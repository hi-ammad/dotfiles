#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"

APP="${NVIM_APPNAME:-nvim}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/$APP"
TOOLS="$DATA/tools"
BIN="$TOOLS/node_modules/.bin"

MANIFEST="$ROOT/packages/package.json"
LOCKFILE="$ROOT/packages/bun.lock"

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

# Validate dependencies

for command in bun node; do
    command -v "$command" >/dev/null 2>&1 \
        || die "$command is not installed."
done

# Validate package files

[[ -f "$MANIFEST" ]] || die "package.json not found."
[[ -f "$LOCKFILE" ]] || die "bun.lock not found."

# Prepare directories

mkdir -p \
    "$TOOLS" \
    "$DATA/bin" \
    "$DATA/lib"

# Copy dependency definitions

cp -- "$MANIFEST" "$LOCKFILE" "$TOOLS/"

# Install locked dependencies

cd -- "$TOOLS"

printf 'Installing development tools...\n'

bun install --frozen-lockfile --ignore-scripts

# Verify required executables

executables=(
    tsc
    tsserver
    typescript-language-server
    vscode-html-language-server
    vscode-css-language-server
    vscode-json-language-server
    tailwindcss-language-server
    bash-language-server
    yaml-language-server
    emmet-language-server
    docker-langserver
    biome
)

for executable in "${executables[@]}"; do
    [[ -f "$BIN/$executable" && -x "$BIN/$executable" ]] \
        || die "Missing executable: $executable"

    printf 'Verified: %s\n' "$executable"
done

printf '\nDevelopment tools installed successfully.\n'
printf 'Location: %s\n' "$BIN"
