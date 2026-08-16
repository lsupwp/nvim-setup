return {
  {
    "saghen/blink.cmp",
    version = "1.*", -- stay on the stable v1 branch
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    opts = {
      keymap = {
        preset = "default",
        -- Accept the selected completion with Enter; fall back to normal Enter otherwise
        ["<CR>"] = { "accept", "fallback" },
      },
      -- Use native vim.snippet (Neovim 0.10+) with friendly-snippets
      snippets = {
        preset = "default",
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      completion = {
        documentation = {
          auto_show = true,
        },
      },
    },
  },
}
