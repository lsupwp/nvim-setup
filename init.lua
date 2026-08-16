-- [[ Basic options ]]
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.mouse = "" -- disable mouse
vim.opt.swapfile = false

-- [[ Clipboard: OSC52 ]]
-- Force the OSC52 clipboard provider so yanking (y/yy/visual y) copies text to
-- the system clipboard. Works locally and over SSH (needs an OSC52-capable
-- terminal, e.g. kitty, alacritty, wezterm, tmux >= 3.3a with allow-passthrough).
vim.g.clipboard = "osc52"
vim.opt.clipboard = "unnamedplus"

-- [[ Bootstrap lazy.nvim ]]
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    lazyrepo,
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Disable unused Perl provider (Perl not installed; no plugins need it)
vim.g.loaded_perl_provider = 0

-- [[ Plugins ]]
require("lazy").setup("plugins", {
  -- No plugin in this config requires luarocks, so disable the rocks/hererocks
  -- machinery to avoid unnecessary healthcheck errors
  rocks = { enabled = false },
})
