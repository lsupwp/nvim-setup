#!/usr/bin/env bash
#
# setup-nvim.sh — bootstrap this Neovim config on a fresh machine.
#
# Works on Linux (Debian/Ubuntu/Kali, Fedora, Arch, Alpine), macOS and
# Windows (Git Bash or WSL). Run it from inside the cloned repo.
#
#   git clone <your-repo-url> ~/.config/nvim
#   cd ~/.config/nvim
#   ./setup-nvim.sh
#
# It will:
#   1. Install system dependencies (neovim, git, curl, node, python3, ...)
#      using the distro package manager.
#   2. Install the JetBrains Mono Nerd Font (needed for the file-tree icons).
#   3. Back up an existing config to <target>.bak.<timestamp>.
#   4. Copy this config into place.
#   5. Install pynvim + the `neovim` npm package (for LSP providers).
#   6. Run headless Neovim to install all plugins and language servers.
#
# Options:
#   ./setup-nvim.sh --skip-deps       # skip system package installation
#   ./setup-nvim.sh --skip-install    # only copy the config, no nvim installs
#
set -euo pipefail

# ------------------------------------------------------------
# 0. Locate the repo and figure out where the config goes
# ------------------------------------------------------------
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SKIP_DEPS=0
SKIP_INSTALL=0
for arg in "$@"; do
  case "$arg" in
    --skip-deps) SKIP_DEPS=1 ;;
    --skip-install) SKIP_INSTALL=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

# Native Windows (Git Bash / MSYS): nvim reads config from %LOCALAPPDATA%\nvim.
# Everywhere else it is ~/.config/nvim. Override with NVIM_DIR if needed.
if [[ -n "${LOCALAPPDATA:-}" && "$(uname -s)" =~ MINGW|MSYS|CYGWIN ]]; then
  NVIM_DIR="${NVIM_DIR:-$LOCALAPPDATA/nvim}"
else
  NVIM_DIR="${NVIM_DIR:-$HOME/.config/nvim}"
fi

echo "==> Config repo : $REPO_DIR"
echo "==> Target dir  : $NVIM_DIR"

have() { command -v "$1" >/dev/null 2>&1; }

# Use sudo only when not already root (Kali VMs often run as root)
if [[ $EUID -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

# ------------------------------------------------------------
# 1. System dependencies
# ------------------------------------------------------------
install_deps() {
  echo "==> Installing system dependencies"
  if have apt-get; then
    $SUDO apt-get update
    $SUDO apt-get install -y neovim git curl wget unzip tar nodejs npm python3 python3-pip
  elif have dnf; then
    $SUDO dnf install -y neovim git curl wget unzip tar nodejs npm python3 python3-pip
  elif have pacman; then
    $SUDO pacman -S --noconfirm --needed neovim git curl wget unzip tar nodejs npm python python-pip
  elif have apk; then
    $SUDO apk add --no-cache neovim git curl wget unzip tar nodejs npm python3 py3-pip
  elif have brew; then
    brew install neovim git curl wget unzip node python3
  elif have winget; then
    winget install -e --id Neovim.Neovim
    winget install -e --id OpenJS.NodeJS.LTS
  else
    echo "!! No supported package manager found." >&2
    echo "   Install neovim, git, curl, nodejs and python3 manually, then re-run with --skip-deps" >&2
  fi

  install_font
}

# ------------------------------------------------------------
# 1b. JetBrains Mono Nerd Font (v3) — needed for the file-tree icons
# ------------------------------------------------------------
install_font() {
  # On Windows Git Bash / MSYS the font must be installed per-user (see
  # setup-nvim.bat); ~/.local/share/fonts is not picked up there.
  if [[ -n "${LOCALAPPDATA:-}" && "$(uname -s)" =~ MINGW|MSYS|CYGWIN ]]; then
    echo "==> Skipping font install on Windows Git Bash - run setup-nvim.bat instead"
    return
  fi
  echo "==> Installing JetBrains Mono Nerd Font"
  if fc-list 2>/dev/null | grep -qi "jetbrainsmono.*nerd"; then
    echo "==> JetBrains Mono Nerd Font already installed, skipping"
    return
  fi
  curl -fL -o /tmp/JetBrainsMono.tar.xz \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
  tar -xf /tmp/JetBrainsMono.tar.xz -C /tmp
  if [[ "$(uname -s)" == "Darwin" ]]; then
    FONT_DIR="$HOME/Library/Fonts"
  else
    FONT_DIR="$HOME/.local/share/fonts"
  fi
  mkdir -p "$FONT_DIR"
  cp /tmp/JetBrainsMono*.ttf "$FONT_DIR/"
  if have fc-cache; then
    fc-cache -f "$FONT_DIR"
  fi
  rm -f /tmp/JetBrainsMono.tar.xz /tmp/JetBrainsMono*.ttf
  echo "==> Font installed to $FONT_DIR - restart your terminal so Neovim picks it up"
}

# ------------------------------------------------------------
# 3. Back up existing config and copy the new one
# ------------------------------------------------------------
copy_config() {
  if [[ "$REPO_DIR" == "$NVIM_DIR" ]]; then
    echo "==> Config already in place ($NVIM_DIR), nothing to copy"
    return
  fi
  if [[ -d "$NVIM_DIR" ]] && [[ -n "$(ls -A "$NVIM_DIR" 2>/dev/null)" ]]; then
    local bak="$NVIM_DIR.bak.$(date +%Y%m%d-%H%M%S)"
    echo "==> Backing up existing config to $bak"
    mv "$NVIM_DIR" "$bak"
  fi
  echo "==> Copying config to $NVIM_DIR"
  mkdir -p "$NVIM_DIR"
  cp -r "$REPO_DIR/." "$NVIM_DIR/"
}

# ------------------------------------------------------------
# 4. LSP providers (needed by some plugins / remote plugins)
# ------------------------------------------------------------
install_providers() {
  if have python3; then
    echo "==> Installing pynvim (Python provider)"
    python3 -m pip install --user pynvim || echo "!! pynvim install failed (can ignore unless you use Python plugins)"
  fi
  if have npm; then
    echo "==> Installing 'neovim' npm package (Node provider)"
    npm install -g neovim || echo "!! npm install failed (can ignore unless you use Node plugins)"
  fi
}

# ------------------------------------------------------------
# 5. Install plugins + language servers via headless Neovim
# ------------------------------------------------------------
install_nvim_packages() {
  if ! have nvim; then
    echo "!! nvim not found — install it first, then run: nvim --headless '+qa'" >&2
    return 1
  fi
  echo "==> Installing plugins with lazy.nvim (first run downloads them)"
  nvim --headless "+qa" || echo "!! plugin install reported errors, check with :checkhealth"
  echo "==> Installing language servers via Mason"
  nvim --headless "+MasonInstall html-lsp css-lsp typescript-language-server pyright intelephense dockerfile-language-server" +qa \
    || echo "!! some language servers failed, run :MasonInstall again to retry"
}

# ------------------------------------------------------------
# Main
# ------------------------------------------------------------
[[ $SKIP_DEPS -eq 0 ]] && install_deps
copy_config
if [[ $SKIP_INSTALL -eq 0 ]]; then
  install_providers
  install_nvim_packages
fi

echo
echo "==> Setup complete. Run 'nvim' to start."
