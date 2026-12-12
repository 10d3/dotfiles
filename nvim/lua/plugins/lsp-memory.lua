-- LSP memory / scope caps.
--
-- LazyVim owns server setup/enable (see the enabled lang extras).
-- These vim.lsp.config() calls merge per-server settings on top.
return {
  "neovim/nvim-lspconfig",
  -- tsc: use PATH typescript 7, not Mason (Mason has no tsc package installed)
  opts = { servers = { tsc = { mason = false } } },
  init = function()
    -- vtsls: cap tsserver's Node heap so a big TS project can't balloon into swap.
    -- 1024 aborts (SIGABRT crash loop) on nexora, ~3.5k files; 3072 is VS Code's default.
    vim.lsp.config("vtsls", {
      settings = {
        typescript = { tsserver = { maxTsServerMemory = 3072 } },
        javascript = { tsserver = { maxTsServerMemory = 3072 } },
      },
      -- don't spin up a tsserver for stray files outside a tsconfig project
      single_file_support = false,
    })

    vim.lsp.config("tailwindcss", { single_file_support = false })
    vim.lsp.config("graphql", { single_file_support = false })
  end,
}
