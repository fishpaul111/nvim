local cli = require("config.cli")

local opts = {
  disable_netrw = true,
  hijack_netrw = false,
  git = {
    enable = cli.has("git"),
  },
  diagnostics = {
    enable = false,
  },
  actions = {
    open_file = {
      quit_on_open = false,
    },
  },
  renderer = {
    highlight_git = "name",
    indent_markers = {
      enable = true,
    },
    --note on icons:
    --in some terminals, some patched fonts cut off glyphs if not given extra space
    --either add extra space, disable icons, or change font
    icons = {
      show = {
        file = true,
        folder = true,
        folder_arrow = true,
        git = cli.has("git"),
      },
      glyphs = {
        git = {
          untracked = "+",
          unstaged = "*",
        },
      },
    },
  },
  view = {
    cursorline = true,
    width = 60,
    side = "left",
    float = {
      enable = true,
      quit_on_focus_loss = true,
      open_win_config = function()
        local width = math.max(1, math.min(60, vim.o.columns - 4))
        local height = math.max(1, math.min(30, vim.o.lines - 6))
        return {
          relative = "editor",
          border = "rounded",
          width = width,
          height = height,
          row = math.max(0, math.floor((vim.o.lines - height - 2) / 2)),
          col = math.max(0, math.floor((vim.o.columns - width - 2) / 2)),
        }
      end,
    },
  },
  sync_root_with_cwd = true, --fix to open cwd with tree
  respect_buf_cwd = true,
  update_focused_file = {
    enable = true,
    update_root = { enable = true },
  },
}

-- use g? for bindings help while in tree
return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  init = function()
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
  end,
  opts = opts,
}
