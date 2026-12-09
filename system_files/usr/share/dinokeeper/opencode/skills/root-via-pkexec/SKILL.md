---
name: root-via-pkexec
description: Running a command as root with the owner's approval through pkexec and GNOME's password dialog. Use for anything that needs root - editing /etc, system services, OS updates, files outside the home directory.
---

# Root via pkexec

`pkexec <command>` runs one command as root after GNOME's password dialog, which names the command.
Every call asks again; the owner approves each one. It needs the desktop session, so over SSH it
fails.

## Without pkexec

On Universal Blue images polkit lets the owner (group `wheel`, local session) do these without a
password; run the tool directly:

- system Flatpaks: `flatpak install|uninstall --system`
- network: `nmcli`
- firewall: `firewall-cmd` (add `--permanent` and run `firewall-cmd --reload`)
- `bootc`/`rpm-ostree status` and `rpm-ostree upgrade`

## Writing a root-owned file

pkexec starts with a clean environment (`PATH=/usr/sbin:/usr/bin:/sbin:/bin`, no shell around
the command), so redirects and pipes stay on the owner's side:

1. Copy the current file into the workspace as the backup: `cp /etc/hosts ./backup/hosts.YYYY-MM-DD`
   (or `pkexec cat /etc/x > ./backup/x.YYYY-MM-DD` when it isn't readable).
2. Write the new version in the workspace and show the owner the diff.
3. Install it: `pkexec install -m 0644 "$PWD/staged/hosts" /etc/hosts` (keep the original mode and
   owner; `stat` shows them). Appending a line: `printf '%s\n' '10.0.0.5 nas' | pkexec tee -a /etc/hosts`.
4. Record the backup path in the `CHANGES.md` undo line.

`/usr/etc` holds the image's default `/etc`; `ujust check-local-overrides` lists what differs.

## Exit codes

- 126: the owner cancelled the dialog. Stop and ask; a retry pops the dialog again unasked.
- 127: authentication failed or no polkit agent (no desktop session).
