#!/usr/bin/env bash
# Native configuration validation.

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT"

TMP="$(mktemp -d)"
SOCKET="$TMP/tmux.sock"

passed=0
failed=0
skipped=0

cleanup() {
    if [[ -S "$SOCKET" ]]; then
        tmux -S "$SOCKET" kill-server >/dev/null 2>&1 || true
    fi

    rm -rf -- "$TMP"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

check() {
    local name="$1"
    local output

    shift

    if ! command -v "$1" >/dev/null 2>&1; then
        printf '[SKIP] %s — %s unavailable\n' "$name" "$1"
        skipped=$((skipped + 1))
        return
    fi

    if output="$("$@" 2>&1)"; then
        printf '[PASS] %s\n' "$name"
        passed=$((passed + 1))
    else
        printf '[FAIL] %s\n%s\n' "$name" "$output"
        failed=$((failed + 1))
    fi
}

check_nvim() {
    mkdir -p "$TMP/config" "$TMP/data" "$TMP/state" "$TMP/cache"

    cp -a "$ROOT/nvim/.config/nvim" "$TMP/config/nvim"

    env \
        NVIM_APPNAME=nvim \
        XDG_CONFIG_HOME="$TMP/config" \
        XDG_DATA_HOME="$TMP/data" \
        XDG_STATE_HOME="$TMP/state" \
        XDG_CACHE_HOME="$TMP/cache" \
        nvim --headless -i NONE \
        '+lua if vim.v.errmsg ~= "" or not package.loaded["core.statusline"] then vim.cmd("cquit 1") end' \
        "+lua local ok, err = pcall(dofile, [[$ROOT/scripts/test-nvim.lua]]); if not ok then print(err); vim.cmd('cquit 1') end" \
        '+qa!'
}

check_tmux() {
    tmux -S "$SOCKET" -f /dev/null \
        new-session -d -s validation '/usr/bin/sleep 60' &&

    tmux -S "$SOCKET" source-file -n \
        "$ROOT/tmux/.config/tmux/tmux.conf" &&

    tmux -S "$SOCKET" source-file -n \
        "$ROOT/tmux/.config/tmux/theme.conf"
}

check_jsonc() {
    bun -e '
        if (typeof Bun.JSONC?.parse !== "function") {
            throw new Error("Bun 1.4+ with JSONC support required");
        }

        for (const path of process.argv.slice(1)) {
            Bun.JSONC.parse(await Bun.file(path).text());
        }
    ' "$@"
}

printf '===== NATIVE CONFIGURATION VALIDATION =====\n\n'

if command -v nvim >/dev/null; then
    check "Neovim isolated startup" check_nvim
else
    check "Neovim" nvim --version
fi

if command -v tmux >/dev/null; then
    check "Tmux configuration syntax" check_tmux
else
    check "Tmux" tmux -V
fi

check "Ghostty configuration" \
    ghostty +validate-config \
    --config-file="$ROOT/ghostty/.config/ghostty/config"

check "Hyprland configuration" \
    Hyprland --verify-config \
    --config "$ROOT/hypr/.config/hypr/hyprland.lua"

if command -v bun >/dev/null; then
    check "Waybar JSONC" check_jsonc \
        "$ROOT/waybar/.config/waybar/config.jsonc"

    check "Fastfetch JSONC" check_jsonc \
        "$ROOT/fastfetch/.config/fastfetch/config.jsonc"
else
    check "JSONC parser" bun --version
fi

printf '\n===== RUNTIME SUMMARY =====\n'
printf 'PASS: %d\n' "$passed"
printf 'FAIL: %d\n' "$failed"
printf 'SKIP: %d\n' "$skipped"

((failed == 0 && skipped == 0))
