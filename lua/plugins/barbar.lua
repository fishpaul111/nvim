local opts = {
  animation = false,

  -- Enable/disable current/total tabpages indicator (top right corner)
  tabpages = true,

  -- A buffer to this direction will be focused (if it exists) when closing the current buffer.
  -- Valid options are 'left' (the default), 'previous', and 'right'
  focus_on_close = "left",

  -- Hide inactive buffers and file extensions. Other options are `alternate`, `current`, and `visible`.
  hide = { extensions = false, inactive = false },

  icons = {
    buffer_index = false,
    buffer_number = false,
    button = "",
    diagnostics = {
      [vim.diagnostic.severity.ERROR] = { enabled = true, icon = " " },
    },
    gitsigns = {
      --added = {enabled = true, icon = ' '},
      --changed = {enabled = true, icon = ' '},
      --deleted = {enabled = true, icon = ' '},
    },
    separator = { left = "▎", right = "" },

    -- If true, add an additional separator at the end of the buffer list
    separator_at_end = true,

    -- Configure the icons on the bufferline when modified or pinned.
    -- Supports all the base icon options.
    modified = { button = "*" },
    pinned = { button = "", filename = true },

    -- Configure the icons on the bufferline based on the visibility of a buffer.
    -- Supports all the base icon options, plus `modified` and `pinned`.
    alternate = { filetype = { enabled = false } },
    current = { buffer_index = true },
    inactive = { button = "×" },
    visible = { modified = { buffer_number = false } },
  },

  sidebar_filetypes = { -- Set the filetypes which barbar will offset itself for
    NvimTree = true,
  },
}

return {
  "romgrk/barbar.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons", "lewis6991/gitsigns.nvim" },
  init = function()
    vim.g.barbar_auto_setup = false
  end,
  opts = opts,
}
