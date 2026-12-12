return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if type(opts.ensure_installed) == "table" then
        table.insert(opts.ensure_installed, "qml")
      end
    end,
  },
  {
    "neovim/nvim-lspconfig",
    -- Must be the function form: a table `opts` here replaces the merged opts
    -- from LazyVim's default spec and wipes its whole `servers` table.
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      -- Arch (qt6-declarative) ships the QML language server as `qmlls6`,
      -- not `qmlls`, so override lspconfig's default cmd.
      -- /usr/lib/qt6/qml is already a default import dir, so Quickshell's
      -- modules (/usr/lib/qt6/qml/Quickshell) and `import "."` project
      -- modules resolve without extra -I flags.
      opts.servers.qmlls = vim.tbl_deep_extend("force", opts.servers.qmlls or {}, {
        cmd = { "qmlls6" },
        filetypes = { "qml" },
      })
    end,
  },
}