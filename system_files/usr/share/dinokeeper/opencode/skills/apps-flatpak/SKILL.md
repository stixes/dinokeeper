---
name: apps-flatpak
description: Installing, updating, removing and configuring desktop (GUI) apps as Flatpaks from Flathub, including app permissions. Use when asked to install or remove an app, or an app can't reach files, devices or the network.
---

# Flatpak apps

Flathub is the only remote. GUI apps install per user, from a per-user Flathub remote:

- Find the ID: `flatpak search <name>`.
- Add the user remote (no-op when present):
  `flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo`.
- Install: `flatpak install --user -y flathub <app-id>`; remove: `flatpak uninstall --user <app-id>`
  (app data stays in `~/.var/app/<app-id>`; `--delete-data` removes it).
- Update: `flatpak update --user -y`.
- `flatpak list --app` shows both user and system installs; the image's system apps come from
  `/usr/share/flatpak/preinstall.d`, managed by the image.

## Permissions

- Inspect: `flatpak info --show-permissions <app-id>`.
- Grant: `flatpak override --user --filesystem=<path> <app-id>` (also `--device=`, `--socket=`,
  `--share=`). Narrowest grant that works: a specific directory over `home`.
- Undo: `flatpak override --user --reset <app-id>`. Flatseal (`com.github.tchx84.Flatseal`) shows
  the same overrides in a GUI.
