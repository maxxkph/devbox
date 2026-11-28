# devbox

Dev environment for remote VMs / agent boxes (OrbStack machine, WSL, cloud VM, devcontainer).
Separate from my workstation dotfiles. Ubuntu, bash. Safe to re-run.

## New machine

Repo is private, so log in to GitHub first:

```bash
sudo apt update && sudo apt install -y git gh
gh auth login                    # GitHub.com → HTTPS → Yes → browser (or github.com/login/device)
gh repo clone <you>/devbox ~/devbox
~/devbox/install.sh
```

Then follow what `devbox doctor` prints (logins, tailscale, Orca pairing).

### OrbStack (Mac)
```bash
orb create --isolated ubuntu orca     # or GUI: Isolate on, SSH agent off, Network isolation off
orb -m orca                           # then the 4 lines above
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
devbox doctor     # what's installed / what still needs manual login
devbox update     # git pull + re-run install
```

## Rules

- Never commit secrets or logins (`~/.gitconfig`, `~/.claude.json`, tokens). Logins are manual, listed by `devbox doctor`.
- Agent-friendly shell: no aliases that shadow standard commands, stock tmux keys.
- Projects pin their own runtimes (`mise.toml`); global config stays minimal.
- Agent instructions/skills/settings: separate step, not yet added.
