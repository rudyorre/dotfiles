#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"
ARCH="$(uname -m)"
INSTALL_PACKAGES=1

for arg in "$@"; do
  case "$arg" in
    --no-packages) INSTALL_PACKAGES=0 ;;
    -h|--help)
      echo "Usage: ./install.sh [--no-packages]"
      echo "  --no-packages   Only create symlinks and shell hooks (skip package installation)"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

info() { printf '\033[1;34m[dotfiles]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[dotfiles]\033[0m %s\n' "$*"; }

# Idempotent symlink helper (backs up existing real files/dirs)
link_path() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    info "Already linked: $dst -> $src"
    return 0
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    warn "Backing up existing $dst -> $backup"
    mv "$dst" "$backup"
  fi

  ln -s "$src" "$dst"
  info "Linked: $dst -> $src"
}

# Ensure ~/.bashrc / ~/.zshrc sources dotfiles/shell/init.sh
ensure_shell_hook() {
  local rc_file="$1"
  local marker="# dotfiles-shell-init"

  touch "$rc_file"
  if grep -Fq "$marker" "$rc_file"; then
    info "Shell hook already present in $rc_file"
    return 0
  fi

  cat >> "$rc_file" <<EOF

$marker
if [ -f "$DOTFILES/shell/init.sh" ]; then
  . "$DOTFILES/shell/init.sh"
fi
EOF
  info "Added shell hook to $rc_file"
}

install_nvim_linux() {
  local nvim_arch
  case "$ARCH" in
    x86_64|amd64) nvim_arch="x86_64" ;;
    aarch64|arm64) nvim_arch="arm64" ;;
    *) warn "Unsupported Linux arch for Neovim binary: $ARCH"; return 0 ;;
  esac

  # Skip if nvim >= 0.12 is already installed
  if command -v nvim >/dev/null 2>&1; then
    local ver
    ver="$(nvim --version | head -n1 | sed -E 's/^NVIM v([0-9]+)\.([0-9]+).*/\1 \2/')"
    local major minor
    read -r major minor <<< "$ver"
    if [ "${major:-0}" -gt 0 ] || [ "${minor:-0}" -ge 12 ]; then
      info "Neovim already up to date ($(nvim --version | head -n1))"
      return 0
    fi
  fi

  info "Installing latest stable Neovim for linux-${nvim_arch} into ~/.local..."
  mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
  local tmpdir
  tmpdir="$(mktemp -d)"
  curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz" \
    -o "$tmpdir/nvim.tar.gz"
  rm -rf "$HOME/.local/opt/nvim"
  mkdir -p "$HOME/.local/opt/nvim"
  tar -xzf "$tmpdir/nvim.tar.gz" -C "$HOME/.local/opt/nvim" --strip-components=1
  ln -sfn "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
  rm -rf "$tmpdir"
  info "Installed: $("$HOME/.local/bin/nvim" --version | head -n1)"
}

install_gws_linux() {
  local gws_arch
  case "$ARCH" in
    x86_64|amd64) gws_arch="x86_64" ;;
    aarch64|arm64) gws_arch="aarch64" ;;
    *) warn "Unsupported Linux arch for gws binary: $ARCH"; return 0 ;;
  esac

  local existing=""
  if command -v gws >/dev/null 2>&1; then
    existing="$(command -v gws)"
  elif [ -x "$HOME/.local/bin/gws" ]; then
    existing="$HOME/.local/bin/gws"
  fi
  if [ -n "$existing" ]; then
    info "gws already installed ($("$existing" --version 2>/dev/null | sed -n '1p'))"
    return 0
  fi

  local asset="google-workspace-cli-${gws_arch}-unknown-linux-gnu.tar.gz"
  local base_url="https://github.com/googleworkspace/cli/releases/latest/download"
  info "Installing latest gws for linux-${gws_arch} into ~/.local/bin..."
  mkdir -p "$HOME/.local/bin"
  (
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    curl -fsSL "${base_url}/${asset}" -o "$tmpdir/$asset"
    curl -fsSL "${base_url}/${asset}.sha256" -o "$tmpdir/${asset}.sha256"
    if command -v sha256sum >/dev/null 2>&1; then
      (cd "$tmpdir" && sha256sum -c "${asset}.sha256" >/dev/null)
    fi
    tar -xzf "$tmpdir/$asset" -C "$tmpdir"
    bin="$(find "$tmpdir" -type f -name gws -print -quit)"
    install -m 755 "$bin" "$HOME/.local/bin/gws"
  )
  info "Installed: $("$HOME/.local/bin/gws" --version 2>/dev/null | sed -n '1p')"
}

