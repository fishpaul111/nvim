return {
  "folke/noice.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  opts = {
    cmdline = {
      format = {
        cmdline = { icon = ":" },
        filter = { icon = ">" },
      },
    },
    messages = { enabled = false },
    notify = { enabled = false },
    popupmenu = { enabled = false },
    lsp = {
      progress = { enabled = false },
      message = { enabled = false },
      signature = { auto_open = { enabled = false } },
    },
    presets = {
      bottom_search = true,
      lsp_doc_border = true,
    },
  },
}
