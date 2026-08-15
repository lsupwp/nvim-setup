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
}
