# devbox shell config — managed in the devbox repo, edit there.
# Agent-friendly: no aliases that shadow standard commands (ls, cat, grep, cd, rm...).

export PATH="$HOME/.local/bin:$PATH"
export EDITOR="${EDITOR:-vi}"
export LANG="${LANG:-en_US.UTF-8}"

# mise: runtimes (node) + npm tools (codex)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# history: big, shared across tmux panes
HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# shellcheck disable=SC1091
# fzf keybindings (Ctrl-R, Ctrl-T) if available
[ -r /usr/share/doc/fzf/examples/key-bindings.bash ] && . /usr/share/doc/fzf/examples/key-bindings.bash

# short, non-shadowing aliases
alias ll='ls -alF'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias tm='tmux new-session -A -s main'   # attach or create "main"
