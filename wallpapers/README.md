# Wallpapers

Optional local wallpaper used by Hyprpaper and Hyprlock.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `wallpapers/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png` | `~/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate wallpapers
stow --target="$HOME" --no-folding wallpapers
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete wallpapers
```

## Asset and configuration

The single listed image is `Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png`. Stow links it under the same path in the home directory. `hypr/.config/hypr/hyprpaper.conf` selects it with a fallback monitor (empty name), `fit_mode=cover`, IPC enabled, splash disabled, timeout 300, random-shuffle and nonrecursive setting. Because the configured path is a single file, do not promise a multi-image slideshow.

## Change wallpaper

Copy your own licensed image into the repository's wallpaper tree (or use a local image outside the repository), edit `path` in the Hyprpaper configuration, and restow if the file structure changes. Restart Hyprpaper in the desktop session or use the IPC commands supported by the installed version. Verify the asset before restarting:

```bash
readlink -f "$HOME/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png"
test -r "$HOME/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png"
```

No wallpaper-switching keymap or script appears in the current extract. **Redistribution permission for the included image has not been established.** The original image is excluded from Git. Users may supply their own permitted image at the configured path. File existence does not prove copyright permission. The installer generates a 1920 × 1080 solid Tokyo Night fallback wallpaper when the local image is absent. Existing readable wallpapers are preserved.
