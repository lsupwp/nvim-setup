# Neovim Config

Neovim config with:

- **lazy.nvim** — plugin manager
- **tokyonight.nvim** — colorscheme (storm)
- **nvim-tree.lua** — file explorer (`<Space>e`, `<C-h>` / `<C-l>` to jump between panels), with Material Design icons (nvim-material-icon-v3)
- **blink.cmp** — autocompletion with LSP, path, snippets and buffer sources
- **LSP via Mason** — language servers for **HTML, CSS, JavaScript/TypeScript/Node.js, Python, PHP, Dockerfile**
- **OSC52 clipboard** — yank copies to the system clipboard (works over SSH)

See [keymap.md](keymap.md) for the full keymap documentation.

## Install on a new machine

```bash
# Linux / macOS (or Windows via Git Bash / WSL)
git clone <your-repo-url> ~/.config/nvim
cd ~/.config/nvim
./setup-nvim.sh
```

The script will:

1. Install system dependencies (neovim, git, curl, node, python3, ...) using the distro package manager (`apt` / `dnf` / `pacman` / `apk` / `brew` / `winget`)
2. Install the **JetBrains Mono Nerd Font** (v3, needed for the file-tree icons)
3. Back up any existing config to `~/.config/nvim.bak.<timestamp>`
4. Copy the config into place
5. Install `pynvim` and the `neovim` npm package
6. Run headless Neovim to install all plugins and language servers

### Options

```bash
./setup-nvim.sh --skip-deps       # skip system package installation
./setup-nvim.sh --skip-install    # only copy the config, no nvim installs
```

## Windows (native)

The config lives in `%LOCALAPPDATA%\nvim`. Two options:

**A. Native cmd** — clone the repo anywhere, then run:

```bat
setup-nvim.bat
```

Installs Neovim/Git/Node.js via winget, installs the JetBrains Mono Nerd Font
(per-user, no admin rights), backs up any existing config, copies files to
`%LOCALAPPDATA%\nvim`, installs providers and runs headless Neovim to install
plugins + language servers. Same flags apply (`--skip-deps`, `--skip-install`).

**B. Git Bash or WSL** — run `setup-nvim.sh`; it detects Windows automatically
and uses the right config path.

## Requirements

- Neovim 0.11+ (config uses `vim.lsp.config`, native OSC52, etc.)
- `git` (for lazy.nvim)
- `node` + `npm` (for HTML/CSS/TS/PHP/Docker language servers)
- `python3` (for pyright / pynvim)
- A Nerd Font **v3**, e.g. JetBrains Mono Nerd Font — installed automatically by the setup scripts (restart your terminal after setup so the icons render)
