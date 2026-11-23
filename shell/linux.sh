# shell/linux.sh - Linux-specific settings

# Ubuntu/Debian installs fd as fdfind when installed via apt
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
  alias fd='fdfind'
fi

# Browser SSH terminals (e.g. Tailscale web SSH / xterm.js) often connect with plain TERM=xterm
# and no COLORTERM, even though they support 24-bit TrueColor.
if [ "${TERM:-}" = "xterm" ]; then
  export TERM="xterm-256color"
  export COLORTERM="truecolor"
fi
