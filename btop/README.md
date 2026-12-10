# Btop

Keyboard-first system monitor with a transparent Tokyo Night theme.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `btop/.config/btop/btop.conf` | `~/.config/btop/btop.conf` |
| `btop/.config/btop/themes/tokyo-night.theme` | `~/.config/btop/themes/tokyo-night.theme` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate btop
stow --target="$HOME" --no-folding btop
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete btop
```

## Requirements and usage

Btop and a truecolor terminal. Launch with `btop`. The configuration enables Vim keys and disables mouse interaction; press Shift+H for help (h is navigation) and Shift+K for kill (k is navigation). Consult the in-app help for the installed version's remaining native shortcuts. No separate custom keymap file is present.

## Configuration guide

| Setting | Current value |
| --- | --- |
| Refresh | 2000 ms |
| Panels | CPU, memory, network, processes |
| Theme | tokyo-night, no theme background, square corners |
| Graphs | Braille by default, block CPU, braille network |
| Process sorting | PID, total CPU capacity, memory bytes |
| CPU | Single graph, uptime, average frequency, automatic CPU sensor |
| Disk | fstab-based list, exclude `/boot /boot/efi /efi`, show busy-time statistics |
| Network | Automatic interface selection and scaling |
| Clock | 12-hour AM/PM |
| Persistence | Do not save changes on exit |

The three custom presets select CPU+process, CPU+memory+network, and CPU+network layouts. Btop collects Linux process, CPU, memory, disk and network statistics through its native collectors; the config explicitly disables the slower `/proc/[pid]/smaps` option and uses `/etc/fstab` for disk selection. It does not implement its own collector. Temperature, GPU and battery availability depend on hardware and build support. Disk busy time is not PSI and cannot establish SSD health.

Edit `btop.conf` and `themes/tokyo-night.theme`; restart Btop to apply. For missing graphs, verify terminal font, sensors and permissions. Configured log level is WARNING; the config documents `~/.local/state/btop.log` as the log location. No root privileges are required for normal monitoring.
