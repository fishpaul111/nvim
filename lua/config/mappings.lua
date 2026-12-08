-- mappings, including plugins
local cli = require("config.cli")

local function map(m, k, v, desc)
  vim.keymap.set(m, k, v, { noremap = true, silent = true, desc = desc })
end

-- Set leader to space key.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable the space key's default behavior in Normal and Visual modes.
vim.keymap.set({"n", "v"}, "<Space>", "<Nop>", { silent = true })

-- Map "jj" to the Esc key to make exiting Instert mode much easiser.
map("i", "jj", "<Esc>")

-- Make save and close operations more intuitive.
map("n", "<C-s>", "<cmd> w<CR>")
map("n", "<C-q>", "<cmd> BufferClose<CR>")
map("n", "<leader>Q", ":BufferClose!<CR>", "quit without saving")
map("n", "<leader>!", "<cmd>noautocmd w<CR>", "save no-format")

-- Buffer navigation and reorder.
map("n", "<S-h>", ":bp<CR>")
map("n", "<S-j>", ":bn<CR>")
map("n", "<S-k>", ":bp<CR>")
map("n", "<S-l>", ":bn<CR>")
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
map("n", "<leader>|", "<C-w>v", "new vertical split")
map("n", "<leader>-", "<C-w>s", "new horizontal split")
map("n", "<leader>se", "<C-w>=>", "balance splits")
map("n", "<leader>sx", ":close<CR>", "close split")

-- fzf and grep
map("n", "<C-p>", function() -- search cwd
  if cli.ensure("fzf") then
    require("fzf-lua").files()
  end
end)
map("n", "<leader>f", function() -- grep
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").grep()
  end
end, "grep")
map("n", "<leader>F", function() -- grep the word under the cursor
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").grep_cword()
  end
end, "grep under cursor")

-- Formatting
map("n", "<leader>m", function()
  require("config.format").run()
end, "run formatter")
map("n", "<leader>M", function()
  require("config.whitespace").fix()
end, "fix whitespace")

-- Misc
map("n", "<leader>e", ":NvimTreeToggle<CR>", "view filetree")
map("n", "<leader>u", function()
  if cli.ensure("xdg-open") then
    vim.fn.jobstart({ "xdg-open", vim.fn.expand("<cWORD>") }, { detach = true })
  end
end, "open url")
map("n", "<A-h>", "<C-O>") --jump back
map("n", "<A-l>", "<C-I>") --jump forward

