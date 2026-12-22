# dinokeeper

A sysadmin agent for [Universal Blue](https://universal-blue.org/) images (Bluefin, Aurora, Bazzite and images built on them), installed as a signed system extension that updates independently of the OS, or included in an image as a layer. `dinokeeper` (or `ujust invoke-dinokeeper`) opens [opencode](https://opencode.ai) with a `sysadmin` agent that administers the machine the Universal Blue way:

1. user settings (GNOME or KDE), `~/.config`, user services
2. apps as system-wide Flatpaks; CLI tools from Homebrew or a distrobox
3. services as rootless podman Quadlets ("install apache2" becomes a container)
4. root only through `pkexec`, approved in the desktop's password dialog
5. what has to live in `/usr`: a proposed change to the image; `rpm-ostree` layering only when the owner insists

```bash
dinokeeper                                  # open the agent (or: ujust invoke-dinokeeper)
dinokeeper install apache2 on port 8080     # open it on a first prompt
```

## What is in the agent

`/system_files` of the image `ghcr.io/stixes/dinokeeper`:

- `/usr/share/dinokeeper/opencode/`: opencode config, the `sysadmin` agent, skills per area, and two plugins: a 200-line cap on the agent's `MEMORY.md`, and handing the user's XDG dirs back to the agent's commands.
- `/usr/libexec/dinokeeper/agent-env`: the launcher. opencode runs isolated from the user's own opencode setup: config from `/usr`, its data, state and cache under `~/.local/share/dinokeeper/opencode`.
- `/usr/bin/dinokeeper`: the command that opens it; `/usr/share/dinokeeper/dinokeeper.just`: the same as the `invoke-dinokeeper` recipe.
- `/usr/bin/bluefin-mcp`: [bluefin-mcp](https://github.com/projectbluefin/bluefin-mcp) (Apache-2.0) at a pinned commit, the agent's MCP server.
- `/usr/libexec/dinokeeper/selftest`: fixed checks of all the above inside an image.

opencode itself comes from Homebrew; the recipe installs it when missing.

## Including it in an image

### As a system extension

The image ships a small bootstrap (`/bootstrap` of the same image); the agent itself is a [systemd-sysext](https://www.freedesktop.org/software/systemd/man/latest/systemd-sysext.html) in `/var/lib/extensions/dinokeeper`, read-only over `/usr`, updated without rebuilding the image or rebooting:

```dockerfile
COPY --from=ghcr.io/stixes/dinokeeper:latest@sha256:<digest> /bootstrap /
RUN echo 'import "/usr/share/dinokeeper/sysext.just"' >> /usr/share/ublue-os/just/60-custom.just && \
    systemctl enable dinokeeper-install.service
```

- `dinokeeper-install.service` installs the extension at boot, once; `ujust remove-dinokeeper` removes it and keeps it removed until `ujust install-dinokeeper`.
- `ujust update-dinokeeper` updates it to the latest release.
- `/usr/libexec/dinokeeper/sysext` pulls with `skopeo` and accepts only images signed with dinokeeper's key (`/usr/share/dinokeeper/trust/`), whatever the host's own `policy.json` says.

### On a stock image

On an image without the bootstrap, such as stock Bazzite, Aurora or Bluefin, `install.sh` installs the bootstrap as a second system extension (`dinokeeper-bootstrap`) and then the agent:

```bash
curl -fsSL https://raw.githubusercontent.com/stixes/dinokeeper/main/install.sh | sudo bash
sudo /usr/libexec/dinokeeper/sysext install    # update
sudo /usr/libexec/dinokeeper/sysext remove     # remove both extensions
```

### As a layer

The agent baked into the image, updated with it:

```dockerfile
COPY --from=ghcr.io/stixes/dinokeeper:latest@sha256:<digest> /system_files /
RUN echo 'import "/usr/share/dinokeeper/dinokeeper.just"' >> /usr/share/ublue-os/just/60-custom.just
```

Either way, pin the digest and let Dependabot or Renovate bump it. Optionally add `/usr/share/dinokeeper/host.md`: facts about your image the agent should know, such as its source repo and layout, so it can propose image changes there.

## The owner's workspace

The OS ships the agent; the owner customises it in `~/.local/share/dinokeeper/workspace`, the agent's working directory:

- `MEMORY.md`: the agent's memory across sessions, at most 200 lines, compacted by the agent
- `AGENTS.md`: the owner's own rules, e.g. "never layer packages"
- `opencode.json` or `/connect`: other providers and models
- `.opencode/skills/`: local skills
- `CHANGES.md`: every change the agent made, with how to undo it

The agent edits only `MEMORY.md`, `CHANGES.md` and its scratch folders unasked; changes to the owner's files ask first.

## Safety model

- Every shell command and file edit asks first, except a short list of read-only commands (`journalctl`, `systemctl status`, `flatpak list`...); redirects to files always ask.
- `sudo` and `su` are blocked; root goes through `pkexec`, so each root command shows the desktop's password dialog naming the command.
- Polkit on Universal Blue lets a local admin do some things without a password (rpm-ostree, system Flatpaks, firewall, NetworkManager), so opencode's permission prompts are the gate for those.
- An owner who trusts the agent turns the prompts off in opencode's settings: Session → Permissions → auto accept (saved per user in `~/.local/share/dinokeeper/opencode/config/opencode/cli.json`). `sudo` and `su` stay blocked and `pkexec` still shows its password dialog; the polkit actions above and deleting the owner's files then run unasked.

The default model is opencode's free Big Pickle: no account needed, but its provider may use the data during the free period, and opencode's free models share a usage limit ("Free usage limit reached"). The agent sends command output and config files to the model; connect another provider with `/connect` for anything sensitive or when the limit is hit.

## Development

```bash
just build                    # the layer, localhost/dinokeeper:latest
just test-image               # Bluefin with the layer; just test-image ghcr.io/ublue-os/bazzite:stable
just selftest                 # fixed checks, no model
just eval -n 3                # behaviour evals with a live model, local only
just lint fmt-check
```

`just eval` runs each `tests/eval/<scenario>` prompt in a throwaway container of the test image, using this working tree's files, with logging fakes for `pkexec`, `sudo`, `rpm-ostree`, `bootc`, `flatpak`, `brew`, `gsettings` and friends, and grades the calls, files and answer; a provider error such as the free-usage limit is reported as a model error, not graded. It stays out of CI because it spends free-model requests.

## Status

Working and in daily use on a Bluefin DX image; parked, no active development. Known gaps:

- Updates are manual (`ujust update-dinokeeper`); an update timer like the OS image's is planned.
- `install.sh` and the selftest support Bazzite, but neither has run on a stock Bazzite install yet.
- The evals run on opencode's free models only; a run against a smaller paid model would give a baseline that the free-usage limit can't interrupt.

## License

[Apache-2.0](LICENSE).
