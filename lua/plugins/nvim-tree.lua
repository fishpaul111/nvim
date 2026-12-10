local cli = require("config.cli")

local opts = {
  disable_netrw = true,
  hijack_netrw = false,
  git = {
    enable = cli.has("git"),
  },
  actions = {
    open_file = {
      quit_on_open = false,
    },
  },
  renderer = {
    --note on icons:
    --in some terminals, some patched fonts cut off glyphs if not given extra space
    --either add extra space, disable icons, or change font
    icons = {
      show = {
        file = false,
        folder = false,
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
    width = {
      min = 31,
      max = "50%",
    },
    side = "right",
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
