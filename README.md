<div align="center">

<img src="assets/banner.svg" alt="~/dotfiles banner" width="100%" />

<br />

![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%2F%20Debian-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-Homebrew-000000?style=flat-square&logo=apple&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-PowerShell-0078D6?style=flat-square&logo=windows&logoColor=white)
![Neovim](https://img.shields.io/badge/Neovim-0.12%2B-57A143?style=flat-square&logo=neovim&logoColor=white)
![tmux](https://img.shields.io/badge/tmux-3.4%2B-1BB91F?style=flat-square&logo=tmux&logoColor=white)

</div>

---

## Quick Start

### Linux & macOS

```bash
git clone git@github.com:rudyorre/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
```

Or with GitHub CLI:

```bash
gh repo clone rudyorre/dotfiles ~/dotfiles && ~/dotfiles/install.sh
```

> **Symlinks only (skip package installation):**
> ```bash
> ~/dotfiles/install.sh --no-packages
> ```

### Windows (PowerShell)

Run with Developer Mode enabled (or in an elevated PowerShell):

```powershell
git clone git@github.com:rudyorre/dotfiles.git "$HOME\dotfiles"
& "$HOME\dotfiles\install.ps1"
```

---

## What's Managed

| Tool | Source | Target | Notes |
| :--- | :--- | :--- | :--- |
| **Neovim** | [`nvim/`](nvim/) | `~/.config/nvim` (`%LOCALAPPDATA%\nvim`) | `kickstart.nvim` (`vim.pack`), Telescope, Neo-tree (right), LSP/Mason, `blink.cmp`, Treesitter, TokyoNight |
| **tmux** | [`tmux/tmux.conf`](tmux/tmux.conf) | `~/.config/tmux/tmux.conf` | Truecolor, Neovim-friendly `escape-time`, vi copy mode, TokyoNight status bar |
| **Git** | [`git/.gitconfig`](git/.gitconfig) | `~/.gitconfig` | Sane defaults & aliases; automatically preserves machine overrides in `~/.gitconfig.local` |
| **Shell** | [`shell/`](shell/) | Sourced from `~/.bashrc` / `~/.zshrc` | Shared PATH, `EDITOR=nvim`, aliases, `fzf` integration, OS-specific hooks |
| **Packages** | [`packages/`](packages/) | `apt.txt` / `Brewfile` | Ubuntu/Debian `apt` + latest Neovim binary on Linux; Homebrew bundle on macOS |
| **VS Code** | [`vscode/settings.json`](vscode/settings.json) | VS Code User `settings.json` | Linked automatically only if VS Code is already installed |

---

## Repository Layout

```text
dotfiles/
├── assets/
│   └── banner.svg          # Custom TokyoNight SVG header banner
├── install.sh              # Idempotent Linux/macOS bootstrap (packages + symlinks + shell hook)
├── install.ps1             # Windows PowerShell symlink bootstrap
├── nvim/                   # Neovim config (kickstart.nvim + lockfile)
│   ├── init.lua
│   ├── nvim-pack-lock.json
│   └── lua/
│       ├── kickstart/plugins/
│       └── custom/plugins/
├── tmux/
│   └── tmux.conf           # Self-contained tmux config (no plugin manager required)
├── git/
│   └── .gitconfig          # Shared git config (includes ~/.gitconfig.local)
├── shell/
│   ├── init.sh             # Entrypoint sourced by ~/.bashrc and ~/.zshrc
│   ├── common.sh           # Shared PATH, EDITOR, aliases, fzf keybindings
│   ├── linux.sh            # Linux-only tweaks
│   └── macos.sh            # macOS-only tweaks (Homebrew env)
├── packages/
│   ├── apt.txt             # Ubuntu/Debian base packages
│   └── Brewfile            # macOS Homebrew packages
└── vscode/
    └── settings.json       # Optional VS Code settings
```

---

## Cheat Sheet

### Neovim (`<leader>` = `Space`)

| Keybind | Action |
| :--- | :--- |
| `<leader>e` / `\` | Toggle / reveal Neo-tree file sidebar (right) |
| `<leader>sf` | Telescope — Find files |
| `<leader>sg` | Telescope — Live grep (`rg`) |
| `<leader>sw` | Telescope — Search word under cursor |
| `<leader><leader>` | Telescope — Switch open buffers |
| `<leader>sh` / `<leader>sk` | Telescope — Search help / keymaps |
| `<leader>sn` | Telescope — Search Neovim config files |
| `<leader>/` | Fuzzy search current buffer |
| `Ctrl-h/j/k/l` | Move between splits / Neo-tree |
| `grd` / `grr` / `grn` / `gra` | LSP — Definition / References / Rename / Code action |
| `<leader>f` | Format buffer (`conform.nvim`) |
| `:Mason` | Install & manage LSP servers and formatters |
| `:lua vim.pack.update()` | Update all Neovim plugins |

### tmux (`prefix` = `Ctrl-b`)

| Keybind | Action |
| :--- | :--- |
| `prefix + \|` / `prefix + -` | Split vertical / horizontal in current directory |
| `prefix + h/j/k/l` | Navigate panes |
| `prefix + H/J/K/L` | Resize panes |
| `prefix + c` | New window in current directory |
| `prefix + r` | Reload `tmux.conf` |
| `prefix + [` | Enter vi copy mode (`v` to select, `y` to yank) |

---

## Machine-Local Overrides

Anything machine-specific (work emails, credential helpers, private env vars) stays untracked:

- **Git:** `~/.gitconfig.local` (automatically populated from your pre-existing `~/.gitconfig` on first install)
- **Shell:** `~/.shell_local` (sourced automatically at the end of `shell/init.sh`)
