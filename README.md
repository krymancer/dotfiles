# dotfiles

Managed with [chezmoi](https://chezmoi.io) across:

| Host  | OS                 |
|-------|--------------------|
| rogue | macOS              |
| judy  | Arch Linux         |
| panam | Arch Linux         |
| aurore | Windows 11         |

## Bootstrap a new machine

```sh
# macOS: install Homebrew first (https://brew.sh), then
brew install chezmoi
# Arch Linux
sudo pacman -S chezmoi
# Windows (PowerShell)
winget install --id Git.Git -e
winget install --id GitHub.cli -e
winget install --id twpayne.chezmoi -e
# Reopen PowerShell to refresh PATH

chezmoi init --apply krymancer
```

Run it from a real terminal (or `ssh -t`): paru needs a TTY.

`chezmoi apply` also:

1. installs packages from `packages/` (`Brewfile` on macOS; on Arch Linux `arch.txt`, plus `arch-<hostname>.txt` if one exists; `windows.txt` via winget on Windows),
2. runs `mise install` for everything in `~/.config/mise/config.toml`: runtimes and dev CLIs (node, bun, zig, wrangler, PostHog CLI, Sentry CLI),
3. installs Claude Code, Codex, opencode, Cursor Agent, Grok, Railway (agents mode: CLI + skills + MCP) and, on Linux, Pi if missing,
4. on Linux:
   - enables `sshd`, `tailscaled` and rootless podman (`podman.socket`), and lets the tailnet and the k3s VM through `ufw`,
   - gives systemd user services a full PATH (`~/.config/environment.d/10-path.conf`) so T3 Code finds the provider CLIs and mise runtimes,
   - installs the T3 Code server (nightly) as a user service, with `t3-update.timer` checking for new nightlies every 3 hours (`t3-update-when-idle` waits until no thread is working, because an update restarts the server),
   - logs into XFCE automatically (LightDM autologin) and runs x11vnc,
   - never sleeps (sleep targets masked, lid switch ignored) and stops charging at 80%, since these are always-on, plugged-in laptops.

AI agents never credit themselves in commits or PRs: Claude Code (`attribution`) and Cursor Agent (`attribution.attributeCommitsToAgent/PRsToAgent`) are set by `modify_` scripts that only touch those keys. Codex, Grok, Pi, opencode and T3 Code add no co-author trailers.

Claude Code deletes local transcripts after 30 days by default, so the same script sets `cleanupPeriodDays` to at least 365.

T3 Code telemetry is off everywhere (`T3CODE_TELEMETRY_ENABLED=false`): `~/.config/environment.d/20-t3code.conf` for the Linux user service, `~/.config/fish/conf.d/t3code.fish` for the macOS app (it imports the login shell's environment), and a user environment variable on Windows.

Neovim config lives in its own repo ([config.nvim](https://github.com/krymancer/config.nvim)) and is pulled in via `.chezmoiexternal.toml.tmpl`.

## Windows

Use PowerShell with App Installer (winget). Chezmoi runs the bootstrap scripts with a process-local execution policy override. Winget installs the packages in `packages/windows.txt`. Hex uses its own setup program. Claude Code, Codex, Cursor Agent and Grok use PowerShell installers. npm installs opencode and Railway.

New PowerShell 7 and Windows PowerShell profiles load `~/.config/powershell/profile.ps1`. If you already have a profile, add the line printed by chezmoi. Restart PowerShell after setup. The profile loads optional `ACTUAL_*=value` entries from `~/.actual.env` and selects `~/.kube/config-k3s` when present. Keep both files outside git.

Neovim uses `%LOCALAPPDATA%\nvim`. Fish, Ghostty and Pi are skipped. Run `chezmoi apply` again after fixing any reported installer errors.

## AI agent context

Every AI CLI gets the same global context about this fleet and the homelab, so agents know which machine they are on, where things live and how I work:

- `.chezmoidata/fleet.yaml`: the inventory (workstations, Proxmox hosts, IPs, repo locations). Update it when a machine is added or retired.
- `.chezmoitemplates/agents.md`: the text, rendered to `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md` and, on Linux, `~/.pi/agent/AGENTS.md`.
- `.chezmoitemplates/skill-homelab.md`: a `homelab` skill (debug an app, add a service, Terraform rules) for the same CLIs, loaded only when relevant.

For current infrastructure details, see [Terraform](https://github.com/krymancer/infra/blob/main/terraform/README.md) and the [Kubernetes manifests](https://github.com/krymancer/infra/tree/main/k8s).

## Not in this repo (set up by hand)

- SSH keys (`~/.ssh/id_ed25519`); add the new public key to GitHub and to `dot_config/git/allowed_signers`
- `gh auth login`, and signing in to Claude Code / Codex
- `~/.kube/config-k3s` (copy from the k3s server, or from another machine)
- `~/.vnc/passwd` (`x11vnc -storepasswd`, max 8 characters)
- `sudo tailscale up` (remove the old machine from the Tailscale admin console first, or the new one becomes `<name>-1`)
- T3 Code: `t3 connect --headless` to link it to T3 Connect; after a reinstall, deregister the old environment on the T3 Connect page

## Daily use

```sh
chezmoi edit --apply ~/.config/fish/config.fish   # edit a managed file
chezmoi re-add                                     # pull in edits made directly to target files
chezmoi diff                                       # preview changes
chezmoi update                                     # git pull + apply
chezmoi cd                                         # jump to this repo to commit/push
```
