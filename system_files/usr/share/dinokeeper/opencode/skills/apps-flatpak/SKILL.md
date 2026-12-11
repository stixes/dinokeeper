---
name: apps-flatpak
description: Installing, updating, removing and configuring desktop (GUI) apps as Flatpaks from Flathub, including app permissions. Use when asked to install or remove an app, or an app can't reach files, devices or the network.
---

# Flatpak apps

Apps come from Flathub, a system-wide remote, and install system-wide like the image's own
(`/usr/share/flatpak/preinstall.d`). Wheel users install and remove system apps without sudo (polkit).

- Find the ID: `flatpak search <name>`.
- Install: `flatpak install -y flathub <app-id>`; remove: `flatpak uninstall -y <app-id>`
  (app data stays in `~/.var/app/<app-id>`; `--delete-data` removes it).
- `flatpak list --app --columns=application,installation` shows where each app is; an app listed
  as `user` is removed with `flatpak uninstall --user -y <app-id>`.
- Update: `flatpak update -y`.

## Permissions

- Inspect: `flatpak info --show-permissions <app-id>`.
- Grant: `flatpak override --user --filesystem=<path> <app-id>` (also `--device=`, `--socket=`,
  `--share=`). Narrowest grant that works: a specific directory over `home`.
- Undo: `flatpak override --user --reset <app-id>`. Flatseal (`com.github.tchx84.Flatseal`) shows
  the same overrides in a GUI.
