return {
  -- Snippet engine (used by blink.cmp)
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    dependencies = {
      "rafamadriz/friendly-snippets", -- collection of useful snippets
    },
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },
}
