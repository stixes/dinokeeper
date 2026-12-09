---
name: tools-brew-distrobox
description: Installing command-line tools with Homebrew, and distro packages inside a distrobox container. Use when asked to install a CLI tool, a library or a package not on Flathub.
---

# CLI tools: brew, then distrobox

## Homebrew

- `brew search <name>`, `brew install <formula>`, `brew uninstall <formula>`, `brew upgrade`.
- Prefix `/home/linuxbrew/.linuxbrew`; no root involved.
- The image may offer bundles as ujust recipes (`ujust --list`, often `setup-*` or `install-*`).

## distrobox

For packages brew lacks: a mutable container sharing the home directory.

- Create once: `distrobox create --yes --name fedora --image registry.fedoraproject.org/fedora-toolbox:$(rpm -E %fedora)`.
- Install inside: `distrobox enter fedora -- sudo dnf install -y <package>` (root inside the box
  only; the host stays untouched).
- Expose to the host: `distrobox enter fedora -- distrobox-export --bin /usr/bin/<tool>` (lands in
  `~/.local/bin`) or `--app <name>` for a GUI app.
- List and remove: `distrobox list`, `distrobox rm <name>`.
