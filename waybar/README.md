# Waybar

Spectral Identity status bar: compact Roman workspaces, audio visualization, adaptive identity and system reactors.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `waybar/.config/waybar/config.jsonc` | `~/.config/waybar/config.jsonc` |
| `waybar/.config/waybar/script/cava.conf` | `~/.config/waybar/script/cava.conf` |
| `waybar/.config/waybar/script/cava.sh` | `~/.config/waybar/script/cava.sh` |
| `waybar/.config/waybar/script/vpn.py` | `~/.config/waybar/script/vpn.py` |
| `waybar/.config/waybar/script/icons.py` | `~/.config/waybar/script/icons.py` |
| `waybar/.config/waybar/script/metrics.py` | `~/.config/waybar/script/metrics.py` |
| `waybar/.config/waybar/script/reactor.py` | `~/.config/waybar/script/reactor.py` |
| `waybar/.config/waybar/script/sampling.py` | `~/.config/waybar/script/sampling.py` |
| `waybar/.config/waybar/style.css` | `~/.config/waybar/style.css` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate waybar
stow --target="$HOME" --no-folding waybar
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete waybar
```

## Requirements

Waybar with Hyprland modules, Hyprland, Python 3 standard library, Bash, CAVA with PulseAudio-compatible input (PipeWire-Pulse), NetworkManager (`nmcli`), WirePlumber (`wpctl`), SwayNC, pacman-contrib (`checkupdates`), Rofi, Kora and overlay icons, Maple Mono NF. No pip dependencies are used. The bar starts from Hyprland autostart.

## Layout

Top layer, top position, 36px high, zero margin and module spacing, fixed center. Left: Arch launcher, workspaces I–V, focused application class/icon, CAVA. Center: identity. Right: resource gauges, temperature, VPN, network, volume, notifications and clock. `style.css` is responsible for geometry, colors and fonts; `config.jsonc` sets module placement, commands and intervals.

## Data extraction and intervals

| Module | Source / processing | Refresh |
| --- | --- | --- |
| Launcher | Static SVG path under `~/.icons/kora-tokyonight/apps/scalable/archlinux.svg` | No explicit interval |
| Workspaces | Hyprland native state, I–V persistent | Native events |
| Focused window | Hyprland class and icon, class rewrite for Ghostty/LibreWolf/Neovim | Native events |
| CAVA | Pulse input source auto; ASCII 0–7 values → colored glyphs | 20 FPS; deduplicated frames |
| Identity | `metrics.py identity`: CPU/RAM/temp/root disk/routes/uptime/update count | 2s loop; 3s restart |
| CPU | `reactor.py cpu`: deltas of aggregate `/proc/stat` ticks | 2s |
| RAM | `reactor.py ram`: `/proc/meminfo` available and total | 5s |
| Disk | `reactor.py disk`: `shutil.disk_usage("/")` | 60s |
| Temperature | `metrics.py temp`: named CPU sensors in `/sys/class/hwmon` | 5s |
| Network | `icons.py network`: `nmcli device status`, Wi-Fi signal without rescan | 5s |
| Volume | `icons.py volume`: `wpctl get-volume @DEFAULT_AUDIO_SINK@` | 2s |
| Notifications | `icons.py notifications`: `swaync-client -c` | 2s |
| VPN | NetworkManager, IPv4 route and Proton VPN CLI configuration | 5s; configuration cached for 60s |
| Clock | Local system clock, 12-hour AM/PM; calendar tooltip | 30s |

## Script internals

- `sampling.py`: validates `/proc/stat` and `/proc/meminfo`; CPU busy percentage uses aggregate tick deltas and treats idle+iowait as idle. RAM usage = 100 × (1 − MemAvailable/MemTotal).
- `reactor.py`: computes CPU/RAM/root filesystem usage; disk gauge uses `ceil(100 × used/(used+free))`. Generates 56×22 SVG gauges and tooltips. Runtime directory is `${XDG_RUNTIME_DIR:-$HOME/.cache}/spectral-waybar/reactor`. Per-mode flock serializes writes; temporary file + atomic replace protects readers. CPU state includes ticks and monotonic timestamp; stale state falls back to a 150ms sample. Two alternating SVG slots per mode keep the cache bounded. Unchanged SVG content reuses the current slot. Invalid data produces N/A.
- `metrics.py`: emits JSON text, tooltip and class. Identity label contains Arche BTW, Linux, uptime and adaptive status. Background `checkupdates` runs immediately and every 900s with 90s timeout. It reads default IPv4/IPv6 routes, not internet reachability. Sensor names are k10temp, coretemp, zenpower and cpu_thermal; highest available input is shown. Unknown sensors are not replaced by GPU or disk values.
- `vpn.py`: reports VPN country, disconnected and uncertain states using NetworkManager and IPv4 routing. Kill-switch configuration is cached for 60 seconds in the user runtime directory. The indicator does not independently test tunnel connectivity or traffic blocking.
- `icons.py`: prefers custom Kora panel/22, falls back to original Kora panel/22. Subprocesses have a 2s timeout and C locale. Wi-Fi signal thresholds are 75/50/25%; volume thresholds are 33/67%, with separate mute and unavailable states; notification count controls icon choice. Commands failing return fallback states.
- `cava.conf`: 10 bars, 20 FPS, automatic sensitivity, Pulse input, raw ASCII output to stdout, `;` bar delimiter, newline frames. `cava.sh` maps values to eight glyph heights and blue/cyan/purple groups; prints only complete changed frames.

## Adaptive status priority

| Order | Status | Condition |
| --- | --- | --- |
| 1 | Hot | CPU temperature ≥85°C |
| 2 | Disk Low | Root free space <10% |
| 3 | RAM High | RAM ≥85% for 3 consecutive samples |
| 4 | CPU High | CPU ≥85% for 3 consecutive samples |
| 5 | Offline | No detected default route |
| 6 | N Updates | Nonzero repository update count |
| 7 | Checking / Updates N/A | Update result not yet available |
| 8 | Healthy | No listed issue and known zero updates |

Healthy refers only to these monitored metrics; it is not a disk SMART, GPU, security or internet health check. GPU utilization and system pressure are outside this status logic. Update counts exclude AUR packages.

## Interactions

| Control | Action |
| --- | --- |
| Arch icon | Rofi app launcher |
| Workspace click | Activate workspace; scrolling disabled |
| Volume click | Toggle default sink mute |
| Volume scroll up/down | ±5%, increase capped at 100% |
| Notification click | Toggle SwayNC center |
| Clock hover | Date and month calendar |

Global shortcuts are documented in [Hyprland](../hypr/README.md).

## Customize and troubleshoot

Edit `config.jsonc` for intervals and layout; `style.css` for styling; script colors/thresholds in the relevant Python or shell file. Preserve bounded polling and do not make `checkupdates` run every 2s. Reload and inspect module output:

```bash
pkill -USR2 -x waybar
python3 -B ~/.config/waybar/script/metrics.py temp
python3 -B ~/.config/waybar/script/reactor.py cpu
python3 -B ~/.config/waybar/script/icons.py network
wpctl get-volume @DEFAULT_AUDIO_SINK@
swaync-client -c
```

`metrics.py identity` and `cava.sh` are streaming commands; stop with Ctrl+C when testing interactively. A missing image can be a theme path problem; an N/A gauge can indicate a missing/invalid data source. Cache files are runtime artifacts, not repository data. No fixed CPU savings are guaranteed; test comparable workloads.
