-- mappings, including plugins
local cli = require("config.cli")

local function map(m, k, v, desc)
  vim.keymap.set(m, k, v, { noremap = true, silent = true, desc = desc })
end

-- set leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

map("i", "jj", "<Esc>")

-- buffers
map("n", "<S-h>", ":bp<CR>")
map("n", "<S-j>", ":bn<CR>")
map("n", "<S-k>", ":bp<CR>")
map("n", "<S-l>", ":bn<CR>")
map("n", "<leader>q", ":BufferClose<CR>", "close buffer")
-- map("n", "<leader>Q", ":BufferClose!<CR>")
-- map("n", "<leader>U", "::bufdo bd<CR>") --close all

-- buffer position nav + reorder
map("n", "<AS-h>", "<Cmd>BufferMovePrevious<CR>")
map("n", "<AS-j>", "<Cmd>BufferMovePrevious<CR>")
map("n", "<AS-k>", "<Cmd>BufferMoveNext<CR>")
map("n", "<AS-l>", "<Cmd>BufferMoveNext<CR>")
-- map('n', '<A-1>', '<Cmd>BufferGoto 1<CR>')
-- map('n', '<A-2>', '<Cmd>BufferGoto 2<CR>')
-- map('n', '<A-3>', '<Cmd>BufferGoto 3<CR>')
-- map('n', '<A-4>', '<Cmd>BufferGoto 4<CR>')
-- map('n', '<A-5>', '<Cmd>BufferGoto 5<CR>')
-- map('n', '<A-6>', '<Cmd>BufferGoto 6<CR>')
-- map('n', '<A-7>', '<Cmd>BufferGoto 7<CR>')
-- map('n', '<A-8>', '<Cmd>BufferGoto 8<CR>')
-- map('n', '<A-9>', '<Cmd>BufferGoto 9<CR>')
-- map('n', '<A-0>', '<Cmd>BufferLast<CR>')
-- map('n', '<A-p>', '<Cmd>BufferPin<CR>')

-- windows - ctrl nav, fn resize
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
-- map("n", "<F5>", ":resize +2<CR>")
-- map("n", "<F6>", ":resize -2<CR>")
-- map("n", "<F7>", ":vertical resize +2<CR>")
-- map("n", "<F8>", ":vertical resize -2<CR>")

-- fzf and grep
map("n", "<C-p>", function() --search cwd
  if cli.ensure("fzf") then
    require("fzf-lua").files()
  end
end)
-- map("n", "<leader>Fh", ":lua require('fzf-lua').files({ cwd = '~/' })<CR>") --search home
-- map("n", "<leader>Fc", ":lua require('fzf-lua').files({ cwd = '~/.config' })<CR>") --search .config
-- map("n", "<leader>Fl", ":lua require('fzf-lua').files({ cwd = '~/.local/src' })<CR>") --search .local/src
-- map("n", "<leader>Ff", ":lua require('fzf-lua').files({ cwd = '..' })<CR>") --search above
-- map("n", "<leader>Fr", ":lua require('fzf-lua').resume()<CR>") --last search
map("n", "<leader>f", function()
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").grep()
  end
end, "grep")
map("n", "<leader>F", function()
  if cli.ensure("fzf") and cli.ensure("rg") then
    require("fzf-lua").grep_cword()
  end
end, "grep under cursor")

-- formatting
map("n", "<leader>m", function()
  require("config.format").run()
end, "Run formatter")
map("n", "<leader>M", function()
  require("config.whitespace").fix()
end, "Fix whitespace")

-- misc
-- map("n", "<leader>s", ":%s//g<Left><Left>") --replace all
map("n", "<leader>e", ":NvimTreeToggle<CR>", "view filetree")
-- map("n", "<leader>P", ":PlugInstall<CR>") --vim-plug
map("n", "<leader>w", ":w<CR>", "write")
-- map("n", "<leader>d", ":w ") --duplicate to new name
-- map("n", "<leader>x", "<cmd>!chmod +x %<CR>") --make a file executable
-- map("n", "<leader>mv", ":!mv % ") --move a file to a new dir
map("n", "<leader>R", ":so %<CR>", "reload nvim config")
map("n", "<leader>u", function()
  if cli.ensure("xdg-open") then
    vim.fn.jobstart({ "xdg-open", vim.fn.expand("<cWORD>") }, { detach = true })
  end
end, "open url")
-- map("v", "<leader>i", "=gv") --auto indent
-- map("n", "<leader>W", ":set wrap!<CR>") --toggle wrap
map("n", "<A-h>", "<C-O>") --jump back
map("n", "<A-l>", "<C-I>") --jump forward

-- decisive csv
-- map("n", "<leader>csa", ":lua require('decisive').align_csv({})<cr>")
-- map("n", "<leader>csA", ":lua require('decisive').align_csv_clear({})<cr>")
-- map("n", "[c", ":lua require('decisive').align_csv_prev_col()<cr>")
-- map("n", "]c", ":lua require('decisive').align_csv_next_col()<cr>")

-- map("n", "<leader>H", function() --toggle htop in term
--     _G.htop:toggle()
-- end)

-- map("n", "<leader>ma", function() --quick make in dir of buffer
-- 	local bufdir = vim.fn.expand("%:p:h")
-- 	vim.cmd("lcd " .. bufdir)
-- 	vim.cmd("!sudo make uninstall && sudo make clean install %")
-- end)

-- map("n", "<leader>n", function() --toggle relative vs absolute line numbers
-- 	if vim.wo.relativenumber then
-- 		vim.wo.relativenumber = false
-- 		vim.wo.number = true
-- 	else
-- 		vim.wo.relativenumber = true
-- 	end
-- end)
