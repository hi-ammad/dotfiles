#!/usr/bin/env bash

set -euo pipefail

theme="$HOME/.config/rofi/powermenu.rasi"

menu() {
    local prompt="$1"
    local lines="${2:-5}"

    rofi -dmenu \
        -i \
        -no-custom \
        -show-icons \
        -p "$prompt" \
        -theme "$theme" \
        -theme-str "listview { lines: $lines; }"
}

confirm() {
    local answer

    answer="$(
        {
            printf 'Cancel\0icon\x1fwindow-close-symbolic\n'
            printf 'Confirm\0icon\x1femblem-ok-symbolic\n'
        } | menu "$1" 2
    )" || return 1

    [[ "$answer" == "Confirm" ]]
}

selection="$(
    {
        printf 'Lock\0icon\x1fsystem-lock-screen-symbolic\n'
        printf 'Suspend\0icon\x1fsystem-suspend-symbolic\n'
        printf 'Logout\0icon\x1fsystem-log-out-symbolic\n'
        printf 'Restart\0icon\x1fsystem-reboot-symbolic\n'
        printf 'Shutdown\0icon\x1fsystem-shutdown-symbolic\n'
    } | menu "Power Menu" 5
)" || exit 0

case "$selection" in
    Lock)
        pgrep -x hyprlock >/dev/null || hyprlock
        ;;

    Suspend)
        systemctl suspend
        ;;

    Logout)
        if confirm "Logout?"; then
            hyprctl dispatch 'hl.dsp.exit()'
        fi
        ;;

    Restart)
        if confirm "Restart?"; then
            systemctl reboot
        fi
        ;;

    Shutdown)
        if confirm "Shutdown?"; then
            systemctl poweroff
        fi
        ;;
esac
