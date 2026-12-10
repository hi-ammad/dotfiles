#!/usr/bin/env python3
"""Resolve Waybar status icons from Kora Tokyo Night and Kora."""

import os
import re
import subprocess
import sys
from pathlib import Path

ICON_ROOT = Path.home() / ".icons"

ICON_DIRS = (
    ICON_ROOT / "kora-tokyonight/panel/22",
    ICON_ROOT / "kora/panel/22",
)

FALLBACKS = {
    "network": "network-wireless-disconnected-symbolic",
    "volume": "audio-volume-muted-symbolic",
    "notifications": "notification-symbolic",
}


def run(*args: str) -> str:
    """Execute a command with a bounded timeout."""
    try:
        return subprocess.check_output(
            args,
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=2,
            env={**os.environ, "LC_ALL": "C"},
        ).strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def resolve_icon(name: str) -> Path | None:
    """Prefer custom icons and inherit unchanged Kora icons."""
    for directory in ICON_DIRS:
        path = directory / f"{name}.svg"

        if path.is_file():
            return path

    return None


def signal_level(strength: int | None) -> str:
    if strength is None:
        return "ok"

    if strength >= 75:
        return "excellent"

    if strength >= 50:
        return "good"

    if strength >= 25:
        return "ok"

    return "weak"


def network() -> tuple[str, str]:
    rows = run(
        "nmcli", "-t", "-f",
        "TYPE,STATE,DEVICE",
        "device", "status",
    ).splitlines()

    wifi = any(row.startswith("wifi:connected:") for row in rows)
    wired = any(row.startswith("ethernet:connected:") for row in rows)

    if wifi:
        active = run(
            "nmcli", "-t", "-f",
            "IN-USE,SIGNAL",
            "device", "wifi", "list",
            "--rescan", "no",
        )

        signals = [
            int(row.split(":")[-1])
            for row in active.splitlines()
            if row.startswith("*:")
            and row.split(":")[-1].isdigit()
        ]

        strength = max(signals, default=None)
        level = signal_level(strength)

        tooltip = "Wi-Fi connected"

        if strength is not None:
            tooltip += f" | {strength}%"

        if wired:
            tooltip += " | Ethernet connected"

        return f"network-wireless-signal-{level}-symbolic", tooltip

    if wired:
        return "network-wired-symbolic", "Ethernet connected"

    return (
        "network-wireless-disconnected-symbolic",
        "Network disconnected or unavailable",
    )


def volume() -> tuple[str, str]:
    data = run("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@")
    match = re.search(r"Volume:\s*([0-9.]+)", data)

    if not match:
        return FALLBACKS["volume"], "Volume unavailable"

    value = round(float(match[1]) * 100)
    muted = "MUTED" in data

    if muted or value == 0:
        level = "muted"
    elif value < 33:
        level = "low"
    elif value < 67:
        level = "medium"
    else:
        level = "high"

    tooltip = f"Volume: {value}%"

    if muted:
        tooltip += " (muted)"

    return f"audio-volume-{level}-symbolic", tooltip


def notifications() -> tuple[str, str]:
    data = run("swaync-client", "-c")

    if not data.isdigit():
        return FALLBACKS["notifications"], "SwayNC unavailable"

    count = int(data)
    icon = "notification-new-symbolic" if count else "notification-symbolic"

    return icon, f"{count} notifications"


MODES = {
    "network": network,
    "volume": volume,
    "notifications": notifications,
}


def main() -> None:
    if len(sys.argv) != 2 or sys.argv[1] not in MODES:
        raise SystemExit(
            f"Usage: icons.py {'|'.join(MODES)}"
        )

    mode = sys.argv[1]
    name, tooltip = MODES[mode]()

    path = resolve_icon(name)

    if path is None:
        path = resolve_icon(FALLBACKS[mode])
        tooltip += f" | Missing icon: {name}"

    if path is None:
        raise SystemExit(f"No available icon for {mode}")

    print(path)
    print(tooltip)


if __name__ == "__main__":
    main()
