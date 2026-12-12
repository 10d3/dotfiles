-- blink.cmp overrides (LazyVim's default completion engine)
-- ported from the old nvim-cmp config
return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.snippets.preset = "luasnip"
      opts.sources.default = { "lsp", "snippets", "buffer", "path" }
      opts.sources.providers.path = { score_offset = -3 }

      opts.keymap = vim.tbl_deep_extend("force", opts.keymap, {
        preset = "default",
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-k>"] = { "select_prev", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-Space>"] = { "show", "fallback" },
        ["<C-e>"] = { "cancel", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      })

      opts.completion.menu.border = "rounded"
      opts.completion.documentation.window = { border = "rounded" }
      opts.completion.list = { selection = { preselect = false } }
    end,
  },
}