install_gh_linux() {
  local gh_arch
  case "$ARCH" in
    x86_64|amd64) gh_arch="amd64" ;;
    aarch64|arm64) gh_arch="arm64" ;;
    *) warn "Unsupported Linux arch for gh binary: $ARCH"; return 0 ;;
  esac

  # Ubuntu's apt gh (<= 2.45) breaks on sunsetted Projects (classic) projectCards; require >= 2.55.
  local existing=""
  if [ -x "$HOME/.local/bin/gh" ]; then
    existing="$HOME/.local/bin/gh"
  elif command -v gh >/dev/null 2>&1; then
    existing="$(command -v gh)"
  fi
  if [ -n "$existing" ]; then
    local ver major minor
    ver="$("$existing" --version 2>/dev/null | sed -nE '1s/^gh version ([0-9]+)\.([0-9]+).*/\1 \2/p')"
    read -r major minor <<< "$ver"
    if [ "${major:-0}" -gt 2 ] || { [ "${major:-0}" -eq 2 ] && [ "${minor:-0}" -ge 55 ]; }; then
      info "gh already up to date ($("$existing" --version 2>/dev/null | sed -n '1p'))"
      return 0
    fi
  fi

  local tag ver asset sums base_url
  tag="$(curl -fsSL https://api.github.com/repos/cli/cli/releases/latest | sed -nE 's/.*"tag_name":[[:space:]]*"([^"]+)".*/\1/p' | head -n1)"
  if [ -z "$tag" ]; then
    warn "Could not resolve latest gh release tag; skipping gh install"
    return 0
  fi
  ver="${tag#v}"
  asset="gh_${ver}_linux_${gh_arch}.tar.gz"
  sums="gh_${ver}_checksums.txt"
  base_url="https://github.com/cli/cli/releases/download/${tag}"

  info "Installing latest gh (${tag}) for linux-${gh_arch} into ~/.local/bin..."
  mkdir -p "$HOME/.local/bin"
  (
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    curl -fsSL "${base_url}/${asset}" -o "$tmpdir/$asset"
    curl -fsSL "${base_url}/${sums}" -o "$tmpdir/$sums"
    if command -v sha256sum >/dev/null 2>&1; then
      (cd "$tmpdir" && grep " ${asset}$" "$sums" | sha256sum -c - >/dev/null)
    fi
    tar -xzf "$tmpdir/$asset" -C "$tmpdir"
    install -m 755 "$tmpdir/gh_${ver}_linux_${gh_arch}/bin/gh" "$HOME/.local/bin/gh"
  )
  info "Installed: $("$HOME/.local/bin/gh" --version 2>/dev/null | sed -n '1p')"
}

install_packages_linux() {
  if command -v apt-get >/dev/null 2>&1 && [ -f "$DOTFILES/packages/apt.txt" ]; then
    local pkgs cups_pkg=""
    pkgs="$(grep -Ev '^\s*(#|$)' "$DOTFILES/packages/apt.txt" | tr '\n' ' ')"
    # Ubuntu 24.04 renamed libcups2 -> libcups2t64 (needed by Playwright Chromium).
    if apt-cache show libcups2t64 >/dev/null 2>&1; then
      cups_pkg="libcups2t64"
    elif apt-cache show libcups2 >/dev/null 2>&1; then
      cups_pkg="libcups2"
    fi
    pkgs="$pkgs $cups_pkg"
    if [ "$(id -u)" -eq 0 ]; then
      info "Installing apt packages..."
      apt-get update -qq && apt-get install -y $pkgs
    elif sudo -n true 2>/dev/null || [ -t 0 ]; then
      info "Installing apt packages via sudo..."
      sudo apt-get update -qq && sudo apt-get install -y $pkgs
    else
      warn "Skipping apt packages (non-interactive shell and sudo requires password)."
      warn "Run manually: sudo apt-get update && sudo apt-get install -y $pkgs"
    fi
  fi

  install_nvim_linux
  install_gh_linux
  install_gws_linux
}

install_packages_macos() {
  if command -v brew >/dev/null 2>&1; then
    info "Installing Homebrew packages from Brewfile..."
    brew bundle --file="$DOTFILES/packages/Brewfile"
  else
    warn "Homebrew not found. Install from https://brew.sh and re-run ./install.sh"
  fi
}

# --- 1. Packages ---
if [ "$INSTALL_PACKAGES" -eq 1 ]; then
  case "$OS" in
    Linux)  install_packages_linux ;;
    Darwin) install_packages_macos ;;
    *)      warn "Unsupported OS for package install: $OS" ;;
  esac
