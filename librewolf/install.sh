#!/usr/bin/env bash

set -euo pipefail

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
profile="${1:-}"

if [[ -z "$profile" || ! -d "$profile" ]]; then
    printf 'Usage: %s <profile-directory>\n' "$0"
    printf 'Find your profile using about:profiles in LibreWolf.\n'
    exit 1
fi

profile="$(realpath "$profile")"

link_file() {
    local source="$1"
    local target="$2"

    if [[ -L "$target" ]] &&
       [[ "$(realpath -m "$target")" == "$(realpath "$source")" ]]; then
        printf '[SKIP] %s already linked\n' "$(basename "$target")"
        return
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        printf '[SKIP] Existing file: %s\n' "$target"
        return
    fi

    ln -sr -- "$source" "$target"
    printf '[OK] %s linked\n' "$(basename "$target")"
}

mkdir -p "$profile/chrome"

for file in tokens.css userChrome.css userContent.css spectral-search.css; do
    link_file "$repo/profile/chrome/$file" "$profile/chrome/$file"
done

if [[ -f "$repo/profile/chrome/local.css" ]]; then
    link_file "$repo/profile/chrome/local.css" "$profile/chrome/local.css"
fi

link_file "$repo/profile/user.js" "$profile/user.js"

printf '\nLibreWolf configuration deployment complete.\n'
