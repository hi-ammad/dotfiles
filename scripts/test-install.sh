#!/usr/bin/env bash
# Test installer deployment in isolated home directories.

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT"

[[ -f /etc/arch-release ]] || {
    echo "[ERROR] Installer integration tests require Arch Linux."
    exit 1
}

[[ $EUID -ne 0 ]] || {
    echo "[ERROR] Do not run integration tests as root."
    exit 1
}

for command in git tar stow python3 mktemp sha256sum; do
    command -v "$command" >/dev/null || {
        echo "[ERROR] Missing command: $command"
        exit 1
    }
done

TMP="$(mktemp -d)"

trap 'rm -rf -- "$TMP"' EXIT

mkdir -p "$TMP/repo" "$TMP/home" "$TMP/conflict"

git archive HEAD | tar -x -C "$TMP/repo"

cp install.sh "$TMP/repo/install.sh"

INSTALLER="$TMP/repo/install.sh"

deploy() {
    HOME="$1" "$INSTALLER" --stow
}

printf '\n===== FRESH DEPLOYMENT =====\n'

deploy "$TMP/home"

printf '\n===== SYMLINK INTEGRITY =====\n'

python3 - "$TMP/home" "$TMP/repo" <<'PY'
import sys
from pathlib import Path

home = Path(sys.argv[1])
repo = Path(sys.argv[2]).resolve()

links = [
    path for path in home.rglob("*")
    if path.is_symlink()
]

assert links, "No configuration symlinks deployed"

for link in links:
    assert not link.readlink().is_absolute(), (
        f"Absolute symlink: {link}"
    )

    target = link.resolve(strict=True)

    assert target.is_relative_to(repo), (
        f"Unexpected target: {link}"
    )

for name in (
    ".bashrc",
    ".config/nvim/init.lua",
    ".config/tmux/tmux.conf",
    ".config/hypr/hyprland.lua",
):
    assert (home / name).is_symlink(), (
        f"Missing configuration: {name}"
    )

print(f"[PASS] {len(links)} valid relative symlinks")
PY

printf '\n===== FALLBACK WALLPAPER =====\n'

WALLPAPER="$TMP/home/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png"

python3 - "$WALLPAPER" <<'PY'
import struct
import sys
from pathlib import Path

data = Path(sys.argv[1]).read_bytes()

assert data.startswith(b"\x89PNG\r\n\x1a\n")
assert data[12:16] == b"IHDR"
assert struct.unpack(">II", data[16:24]) == (1920, 1080)

print("[PASS] Fallback PNG dimensions and signature")
PY

printf '\n===== IDEMPOTENCY =====\n'

before="$(sha256sum "$WALLPAPER")"

deploy "$TMP/home"

after="$(sha256sum "$WALLPAPER")"

[[ "$before" == "$after" ]]

echo "[PASS] Repeated deployment preserves wallpaper"

printf '\n===== EXISTING FILE PROTECTION =====\n'

printf 'original-user-configuration\n' > "$TMP/conflict/.bashrc"

if deploy "$TMP/conflict"; then
    echo "[FAIL] Conflicting deployment accepted"
    exit 1
fi

grep -qx 'original-user-configuration' "$TMP/conflict/.bashrc"

[[ ! -e "$TMP/conflict/.config/nvim/init.lua" ]]

echo "[PASS] Existing configuration preserved"
echo "[PASS] Conflicting deployment prevented"

printf '\n===== CLI VALIDATION =====\n'

"$INSTALLER" --help >/dev/null

if "$INSTALLER" --invalid >/dev/null 2>&1; then
    echo "[FAIL] Invalid argument accepted"
    exit 1
fi

if "$INSTALLER" --help --extra >/dev/null 2>&1; then
    echo "[FAIL] Extra argument accepted"
    exit 1
fi

echo "[PASS] CLI argument validation"

printf '\n[PASS] All installer integration tests completed.\n'
