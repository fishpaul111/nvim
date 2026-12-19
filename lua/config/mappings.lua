-- mappings, including plugins
local cli = require("config.cli")
local startup_cwd = vim.g.startup_cwd

local function map(m, k, v, desc)
  vim.keymap.set(m, k, v, { noremap = true, silent = true, desc = desc })
end

-- Set leader to space key.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable the space key's default behavior in Normal and Visual modes.
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Map "jj" to the Esc key to make exiting Instert mode much easiser.
map("i", "jj", "<Esc>")

-- Make save and close operations more intuitive.
map("n", "<C-s>", "<cmd> w<CR>")
map("n", "<C-q>", function()
  local diffview = package.loaded["diffview.lib"]
  if diffview and diffview.get_current_view() then
    vim.cmd.DiffviewClose()
  else
    vim.cmd.BufferClose()
  end
end, "Close buffer or Diffview")
map("n", "<leader>Q", ":BufferClose!<CR>", "Quit without saving")
map("n", "<leader>!", "<cmd>noautocmd w<CR>", "Save without formatting")

-- Buffer navigation and reorder.
map("n", "<S-h>", "<cmd>BufferPrevious<CR>", "Go to buffer on the left")
map("n", "<S-l>", "<cmd>BufferNext<CR>", "Go to buffer on the right")
map("n", "<S-j>", "<C-d>", "Scroll down half a page")
map("n", "<S-k>", "<C-u>", "Scroll up half a page")
map("n", "<AS-h>", "<Cmd>BufferMovePrevious<CR>")
map("n", "<AS-j>", "<Cmd>BufferMovePrevious<CR>")
map("n", "<AS-k>", "<Cmd>BufferMoveNext<CR>")
map("n", "<AS-l>", "<Cmd>BufferMoveNext<CR>")

-- Window split navigation and resizing
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<C-Down>", ":resize +2<CR>")
map("n", "<C-Up>", ":resize -2<CR>")
map("n", "<C-Right>", ":vertical resize +2<CR>")
map("n", "<C-Left>", ":vertical resize -2<CR>")
map("n", "<leader>x|", "<C-w>v", "New vertical split")
map("n", "<leader>x-", "<C-w>s", "New horizontal split")
map("n", "<leader>xe", "<C-w>=", "Equalize splits")
map("n", "<leader>xq", "<cmd>close<CR>", "Close split")

-- fzf and grep
map("n", "<leader>g:", function()
  if cli.ensure("fzf") then
    require("fzf-lua").command_history()
  end
end, "Search command history")
map("n", "<C-p>", function() -- search files in launch directory
  if cli.ensure("fzf") then
    require("fzf-lua").files({ cwd = startup_cwd })
  end
end)
map("n", "<leader>gb", function() -- grep in current buffer
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").lgrep_curbuf({ cwd = startup_cwd })
  end
end, "Grep in buffer")
map("n", "<leader>gp", function() -- grep in launch directory (project)
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").live_grep({ cwd = startup_cwd })
  end
end, "Grep in project")

-- Formatting
map("n", "<leader>=", function()
  require("config.format").run()
end, "Run formatter")

-- Misc
map("n", "<leader>e", ":NvimTreeToggle<CR>", "Toggle file tree")
vim.keymap.set("n", "<leader>u", "gx", { remap = true, desc = "Open link or file" })
map("n", "<A-h>", "<C-O>") --jump back
map("n", "<A-l>", "<C-I>") --jump forward
