#!/usr/bin/env bash
set -o pipefail
bars=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
colors=("#7aa2f7" "#7aa2f7" "#7aa2f7" "#7dcfff" "#7dcfff" "#7dcfff" "#7dcfff" "#bb9af7" "#bb9af7" "#bb9af7")
cava -p "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/script/cava.conf" |
while IFS=';' read -r -a values; do
    output=""; index=0
    for value in "${values[@]}"; do
        [[ "$value" =~ ^[0-7]$ ]] || continue
        (( index < 10 )) || break
        output+="<span foreground=\"${colors[$index]}\">${bars[$value]}</span>"
        index=$((index+1))
    done
    if (( index == 10 )) && [[ "$output" != "${previous:-}" ]]; then
        printf '%s\n' "$output"
        previous=$output
    fi
done
