# shell/common.sh - Cross-platform shell environment & aliases (bash + zsh)

# PATH (prepend ~/.local/bin if not already present)
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# Default editor
if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
  export VISUAL="nvim"
fi

# Navigation & listing
alias ..='cd ..'
alias ...='cd ../..'
alias ll='ls -alF'
alias la='ls -A'

# Editor
alias v='nvim'
alias vi='nvim'

# Git shortcuts
alias gs='git status -sb'
alias gd='git diff'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate -n 20'

# Tmux shortcuts
alias ta='tmux attach -t'
alias tl='tmux list-sessions'
alias tn='tmux new -s'

# Agent rules & skills sync (rudyorre/agents)
alias sync-agents='~/agents/install.sh --sync'

# fzf shell integration (Ctrl-R history, Ctrl-T files, Alt-C cd)
if command -v fzf >/dev/null 2>&1; then
  if [ -n "${BASH_VERSION:-}" ]; then
    eval "$(fzf --bash 2>/dev/null)" || true
  elif [ -n "${ZSH_VERSION:-}" ]; then
    eval "$(fzf --zsh 2>/dev/null)" || true
  fi
fi
