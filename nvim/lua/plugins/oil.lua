return {
  {
    "stevearc/oil.nvim",
    lazy = false, -- oil needs to be loaded before opening a directory
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
    },
    opts = {},
  },
}
