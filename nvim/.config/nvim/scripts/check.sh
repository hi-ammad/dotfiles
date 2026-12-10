#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"

APP="${NVIM_APPNAME:-nvim}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/$APP"

BIN="$DATA/tools/node_modules/.bin"
MANIFEST="$ROOT/packages/binaries.json"

failures=0

pass() {
    printf '[OK] %s\n' "$1"
}

fail() {
    printf '[FAIL] %s\n' "$1" >&2
    failures=$((failures + 1))
}

printf '\nSystem dependencies\n\n'

commands=(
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

for command in "${commands[@]}"; do
    if command -v "$command" >/dev/null 2>&1; then
        pass "$command"
    else
        fail "$command is missing"
    fi
done

printf '\nPlatform compatibility\n\n'

if [[ "$(uname -s)" == "Linux" ]]; then
    pass "Linux"
else
    fail "Unsupported operating system"
fi

if [[ "$(uname -m)" == "x86_64" ]]; then
    pass "x86_64 architecture"
else
    fail "Unsupported architecture"
fi

printf '\nNeovim version\n\n'

if command -v nvim >/dev/null 2>&1; then
    if nvim --clean --headless \
        '+lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd("cquit 1") end' \
        '+qa' >/dev/null 2>&1; then
        pass "Neovim 0.12 or newer"
    else
        fail "Neovim 0.12 or newer required"
    fi
fi

printf '\nDevelopment tools\n\n'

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
    if [[ -f "$BIN/$executable" && -x "$BIN/$executable" ]]; then
        pass "$executable"
    else
        fail "$executable is missing or not executable"
    fi
done

printf '\nTree-sitter parsers\n\n'

if command -v jq >/dev/null 2>&1; then
    if languages="$(jq -er '
        .parsers.languages
        | select(type == "array" and length > 0)
        | .[]
    ' "$MANIFEST")"; then

        while IFS= read -r language; do
            if [[ -s "$DATA/parser/$language.so" ]]; then
                pass "$language"
            else
                fail "Missing parser: $language"
            fi
        done <<< "$languages"

    else
        fail "Invalid parser manifest"
    fi
fi

printf '\nTree-sitter queries\n\n'

if [[ -d "$DATA/queries" ]] &&
    [[ -n "$(find "$DATA/queries" -type f -name '*.scm' -print -quit)" ]]; then
    pass "Query files installed"
else
    fail "Query files missing"
fi

printf '\nClipboard provider\n\n'

if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    for command in wl-copy wl-paste; do
        if command -v "$command" >/dev/null 2>&1; then
            pass "$command"
        else
            fail "$command is missing"
        fi
    done
else
    printf '[SKIP] Wayland session not detected\n'
fi

printf '\n'

if (( failures > 0 )); then
    printf 'Validation failed: %d issue(s)\n' "$failures" >&2
    exit 1
fi

printf 'Dependency validation completed successfully.\n'
