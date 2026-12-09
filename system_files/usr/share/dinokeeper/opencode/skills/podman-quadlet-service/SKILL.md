---
name: podman-quadlet-service
description: Running a service (web server, database, any daemon) as a rootless podman container managed by systemd through a Quadlet file. Use when asked to install, run or host a server or daemon, or to change, debug or remove one.
---

# Rootless Quadlet services

A server package request (apache2, nginx, postgresql, redis...) becomes a container run by the
owner's systemd user manager. No root involved.

## Create

1. Pick the image by its full name (`docker.io/library/httpd:2.4`): short names prompt for a registry.
2. Write `~/.config/containers/systemd/<name>.container`:

   ```
   [Unit]
   Description=Apache httpd

   [Container]
   Image=docker.io/library/httpd:2.4
   PublishPort=8080:80
   Volume=%h/srv/httpd:/usr/local/apache2/htdocs:Z

   [Service]
   Restart=on-failure

   [Install]
   WantedBy=default.target
   ```

3. `mkdir -p` each host volume directory, then `systemctl --user daemon-reload` and
   `systemctl --user start <name>`.
4. Verify: `systemctl --user status <name>`, then hit the port (`curl -sI http://localhost:8080`).

## Rules of the road

- The unit is generated from the file: `[Install] WantedBy=default.target` starts it at login;
  `systemctl --user enable` fails on generated units.
- Starting at boot without a login needs `loginctl enable-linger` (ask the owner first).
- Rootless containers bind ports from 1024 up. For a low port, ask whether a high one will do.
- Fedora desktops' default firewall zone (`firewall-cmd --get-default-zone`, usually
  FedoraWorkstation) opens 1025-65535, so a published port is reachable from the LAN.
  `PublishPort=127.0.0.1:8080:80` keeps it local.
- Volumes: a dedicated host directory under home with `:Z`; relabelling a shared directory such as
  `~/Documents` breaks other apps' access to it.
- Container name is `systemd-<name>`: `podman logs systemd-<name>`, `journalctl --user -u <name>`.
- Image updates: `AutoUpdate=registry` under `[Container]` plus
  `systemctl --user enable --now podman-auto-update.timer`.

## Remove

`systemctl --user stop <name>`, delete the `.container` file, `systemctl --user daemon-reload`.
The volume directory and image stay until removed (`podman rmi <image>`).
