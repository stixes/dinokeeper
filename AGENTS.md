# AGENTS.md

`dinokeeper`: a sysadmin agent (opencode config, skills, plugins, launcher, bluefin-mcp) shipped as an OCI layer for Universal Blue images. CI publishes `ghcr.io/stixes/dinokeeper:latest`; images include it with `COPY --from` (README.md).

## Layout

```
Containerfile                     # bluefin-mcp Go stage -> FROM scratch with /system_files
system_files/usr/share/dinokeeper/
  opencode/                       # OPENCODE_CONFIG_DIR: opencode.json, agents/, skills/, plugins/
  dinokeeper.just                 # ujust recipes, imported by an image's 60-custom.just
system_files/usr/libexec/dinokeeper/
  agent-env                       # launcher: isolated opencode, user XDG dirs kept for commands
  selftest                        # fixed checks inside an image (no model)
tests/consumer.Containerfile      # Universal Blue base + the layer, as an including image builds it
tests/selftest.sh                 # runs selftest in an image with the host's Homebrew opencode
tests/eval.sh tests/eval/         # behaviour evals: scenario prompt + setup + check, live model, fake commands
.github/workflows/build.yml       # PR: lint, build, selftest. main: also push and attest
```

## Rules

- The paths under `/usr/share/dinokeeper`, `/usr/libexec/dinokeeper`, `host.md` and the recipe name are the interface images depend on; changing one is a breaking change, called out in the commit message.
- The layer stays image-agnostic: nothing names a specific image or person. Facts about one image go in that image's `/usr/share/dinokeeper/host.md`.
- This repo is public. Commits, files, test fixtures and eval scenarios carry no personal data: no real hostnames, home paths, emails other than the noreply one, or tokens.
- Check with `just lint`, `just fmt-check` and, after `just test-image`, `just selftest`. Changes to `opencode/` also get `just eval -n 3`; it stays out of CI because it spends free-model requests.
- Eval prompts that change something carry the owner's consent ("Go ahead without asking me first"): the agent rightly asks before changes, and a one-shot run cannot answer.
- The bluefin-mcp commit in `Containerfile` is bumped by hand; Dependabot bumps the Go image and the Actions pins.
- Changes land on `main` directly (admin bypass of the `build` ruleset). Others contribute through fork PRs only, merged by hand.
- Commit as `Jesper Mathiassen <1520848+stixes@users.noreply.github.com>`, set in repo-local git config. Confirm `git config user.email` shows it before every commit.
- GitHub operations run as `stixes`: `GH_TOKEN=$(gh auth token -u stixes) gh ...`.
