# devbox

Dev environment for remote VMs / agent boxes (OrbStack machine, WSL, cloud VM, devcontainer).
Separate from my workstation dotfiles. Ubuntu, bash. Safe to re-run.

## New machine

```bash
curl -fsSL https://raw.githubusercontent.com/maxxkph/devbox/main/bootstrap.sh | sh -s --
```

That's it. It installs git, clones this repo to `~/devbox`, runs `install.sh`, then asks you through the one-time setup:
GitHub login → git name/email (prefilled from GitHub) → Tailscale login (+ optional Tailscale SSH) → agent logins → Orca account + desktop/phone pairing → Orca background service.

Pass install args after `--`: `... | sh -s -- --skip orca`. Non-interactive (CI/cloud-init): `DEVBOX_NONINTERACTIVE=1`.

### OrbStack (Mac)
```bash
orb create --isolated ubuntu orca     # GUI: Isolate on, SSH agent off, Network isolation off
orb -m orca                           # then the curl line above
```

## Profiles

| Profile | When | Extra |
|---|---|---|
| `vm` | systemd running (OrbStack, WSL2, VMs) | tailscale, orca-ide, linger |
| `container` | no systemd (devcontainer, Codespaces) | — |

Auto-detected. Force with `./install.sh --profile container`.

## What gets installed

| Step | What |
|---|---|
| `apt` | git, curl, build-essential, jq, ripgrep, fd, fzf, tree, tmux, htop, python3 |
| `tailscale` | tailscale + tailscaled service (vm) |
| `gh` | GitHub CLI (official apt repo) |
| `mise` | mise → node LTS, codex (`home/.config/mise/config.toml`) |
| `agents` | claude, opencode, agy (`DEVBOX_AGENTS="claude agy"` to pick) |
| `orca` | latest orca-ide .deb for this arch (vm; pin with `ORCA_VERSION=`) |
| `services` | `loginctl enable-linger` so user services run without login (vm) |
| `dotfiles` | links below |
| `setup` | interactive logins + pairing (skipped without a terminal; re-run `devbox setup`) |

Run a subset: `./install.sh --only apt,dotfiles` · skip: `--skip orca` · list: `--list`

## What gets linked

| Repo | → Home | Notes |
|---|---|---|
| `home/.bashrc.d/devbox.sh` | `~/.bashrc.d/devbox.sh` | `~/.bashrc` gets a loader block, not replaced |
| `home/.tmux.conf` | `~/.tmux.conf` | stock keys |
| `home/.config/git/devbox.gitconfig` | `~/.config/git/devbox.gitconfig` | added via `include.path`; `~/.gitconfig` stays local |
| `home/.config/mise/config.toml` | `~/.config/mise/config.toml` | global tools |
| `bin/devbox` | `~/.local/bin/devbox` | helper |

`~/.profile` gets a PATH block (`~/.local/bin` + mise shims) so `bash -lc` from agents finds tools.
Existing files are moved to `*.bak.<timestamp>`, never deleted.

## Daily

```bash
devbox doctor          # what's installed / logged in
devbox setup           # finish/redo logins + pairing (--force re-asks everything)
devbox update          # git pull + re-run install
```

## Rules

- Public repo: never commit secrets or logins (`~/.gitconfig`, `~/.claude.json`, tokens). Logins happen in `devbox setup`, stored only on the machine.
- Agent-friendly shell: no aliases that shadow standard commands, stock tmux keys.
- Projects pin their own runtimes (`mise.toml`); global config stays minimal.
- Agent instructions/skills/settings: separate step, not yet added.
