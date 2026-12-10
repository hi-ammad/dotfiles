#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"

APP="${NVIM_APPNAME:-nvim}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/$APP"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/$APP/parsers"

MANIFEST="$ROOT/packages/binaries.json"
QUERY_SOURCE="$CACHE/query-source"

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

# Validate dependencies

for command in jq curl unzip git sha256sum uname mktemp; do
    command -v "$command" >/dev/null 2>&1 \
        || die "$command is not installed."
done

[[ -f "$MANIFEST" ]] || die "binaries.json not found."

# Read manifest

URL="$(jq -er '.parsers.url' "$MANIFEST")"
SHA256="$(jq -er '.parsers.sha256' "$MANIFEST")"
ARCH="$(jq -er '.parsers.architecture' "$MANIFEST")"

QUERY_REPO="$(jq -er '.parsers.queries.repository' "$MANIFEST")"
QUERY_COMMIT="$(jq -er '.parsers.queries.commit' "$MANIFEST")"

LANGUAGE_LIST="$(jq -er '.parsers.languages[]' "$MANIFEST")"

mapfile -t LANGUAGES <<< "$LANGUAGE_LIST"

# Validate manifest values

[[ "$URL" == https://* ]] \
    || die "Parser URL must use HTTPS."

[[ "$QUERY_REPO" == https://* ]] \
    || die "Query repository must use HTTPS."

[[ "$SHA256" =~ ^[a-fA-F0-9]{64}$ ]] \
    || die "Invalid SHA-256 checksum."

[[ "$QUERY_COMMIT" =~ ^[a-fA-F0-9]{40}$ ]] \
    || die "Invalid query commit."

[[ "$(uname -s)" == "Linux" ]] \
    || die "Only Linux is supported."

[[ "$(uname -m)" == "$ARCH" ]] \
    || die "Unsupported architecture: $(uname -m)"

for lang in "${LANGUAGES[@]}"; do
    [[ "$lang" =~ ^[a-zA-Z0-9_]+$ ]] \
        || die "Invalid parser language: $lang"
done

# Prepare directories

mkdir -p "$CACHE" "$DATA/parser" "$DATA/queries"

ARCHIVE="$CACHE/$SHA256.zip"

WORK="$(mktemp -d "$CACHE/install.XXXXXXXX")"

cleanup() {
    rm -rf -- "$WORK"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -p "$WORK/parser" "$WORK/queries"

verify_checksum() {
    printf '%s  %s\n' "$SHA256" "$1" |
        sha256sum --check --status
}

# Validate cached archive

if [[ -f "$ARCHIVE" ]]; then
    if ! verify_checksum "$ARCHIVE"; then
        printf 'Removing invalid cached archive...\n'
        rm -- "$ARCHIVE"
    fi
fi

# Download parser archive

if [[ ! -f "$ARCHIVE" ]]; then
    printf 'Downloading parser archive...\n'

    curl \
        --proto '=https' \
        --proto-redir '=https' \
        --fail \
        --location \
        --retry 3 \
        --connect-timeout 15 \
        --output "$WORK/all.zip" \
        "$URL"

    verify_checksum "$WORK/all.zip" \
        || die "Parser archive checksum mismatch."

    mv -- "$WORK/all.zip" "$ARCHIVE"
fi

printf 'Parser archive verified.\n'

# Extract selected parsers

for lang in "${LANGUAGES[@]}"; do
    printf 'Extracting parser: %s\n' "$lang"

    unzip -jo \
        "$ARCHIVE" \
        "$lang.so" \
        -d "$WORK/parser" >/dev/null

    [[ -s "$WORK/parser/$lang.so" ]] \
        || die "Missing parser: $lang"
done

# Initialize query repository

if [[ ! -d "$QUERY_SOURCE/.git" ]]; then
    mkdir -p "$QUERY_SOURCE"
    git -C "$QUERY_SOURCE" init --quiet
fi

# Fetch pinned query revision

if ! git -C "$QUERY_SOURCE" cat-file \
    -e "$QUERY_COMMIT^{commit}" 2>/dev/null; then

    printf 'Downloading pinned queries...\n'

    git -C "$QUERY_SOURCE" fetch \
        --depth 1 \
        "$QUERY_REPO" \
        "$QUERY_COMMIT"
fi

# Extract queries directly from pinned Git commit

git -C "$QUERY_SOURCE" archive \
    "$QUERY_COMMIT" queries |
    tar -xf - -C "$WORK/queries" --strip-components=1

[[ -n "$(find "$WORK/queries" -type f -print -quit)" ]] \
    || die "No query files extracted."

# Install verified parsers

for lang in "${LANGUAGES[@]}"; do
    install -m 644 \
        "$WORK/parser/$lang.so" \
        "$DATA/parser/$lang.so"
done

# Merge verified queries without deleting unrelated resources.

cp -a "$WORK/queries/." "$DATA/queries/"

printf '\nTree-sitter installation completed.\n'
printf 'Parsers: %s\n' "$DATA/parser"
printf 'Queries: %s\n' "$DATA/queries"
printf 'Query revision: %s\n' "$QUERY_COMMIT"
printf 'Parser count: %s\n' "${#LANGUAGES[@]}"
