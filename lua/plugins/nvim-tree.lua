return {
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file explorer" },
    },
    config = function()
      require("nvim-tree").setup({
        view = {
          width = 35,
        },
        renderer = {
          group_empty = true,
        },
        filters = {
          dotfiles = false,
        },
        git = {
          enable = true,
          -- Show files ignored by .gitignore (e.g. .env) in the tree
          ignore = false,
        },
      })

      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })

      -- Jump between the explorer panel and the code panel
      vim.keymap.set("n", "<C-h>", function()
        require("nvim-tree.api").tree.focus() -- focus explorer (opens it if closed)
      end, { desc = "Focus file explorer" })
      vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus code panel" })
    end,
  },
  -- Material Design icons (Nerd Font v3) for the file tree.
  -- nvim-material-icon-v3 is a fork of nvim-web-devicons that maps the
  -- nf-md-* codepoints correctly for Nerd Font v3; override web-devicons so
  -- nvim-tree (and anything else using it) picks up the Material icons.
  {
    "nvim-tree/nvim-web-devicons",
    dependencies = {
      "Allianaab2m/nvim-material-icon-v3",
    },
    config = function()
      local ok, material = pcall(require, "nvim-material-icon")
      if not ok then
        return
      end
      require("nvim-web-devicons").setup({
        override = material.get_icons(),
      })
    end,
  },
}
