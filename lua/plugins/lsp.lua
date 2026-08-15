return {
  -- LSP installer: installs language servers on demand
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {},
  },

  -- Auto-install and auto-enable the language servers below
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      -- NOTE: ensure_installed takes lspconfig server names (not Mason package
      -- names); mason-lspconfig maps them to the current Mason packages
      -- (e.g. html -> html-lsp, cssls -> css-lsp, ts_ls -> typescript-language-server)
      ensure_installed = {
        "html", -- HTML
        "cssls", -- CSS
        "ts_ls", -- JavaScript / TypeScript / Node.js
        "pyright", -- Python
        "intelephense", -- PHP
        "dockerls", -- Dockerfile
      },
      automatic_enable = true,
    },
  },

  -- LSP client configuration (Neovim 0.11+ vim.lsp.config)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      -- Give every LSP server blink.cmp's completion capabilities
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      vim.lsp.config("intelephense", {
        settings = {
          intelephense = {
            environment = {
              phpVersion = "8.3",
            },
          },
        },
      })

      -- LSP keymaps (available while a language server is attached)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local bufnr = args.buf
          local opts = { buffer = bufnr }
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
          vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
          vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
          vim.keymap.set("n", "<leader>f", function()
            vim.lsp.buf.format({ async = true })
          end, opts)
        end,
      })
    end,
  },
}
