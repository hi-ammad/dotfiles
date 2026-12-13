#!/usr/bin/env python3

import json
import os
import re
import subprocess
import tempfile
import time
from pathlib import Path


def run(*args):
    return subprocess.run(
        args,
        capture_output=True,
        text=True,
        timeout=2,
        check=True,
        env={**os.environ, "LC_ALL": "C"},
    ).stdout.strip()


def emit(text, state, tooltip):
    print(json.dumps({
        "text": text,
        "class": state,
        "tooltip": tooltip,
    }, ensure_ascii=False))


def route_device(address, family):
    try:
        routes = json.loads(
            run("ip", "-j", family, "route", "get", address)
        )
        return routes[0].get("dev", "") if routes else ""
    except subprocess.CalledProcessError:
        return ""


def query_kill_switch_mode():
    try:
        config = run("protonvpn", "config", "list")
        match = re.search(
            r"^\s*kill-switch\s+(\S+)",
            config,
            re.MULTILINE,
        )
        if match:
            return match.group(1).lower()
    except (OSError, subprocess.SubprocessError):
        pass

    return "unknown"



def kill_switch_mode():
    runtime = os.environ.get("XDG_RUNTIME_DIR")
    if not runtime:
        return query_kill_switch_mode()

    cache_dir = Path(runtime) / "spectral-waybar"
    cache = cache_dir / "vpn-kill-switch.json"

    try:
        data = json.loads(cache.read_text())
        age = time.monotonic() - data["timestamp"]

        if 0 <= age < 60:
            return data["mode"]
    except (OSError, ValueError, KeyError, TypeError):
        pass

    mode = query_kill_switch_mode()

    try:
        cache_dir.mkdir(mode=0o700, parents=True, exist_ok=True)

        with tempfile.NamedTemporaryFile(
            mode="w",
            dir=cache_dir,
            delete=False,
        ) as handle:
            json.dump({
                "timestamp": time.monotonic(),
                "mode": mode,
            }, handle)
            temporary = handle.name

        os.replace(temporary, cache)
    except OSError:
        pass

    return mode


def main():
    connections = run(
        "nmcli", "-t",
        "-f", "NAME,TYPE,DEVICE",
        "connection", "show", "--active",
    )

    vpn = None
    kill_devices = set()

    for line in connections.splitlines():
        fields = line.rsplit(":", 2)

        if len(fields) != 3:
            continue

        name, kind, device = fields

        if kind == "wireguard" and device == "proton0":
            vpn = (name, device)

        if name in {
            "pvpn-killswitch",
            "pvpn-killswitch-perm",
            "pvpn-routed-killswitch",
        } and device:
            kill_devices.add(device)

    ipv4 = route_device("1.1.1.1", "-4")
    mode = kill_switch_mode()

    kill_status = {
        "standard": "Standard (enabled)",
        "permanent": "Permanent (enabled)",
        "off": "Disabled",
    }.get(mode, mode.capitalize())

    details = (
        f"Kill switch: {kill_status}\n"
        f"Kill switch profile: "
        f"{'Detected' if kill_devices else 'Not detected'}\n"
        f"IPv4 route: {ipv4 or 'Unavailable'}"
    )

    if vpn and ipv4 == vpn[1]:
        server, device = vpn

        match = re.search(r"\b([A-Z]{2})#\d+", server)
        region = match.group(1) if match else "VPN"

        emit(
            f"󰒃 {region}",
            "connected",
            f"Proton VPN\n"
            f"Server: {server}\n"
            f"Protocol: WireGuard\n"
            f"{details}\n"
            f"Tunnel connectivity: Not tested",
        )

    elif not vpn and ipv4 in kill_devices:
        emit(
            "󰦝 BLOCKED",
            "blocked",
            f"Proton VPN disconnected\n"
            f"{details}\n"
            f"Actual traffic blocking: Not tested",
        )

    elif not vpn and not kill_devices and ipv4:
        emit(
            "󰿆 OFF",
            "off",
            f"Proton VPN disconnected\n"
            f"{details}\n"
            f"Traffic may bypass VPN",
        )

    else:
        emit(
            "󰒃 CHECK",
            "unknown",
            f"Unexpected VPN routing state\n"
            f"{details}",
        )


if __name__ == "__main__":
    try:
        main()
    except Exception:
        emit(
            "󰒃 ?",
            "unknown",
            "Unable to determine local VPN state",
        )
