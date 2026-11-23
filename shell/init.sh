# shell/init.sh - Entrypoint sourced from ~/.bashrc or ~/.zshrc
# Works in both bash and zsh across Linux and macOS.

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

# Load shared config
[ -f "$DOTFILES/shell/common.sh" ] && . "$DOTFILES/shell/common.sh"

# Load OS-specific config
case "$(uname -s)" in
  Darwin)
    [ -f "$DOTFILES/shell/macos.sh" ] && . "$DOTFILES/shell/macos.sh"
    ;;
  Linux)
    [ -f "$DOTFILES/shell/linux.sh" ] && . "$DOTFILES/shell/linux.sh"
    ;;
esac

# Optional machine-local overrides (not tracked in git)
[ -f "$HOME/.shell_local" ] && . "$HOME/.shell_local"

# Manual trigger alias for startup banner
alias motd='bash "$DOTFILES/shell/motd.sh"'

# Show minimal startup banner once on SSH login (outside tmux)
if [ -n "${SSH_CONNECTION:-}" ] && [ -z "${TMUX:-}" ] && [ -z "${DOTFILES_MOTD_SHOWN:-}" ]; then
  export DOTFILES_MOTD_SHOWN=1
  [ -f "$DOTFILES/shell/motd.sh" ] && bash "$DOTFILES/shell/motd.sh"
fi
