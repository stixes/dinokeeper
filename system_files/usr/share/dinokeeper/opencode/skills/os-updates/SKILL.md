---
name: os-updates
description: The OS image - checking, applying and rolling back updates, staged and rollback deployments, reboots. Use when asked about updates, the OS version, what changed after an update, or to roll back.
---

# OS updates (bootc)

The OS is a container image; `rpm-ostree status` names it. Universal Blue's `uupd.timer` updates it,
Flatpaks and brew in the background; an update applies at the next reboot.

- State: `rpm-ostree status` (booted, staged, rollback images and digests; `bootc status` needs
  root), or the `bluefin` MCP tools
  `get_system_status`, `check_updates`.
- Update now: `pkexec bootc upgrade`, then reboot when the owner agrees (`systemctl reboot`).
- Roll back: `pkexec bootc rollback`; the previous image boots next time.
- Keep a deployment from cleanup: `pkexec ostree admin pin <index>` (index from `rpm-ostree status`).
- Switching to another image changes the whole OS: only on the owner's explicit request, and with
  `pkexec bootc switch --enforce-container-sigpolicy <image>`.
