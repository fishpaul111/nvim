local options = {
  laststatus = 3,
  ruler = false, --disable extra numbering
  showmode = false, --not needed due to lualine
  showcmd = false,
  wrap = true, --toggle bound to leader W
  mouse = "a", --enable mouse
  clipboard = require("config.cli").has_clipboard_provider() and "unnamedplus" or "", --system clipboard integration
  history = 100, --command line history
  swapfile = false, --swap just gets in the way, usually
  backup = false,
  undofile = true, --undos are saved to file
  fixendofline = false, -- preserve a missing final newline unless EditorConfig says otherwise
  cursorline = true, --highlight line
  ttyfast = true, --faster scrolling
  smoothscroll = true,
  title = true, --automatic window titlebar

  number = true, --numbering lines
  relativenumber = true, --toggle bound to leader nn
  numberwidth = 4,

  expandtab = true, -- insert spaces instead of literal tab characters
  smarttab = true,
  cindent = true,
  autoindent = true,
  tabstop = 2, -- visual width of a literal tab
  shiftwidth = 2, -- spaces used for each indentation level
  softtabstop = 2, -- spaces inserted or deleted by Tab and Backspace

  foldmethod = "expr",
  foldlevel = 99, --disable folding, lower #s enable
  foldexpr = "v:lua.vim.treesitter.foldexpr()",

  termguicolors = true,

  ignorecase = true, --ignore case while searching
  smartcase = true, --but do not ignore if caps are used

  conceallevel = 2, --markdown conceal
  concealcursor = "nc",

  splitkeep = "screen", --stablizie window open/close
}

for k, v in pairs(options) do
  vim.opt[k] = v
end

vim.diagnostic.config({
  signs = false,
})

vim.filetype.add({
  extension = {
    gitconfig = "gitconfig",
  },
})
