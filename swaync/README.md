# SwayNC

Notification daemon and control center integrated with Waybar and Hyprland.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `swaync/.config/swaync/config.json` | `~/.config/swaync/config.json` |
| `swaync/.config/swaync/style.css` | `~/.config/swaync/style.css` |

## Deploy and remove

From the dotfiles repository root, back up any existing conflicting files first.

```bash
stow --target="$HOME" --no-folding --simulate swaync
stow --target="$HOME" --no-folding swaync
```
To remove only managed links:

```bash
stow --target="$HOME" --no-folding --delete swaync
```

## Requirements and startup

SwayNC, Wayland, systemd user service, libnotify for testing, and the desktop theme. Hyprland starts `swaync.service` through systemd to avoid duplicate instances with D-Bus activation. Notifications arrive via the desktop notification interface; Waybar queries the daemon count using `swaync-client -c`.

## Controls

| Key / action | Result |
| --- | --- |
| Super+Shift+D | Toggle notification center |
| Super+Shift+M | Toggle Do Not Disturb |
| Waybar notification icon click | Toggle center with `swaync-client -t -sw` |
| Clear all | Clear notifications |

The keymaps are defined in Hyprland, not in SwayNC's JSON. The configuration enables SwayNC native keyboard shortcuts; inspect its installed help for defaults. Control center sits top-right on overlay layer, 380×600, covers screen via layer-shell, and has title/DND/notifications widgets. Notification windows are 360px wide with 48px icons; normal timeout 5s, low 3s, critical 0 (no automatic timeout), transition 200ms. Center hides on clear/action. CSS is user-priority and GTK theme is ignored.

## Reload / diagnose

```bash
swaync-client -R
swaync-client -rs
systemctl --user status swaync.service
journalctl --user -u swaync.service -b --no-pager
notify-send 'Notification test' 'SwayNC is responding'
```

Check installed `swaync-client --help` if reload flags differ by version. If duplicate daemon errors occur, use systemd service ownership rather than launching another process. Adjust layout/timeouts in `config.json`, styling in `style.css`, and blur in Hyprland layer rules. Notification contents may be private; do not publish them in logs.
