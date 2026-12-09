---
name: image-change
description: Getting something into the OS itself (/usr) - host packages, kernel modules, system daemons, image-wide defaults - by drafting an image change, or by layering a package when the owner insists. Use when a task needs something installed into /usr, the owner asks for dnf or rpm-ostree, or asks to make a change part of the image.
---

# Changing the OS

The OS is a container image, so the first answer is a change to that image; layering is the
fallback the owner may insist on.

## An image change

When the image is the owner's own, its source repo and layout are in your instructions (the
image's facts); otherwise `/usr/share/ublue-os/image-info.json` names the image, and the change
becomes a custom image built on it (Universal Blue's image-template). Write the proposal to
`./image-changes/YYYY-MM-DD-<slug>.md` in the workspace: why it can't be done per user, the files
to change, the diff. The owner applies it; their CI builds the image, and the next update brings it
in (skill `os-updates`).

## Layering, when the owner insists

`dnf` cannot change the host: `/usr` is read-only. `rpm-ostree install` layers RPMs on top of the
image instead. Before layering, tell the owner what it costs: every update then rebuilds the
layer, and a layered package can block updates when the image changes under it. Once they choose it:

- `rpm-ostree install <package>` (polkit allows it without a password); it applies at the next
  reboot, or `--apply-live` to use it now.
- Undo: `rpm-ostree uninstall <package>`; `rpm-ostree reset` drops every layered package.
- `rpm-ostree status` lists what is layered (`LayeredPackages`).
