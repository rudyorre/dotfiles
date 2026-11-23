# shell/linux.sh - Linux-specific settings

# Ubuntu/Debian installs fd as fdfind when installed via apt
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
  alias fd='fdfind'
fi
