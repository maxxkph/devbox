#!/usr/bin/env bash
# desc: interactive one-time setup: gh, git identity, tailscale, agent logins, orca pairing
# Skipped without a terminal or with DEVBOX_NONINTERACTIVE=1. Re-run: devbox setup [--force]
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

if [ "${DEVBOX_NONINTERACTIVE:-0}" = 1 ] || ! { : <>/dev/tty; } 2>/dev/null; then
  log "setup: no terminal, skipped (run: devbox setup)"
  exit 0
fi

STATE="$HOME/.local/state/devbox"; mkdir -p "$STATE"
FORCE="${DEVBOX_FORCE_SETUP:-0}"
done_mark() { touch "$STATE/$1"; }
is_done()   { [ "$FORCE" != 1 ] && [ -e "$STATE/$1" ]; }

ask() { # ask "Question" "default" → echo answer
  local a
  printf '\033[1;36m ?\033[0m %s [%s]: ' "$1" "$2" >/dev/tty
  IFS= read -r a </dev/tty || true
  echo "${a:-$2}"
}
confirm() { # confirm "Question" (default yes)
  local a
  printf '\033[1;36m ?\033[0m %s [Y/n]: ' "$1" >/dev/tty
  IFS= read -r a </dev/tty || true
  [[ ! "$a" =~ ^[Nn] ]]
}
# Run attached to the terminal. Ctrl-C stops the child (e.g. `orca-ide serve`), not this script.
run_tty() {
  local rc=0
  trap ':' INT
  "$@" </dev/tty >/dev/tty 2>&1 || rc=$?
  trap - INT
  return "$rc"
}

# 1. GitHub ------------------------------------------------------------------
if ! gh auth status >/dev/null 2>&1; then
  log "GitHub login: copy the one-time code, open https://github.com/login/device on any device"
  # Prompts off: gh's interactive questions choke on some terminals' escape replies.
  # Device flow still works; git auth is configured below via setup-git.
  run_tty env GH_PROMPT_DISABLED=1 gh auth login --hostname github.com --git-protocol https --web \
    || warn "gh login failed; retry later with: devbox setup"
fi
if gh auth status >/dev/null 2>&1; then
  gh auth setup-git
  ok "gh: $(gh api user --jq .login 2>/dev/null || echo '?')"
fi

# 2. git identity --------------------------------------------------------------
if [ -z "$(git config --global user.name)" ] || [ -z "$(git config --global user.email)" ]; then
  gh_name="$(gh api user --jq '.name // .login' 2>/dev/null || true)"
  gh_mail="$(gh api user --jq '.email // empty' 2>/dev/null || true)"
  if [ -z "$gh_mail" ]; then
    gh_mail="$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"' 2>/dev/null || true)"
  fi
  [ -n "$gh_name" ] || gh_name="$USER"
  name="$(ask 'git user.name' "$gh_name")";  [ -n "$name" ] || name="$gh_name"
  mail="$(ask 'git user.email' "$gh_mail")"; [ -n "$mail" ] || mail="$gh_mail"
  git config --global user.name  "$name"
  git config --global user.email "$mail"
fi
ok "git: $(git config --global user.name) <$(git config --global user.email)>"

# 3. tailscale (vm) -----------------------------------------------------------
if is_vm && have tailscale; then
  if ! tailscale status >/dev/null 2>&1; then
    ts_host="$(ask 'tailscale hostname' "$(hostname)")"
    ts_ssh=""; confirm "enable Tailscale SSH (ssh into this box from your tailnet, no keys)" && ts_ssh="--ssh"
    log "tailscale login (open the URL shown)"
    # shellcheck disable=SC2086
    run_tty $SUDO tailscale up --hostname "$ts_host" $ts_ssh
  fi
  ok "tailscale: $(tailscale ip -4 2>/dev/null | head -1)"
fi

# 4. agent logins -------------------------------------------------------------
agent_login() { # name, cmd...
  local name="$1"; shift
  have "$name" || return 0
  is_done "login-$name" && { ok "$name: logged in (marked)"; return 0; }
  if confirm "log in to $name now"; then
    log "$name: finish login, then exit the agent to continue"
    run_tty "$@" || warn "$name exited with error"
    done_mark "login-$name"
  fi
}
agent_login claude   claude
agent_login codex    codex login --device-auth
agent_login opencode opencode auth login
agent_login agy      agy

# 5. orca (vm) ----------------------------------------------------------------
if is_vm && have orca-ide && tailscale status >/dev/null 2>&1; then
  ip="$(tailscale ip -4 | head -1)"
  if ! is_done orca-pair-desktop && confirm "pair a desktop Orca app now"; then
    log "Orca → Settings → Remote Orca Servers → Add Server → paste URL. Press Ctrl-C here once Connected."
    run_tty orca-ide serve --pairing-address "$ip" --port 6768 || true
    done_mark orca-pair-desktop
  fi
  if ! is_done orca-pair-mobile && confirm "pair Orca Mobile now"; then
    log "Orca Mobile → Pair → scan QR. Press Ctrl-C here once paired."
    run_tty orca-ide serve --pairing-address "$ip" --mobile-pairing --port 6768 || true
    done_mark orca-pair-mobile
  fi
  if ! is_done orca-service && confirm "run Orca as a background service (port 6768)"; then
    run_tty orca-ide serve service install --port 6768 && done_mark orca-service
  fi
  # account add talks to a running Orca, so it comes after the service is up.
  if ! is_done orca-account && have claude && confirm "register claude account with orca"; then
    for _ in 1 2 3 4 5; do orca-ide status --json >/dev/null 2>&1 && break; sleep 2; done
    if run_tty orca-ide account add --agent claude; then done_mark orca-account
    else warn "orca not running? start it (devbox setup → service) then: orca-ide account add --agent claude"; fi
  fi
elif is_vm && have orca-ide; then
  warn "orca: tailscale not logged in, pairing skipped"
fi

ok "setup done (re-run anytime: devbox setup, or devbox setup --force)"
