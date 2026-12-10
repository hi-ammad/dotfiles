# Kora Tokyo Night

A small icon overlay inheriting the original Kora theme rather than duplicating it.

[Back to dotfiles](../README.md)

## Files and deployment paths

| Repository source | Destination |
| --- | --- |
| `icons/.icons/kora-tokyonight/index.theme` | See manual setup below |
| `icons/.icons/kora-tokyonight/{apps,mimetypes,places}/` | See manual setup below |
| `icons/.icons/kora-tokyonight/LICENSE` | See manual setup below |
| `icons/.icons/kora-tokyonight/AUTHORS` | See manual setup below |

## Requirements and manual deployment

Install [Kora](https://github.com/bikass/kora) at `~/.icons/kora`. The overlay inherits `kora,breeze,hicolor`; install the fallback themes as needed. The existing installer does not Stow this directory. From the repository root:

```bash
mkdir -p "$HOME/.icons"
if [[ ! -e "$HOME/.icons/kora-tokyonight" && ! -L "$HOME/.icons/kora-tokyonight" ]]; then
    ln -s "$PWD/icons/.icons/kora-tokyonight" "$HOME/.icons/kora-tokyonight"
fi
gtk-update-icon-cache -f -t "$HOME/.icons/kora-tokyonight"
```

Review any existing link before replacing it. GTK/Qt/Rofi settings already request `kora-tokyonight`; for GNOME only, explicitly opting into the theme can be done with `gsettings set org.gnome.desktop.interface icon-theme kora-tokyonight`.

## Architecture and lookup

`index.theme` defines inheritance and icon directory categories. `apps/scalable` includes the Arch launcher icon, `places/scalable` contains folder/location variants and `mimetypes/scalable` contains file-type icons and aliases. Waybar explicitly searches overlay `panel/22` first and original Kora `panel/22` second; missing overlay icons are expected to fall back. The generated `icon-theme.cache` is ignored by Git. No keymaps are defined.

When changing an SVG, keep its aliases and upstream attribution intact. Check broken links with `find ~/.icons/kora-tokyonight/ -xtype l -print` and restart affected apps. Remove only the verified overlay symlink to uninstall; retain the original theme. See the included LICENSE and AUTHORS; the overlay is derived from Kora and carries its upstream license. Do not infer license coverage for unrelated assets.
