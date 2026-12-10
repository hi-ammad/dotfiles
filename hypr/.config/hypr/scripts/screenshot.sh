#!/usr/bin/env bash

set -euo pipefail

umask 077

directory="$HOME/Pictures/Screenshots"
filename="screenshot-$(date +'%Y-%m-%d_%H-%M-%S-%N').png"
filepath="$directory/$filename"

mkdir -p "$directory"

case "${1:-region}" in
region)
  geometry="$(slurp)" || exit 0

  [[ -n "$geometry" ]] || exit 0

  grim -g "$geometry" "$filepath"
  ;;

full)
  grim "$filepath"
  ;;

window)
  geometry="$(
    hyprctl activewindow -j |
      jq -er '
                    select(.at != null and .size != null) |
                    "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"
                '
  )" || exit 1

  grim -g "$geometry" "$filepath"
  ;;

*)
  echo "Usage: $0 {region|full|window}" >&2
  exit 1
  ;;
esac

wl-copy --type image/png <"$filepath"

if command -v notify-send >/dev/null 2>&1; then
  notify-send \
    "Screenshot captured" \
    "Saved and copied to clipboard." \
    -i "$filepath" || true
fi
