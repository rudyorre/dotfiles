# install.ps1 - Windows symlink bootstrap for dotfiles
# Run in PowerShell (Developer Mode enabled or Administrator)

$ErrorActionPreference = "Stop"
$Dotfiles = Split-Path -Parent $MyInvocation.MyCommand.Path

function Link-Path {
    param(
        [string]$Source,
        [string]$Target
    )

    $Parent = Split-Path -Parent $Target
    if (-not (Test-Path $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }

    if (Test-Path $Target) {
        $Item = Get-Item $Target -Force
        if ($Item.LinkType -eq "SymbolicLink" -and $Item.Target -eq $Source) {
            Write-Host "[dotfiles] Already linked: $Target -> $Source"
            return
        }
        $Backup = "$Target.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
        Write-Host "[dotfiles] Backing up $Target -> $Backup"
        Move-Item -Path $Target -Destination $Backup
    }

    New-Item -ItemType SymbolicLink -Path $Target -Target $Source | Out-Null
    Write-Host "[dotfiles] Linked: $Target -> $Source"
}

# Preserve machine-local gitconfig before symlinking
$GitConfig = Join-Path $HOME ".gitconfig"
$GitConfigLocal = Join-Path $HOME ".gitconfig.local"
if ((Test-Path $GitConfig) -and -not ((Get-Item $GitConfig -Force).LinkType -eq "SymbolicLink") -and -not (Test-Path $GitConfigLocal)) {
    Copy-Item $GitConfig $GitConfigLocal
}

Link-Path (Join-Path $Dotfiles "nvim") (Join-Path $env:LOCALAPPDATA "nvim")
Link-Path (Join-Path $Dotfiles "git\.gitconfig") $GitConfig

$VsCodeUserDir = Join-Path $env:APPDATA "Code\User"
if (Test-Path $VsCodeUserDir) {
    Link-Path (Join-Path $Dotfiles "vscode\settings.json") (Join-Path $VsCodeUserDir "settings.json")
}

Write-Host "[dotfiles] Done!"
