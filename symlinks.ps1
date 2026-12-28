$ErrorActionPreference = 'Stop'

$dotfilesDir = $PSScriptRoot

function Get-AnyItem {
    param([string]$Path)

    Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
}

function New-DotfileSymlink {
    param(
        [string]$Source,
        [string]$Target
    )

    if (-not (Test-Path -LiteralPath $Source)) {
        throw "Missing dotfile source: $Source"
    }

    $existing = Get-AnyItem $Target
    if ($existing -and $existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $Source) {
        Write-Host "Already linked: $Target"
        return
    }

    New-Item -ItemType Directory -Path (Split-Path -Parent $Target) -Force | Out-Null

    $backup = $null
    if ($existing) {
        $backup = "$Target.backup"
        $suffix = 1
        while (Get-AnyItem $backup) {
            $backup = "$Target.backup.$suffix"
            $suffix++
        }
        Write-Host "Backing up existing config: $Target -> $backup"
        Move-Item -LiteralPath $Target -Destination $backup
    }

    Write-Host "Linking: $Source -> $Target"
    try {
        New-Item -ItemType SymbolicLink -Path $Target -Target $Source | Out-Null
    } catch {
        if ($backup -and (Get-AnyItem $backup) -and -not (Get-AnyItem $Target)) {
            Move-Item -LiteralPath $backup -Destination $Target
        }
        throw "Could not create the symbolic link. Enable Windows Developer Mode or run PowerShell as Administrator. $($_.Exception.Message)"
    }
}

Write-Host 'Setting up dotfiles symlinks...'

New-DotfileSymlink (Join-Path $dotfilesDir 'zed\settings.json') (Join-Path $env:APPDATA 'Zed\settings.json')
New-DotfileSymlink (Join-Path $dotfilesDir 'zed\keymap.json') (Join-Path $env:APPDATA 'Zed\keymap.json')
New-DotfileSymlink (Join-Path $dotfilesDir 'nvim') (Join-Path $env:LOCALAPPDATA 'nvim')
New-DotfileSymlink (Join-Path $dotfilesDir '.ideavimrc') (Join-Path $HOME '.ideavimrc')
New-DotfileSymlink (Join-Path $dotfilesDir 'agents\AGENTS.md') (Join-Path $HOME 'AGENTS.md')
New-DotfileSymlink (Join-Path $dotfilesDir 'skills') (Join-Path $HOME '.agents\skills')

Write-Host 'Dotfiles setup complete!'
