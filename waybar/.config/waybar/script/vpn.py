#!/usr/bin/env python3

import json
import re
import subprocess


def run(*args):
    return subprocess.run(
        args,
        capture_output=True,
        text=True,
        timeout=2,
        check=True,
    ).stdout.strip()


def emit(text, state, tooltip):
    print(json.dumps({
        "text": text,
        "class": state,
        "tooltip": tooltip,
    }, ensure_ascii=False))


def route_device(address, family):
    routes = json.loads(
        run("ip", "-j", family, "route", "get", address)
    )
    return routes[0].get("dev", "") if routes else ""


def main():
    connections = run(
        "nmcli", "-t",
        "-f", "NAME,TYPE,DEVICE",
        "connection", "show", "--active",
    )

    vpn = None
    kill_switch = None

    for line in connections.splitlines():
        fields = line.rsplit(":", 2)

        if len(fields) != 3:
            continue

        name, kind, device = fields

        if kind == "wireguard" and device == "proton0":
            vpn = (name, device)

        if name == "pvpn-killswitch-perm" and kind == "dummy":
            kill_switch = device

    ipv4 = route_device("1.1.1.1", "-4")
    kill_status = "Active profile" if kill_switch else "Not detected"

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
            f"Route: {device}\n"
            f"Kill switch: {kill_status}\n"
            f"Tunnel connectivity: Not tested",
        )

    elif not vpn and kill_switch and ipv4 == kill_switch:
        emit(
            "󰦝 BLOCKED",
            "blocked",
            "Proton VPN disconnected\n"
            "Permanent kill switch profile active\n"
            f"IPv4 route: {ipv4}\n"
            "Actual traffic blocking: Not tested",
        )

    elif not vpn and not kill_switch:
        emit(
            "󰿆 OFF",
            "off",
            "Proton VPN not detected\n"
            "Permanent kill switch not detected\n"
            f"IPv4 route: {ipv4}",
        )

    else:
        emit(
            "󰒃 CHECK",
            "unknown",
            "Unexpected VPN routing state\n"
            f"IPv4 route: {ipv4}\n"
            f"Kill switch: {kill_status}",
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
