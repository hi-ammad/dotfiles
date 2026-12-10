#!/usr/bin/env bash

set -o pipefail

selection="$(
  cliphist list | rofi \
    -dmenu \
    -no-custom \
    -p "Clipboard" \
    -theme "$HOME/.config/rofi/clipboard.rasi"
)" || exit 0

[[ -n "$selection" ]] || exit 0

printf '%s\n' "$selection" |
  cliphist decode |
  wl-copy
