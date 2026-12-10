#!/usr/bin/env bash
# Deploy LibreWolf profile configuration safely.

set -euo pipefail

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

files=(
    chrome/tokens.css
    chrome/typography.css
    chrome/userChrome.css
    chrome/userContent.css
    chrome/spectral-search.css
    user.js
)

linked=0
unchanged=0
skipped=0

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

usage() {
    printf 'Usage: %s <profile-directory>\n' "$0"
    printf 'Find your profile using about:profiles in LibreWolf.\n'
}

if [[ $# -eq 1 && ( "$1" == "--help" || "$1" == "-h" ) ]]; then
    usage
    exit 0
fi

if [[ $# -ne 1 ]]; then
    usage
    exit 1
fi

[[ $EUID -ne 0 ]] ||
    fail "Do not run this installer as root."

[[ -d "$1" ]] ||
    fail "Profile directory does not exist: $1"

profile="$(realpath -- "$1")"

if [[ -f "$repo/profile/chrome/local.css" ]]; then
    files+=(chrome/local.css)
fi

# Validate all sources before modifying the profile.
for file in "${files[@]}"; do
    source="$repo/profile/$file"

    [[ -f "$source" && -r "$source" ]] ||
        fail "Missing or unreadable source: $file"
done

link_file() {
    local source="$1"
    local target="$2"

    if [[ -L "$target" ]] &&
       [[ "$(realpath -m -- "$target")" == "$(realpath -- "$source")" ]]; then
        printf '[OK] Already linked: %s\n' "$target"
        unchanged=$((unchanged + 1))
        return
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        printf '[SKIP] Existing unmanaged file: %s\n' "$target"
        skipped=$((skipped + 1))
        return
    fi

    ln --symbolic --relative --no-target-directory \
        -- "$source" "$target"

    printf '[OK] Linked: %s\n' "$target"
    linked=$((linked + 1))
}

[[ ! -L "$profile/chrome" ]] ||
    fail "Profile chrome directory must not be a symlink."

mkdir -p -- "$profile/chrome"

for file in "${files[@]}"; do
    link_file "$repo/profile/$file" "$profile/$file"
done

printf '\n===== LIBREWOLF DEPLOYMENT =====\n'
printf 'Linked:    %d\n' "$linked"
printf 'Unchanged: %d\n' "$unchanged"
printf 'Skipped:   %d\n' "$skipped"

if (( skipped > 0 )); then
    printf '\nDeployment incomplete: unmanaged files preserved.\n'
    exit 1
fi

printf '\nLibreWolf configuration deployment complete.\n'
