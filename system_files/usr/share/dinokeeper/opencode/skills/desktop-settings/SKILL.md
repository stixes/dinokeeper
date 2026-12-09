---
name: desktop-settings
description: Changing desktop settings on GNOME or KDE Plasma - appearance, input, power, keyboard shortcuts, extensions and widgets, per-user config files and user services. Use when asked to change how the desktop looks or behaves, or a setting under ~/.config.
---

# Desktop settings

`echo "${XDG_CURRENT_DESKTOP}"` tells which desktop runs: GNOME (Bluefin, Bazzite's GNOME images)
or KDE (Aurora, most Bazzite images).

## GNOME: gsettings and dconf

- Find the key: `gsettings list-recursively <schema> | grep -i <word>`
  (`org.gnome.desktop.interface`, `.wm.preferences`, `.peripherals.*`, `org.gnome.settings-daemon.plugins.*`).
- Record the current value (`gsettings get <schema> <key>`) for the undo, then
  `gsettings set <schema> <key> <value>`. Example: `gsettings set org.gnome.desktop.interface color-scheme prefer-dark`.
- Undo: set the recorded value, or `gsettings reset <schema> <key>` to return to the image's default.
- Keys without a schema (extension settings): `dconf read|write /org/gnome/shell/extensions/...`.
- Extensions: `gnome-extensions list --enabled`, `gnome-extensions enable|disable <uuid>`; new ones
  install through the Extension Manager app (`com.mattjakeman.ExtensionManager`).

## KDE Plasma: kreadconfig6 and kwriteconfig6

- Settings live in INI files under `~/.config` (`kdeglobals`, `kwinrc`, `plasmarc`, `kcminputrc`...).
- Record the current value for the undo, then write:
  `kreadconfig6 --file kdeglobals --group General --key ColorScheme`,
  `kwriteconfig6 --file <file> --group <group> --key <key> <value>`.
- Themes apply through their tools: `plasma-apply-colorscheme --list-schemes`,
  `plasma-apply-colorscheme BreezeDark`, `plasma-apply-lookandfeel --list`.
- Some settings take effect only after the app restarts or the owner logs in again; say so.

## Config files and user services

- Before editing a file under `~/.config`, copy it to `./backup/<name>.YYYY-MM-DD` in the workspace.
- User services: `systemctl --user enable --now|disable --now <unit>`; own units go in
  `~/.config/systemd/user/` followed by `systemctl --user daemon-reload`.
