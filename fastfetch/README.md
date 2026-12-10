# Fastfetch

MACHINE / 01 system summary with a custom image and two usage meters.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `fastfetch/.config/fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |
| `fastfetch/.config/fastfetch/logos/machine-01.png` | `~/.config/fastfetch/logos/machine-01.png` |
| `fastfetch/.config/fastfetch/logos/machine-01.svg` | `~/.config/fastfetch/logos/machine-01.svg` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate fastfetch
stow --target="$HOME" --no-folding fastfetch
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete fastfetch
```

## Requirements and usage

Fastfetch, a terminal supporting Kitty graphics for the image, awk and df. Run `fastfetch`. Bash shows it at normal interactive startup; Tmux uses the built-in Arch logo when invoked through the wrapper. Quick-terminal and Tmux startup banners are suppressed by Bash conditions.

## Data sources

| Module | Source / output |
| --- | --- |
| 01 System | Fastfetch OS collector |
| 02 Kernel | Kernel release collector |
| 03 Compositor | Native WM detection |
| 04 Processor | CPU name |
| 05 Graphics | GPU name |
| 06 Display | Resolution and refresh rate |
| 07 Terminal | Terminal detection |
| 08 Uptime | System uptime |
| RAM | `/proc/meminfo`: `(MemTotal-MemAvailable)/MemTotal × 100` |
| SSD | `df -P /`: root filesystem Use% |

Both custom meters round to a percentage and draw 20 squares. The SSD label does not represent device health, wear or throughput. The first eight modules use Fastfetch's own platform collectors rather than repository scripts.

## Customize

`config.jsonc` defines logo, separators, modules and color output. `logos/machine-01.png` is the active image (30 columns × 16 rows); the SVG is a companion asset. Both custom logo assets are excluded from Git because their redistribution rights have not been established. Change `logo.source` for a different image, or use a built-in logo:

```bash
fastfetch --logo-type builtin --logo arch
command fastfetch
```

The latter bypasses the Bash function. Re-run after editing the file. No application keymaps are defined.