fi

# --- 2. Preserve machine-local gitconfig before symlinking ---
if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
  if [ ! -f "$HOME/.gitconfig.local" ]; then
    info "Preserving existing ~/.gitconfig into ~/.gitconfig.local"
    cp "$HOME/.gitconfig" "$HOME/.gitconfig.local"
  fi
fi

# --- 3. Symlinks ---
link_path "$DOTFILES/nvim"            "$HOME/.config/nvim"
link_path "$DOTFILES/tmux/tmux.conf"  "$HOME/.config/tmux/tmux.conf"
link_path "$DOTFILES/git/.gitconfig"  "$HOME/.gitconfig"

# Link VS Code settings only if VS Code is already installed on this machine
if [ "$OS" = "Darwin" ] && [ -d "$HOME/Library/Application Support/Code/User" ]; then
  link_path "$DOTFILES/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
elif [ "$OS" = "Linux" ] && [ -d "$HOME/.config/Code/User" ]; then
  link_path "$DOTFILES/vscode/settings.json" "$HOME/.config/Code/User/settings.json"
fi

# --- 4. Terminfo (Ghostty SSH support, user-local ~/.terminfo) ---
if command -v tic >/dev/null 2>&1 && [ -f "$DOTFILES/terminfo/xterm-ghostty.terminfo" ]; then
  tic -x "$DOTFILES/terminfo/xterm-ghostty.terminfo"
  info "Compiled terminfo: xterm-ghostty (~/.terminfo)"
fi

# Silence verbose OS login MOTD on Linux so custom shell/motd.sh shines cleanly
if [ "$OS" = "Linux" ] && [ ! -f "$HOME/.hushlogin" ]; then
  touch "$HOME/.hushlogin"
  info "Created ~/.hushlogin"
fi

# --- 5. Shell hooks ---
if [ -f "$HOME/.bashrc" ] || [ -n "${BASH_VERSION:-}" ]; then
  ensure_shell_hook "$HOME/.bashrc"
fi
if [ -f "$HOME/.zshrc" ] || command -v zsh >/dev/null 2>&1; then
  ensure_shell_hook "$HOME/.zshrc"
fi

# --- 6. Personal agent skills & rules (optional; managed in rudyorre/agents) ---
if [ -x "$HOME/agents/install.sh" ]; then
  info "Linking personal agent skills & rules from ~/agents..."
  "$HOME/agents/install.sh" || warn "agents/install.sh returned non-zero (no harnesses installed yet?)"
fi

info "Done! Restart your shell (or run: source ~/.bashrc) and launch 'nvim'."
