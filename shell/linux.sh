# shell/linux.sh - Linux-specific settings

# Ubuntu/Debian installs fd as fdfind when installed via apt
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
  alias fd='fdfind'
fi

# Tailscale in-browser SSH (xterm.js) connects with plain TERM=xterm and no COLORTERM.
# Upgrade to 256-color/truecolor (xterm.js supports both) and enable lightweight Neovim mode.
if [ "${TERM:-}" = "xterm" ]; then
  export TERM="xterm-256color"
  export COLORTERM="truecolor"
  export NVIM_LITE=1
fi
