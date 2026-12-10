local sidebar_filetypes = { NvimTree = true, DiffviewFiles = true }

local function setup_sidebar_offsets()
  local api = vim.api
  local barbar = require("barbar.api")
  local offsets = { left = 0, right = 0 }
  local group = api.nvim_create_augroup("user_barbar_sidebars", { clear = true })

  local function update_offsets()
    local widths = { left = 0, right = 0 }
    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
      local buf = api.nvim_win_get_buf(win)
      if sidebar_filetypes[vim.bo[buf].filetype] and api.nvim_win_get_config(win).relative == "" then
        local col = api.nvim_win_get_position(win)[2]
        local side = col < vim.o.columns / 2 and "left" or "right"
        widths[side] = widths[side] + api.nvim_win_get_width(win) + 1
      end
    end

    widths.left = math.max(0, widths.left - 1)
    for side, width in pairs(widths) do
      if offsets[side] ~= width then
        offsets[side] = width
        barbar.set_offset(width, nil, nil, side)
      end
    end
  end

  api.nvim_create_autocmd({ "BufWinEnter", "BufWinLeave", "TabEnter", "WinClosed", "WinResized" }, {
    group = group,
    callback = vim.schedule_wrap(update_offsets),
  })
  api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = vim.tbl_keys(sidebar_filetypes),
    callback = vim.schedule_wrap(update_offsets),
  })
  update_offsets()
end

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
}

return {
  "romgrk/barbar.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons", "lewis6991/gitsigns.nvim" },
  init = function()
    vim.g.barbar_auto_setup = false
  end,
  opts = opts,
  config = function(_, config)
    require("barbar").setup(config)
    setup_sidebar_offsets()
  end,
}
