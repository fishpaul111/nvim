-- AUTO INSTALL VIM-PLUG AND PLUGINS ON IF NOT FOUND --
local cli = require("config.cli")
cli.report_missing()

local data_dir = vim.fn.stdpath("data")
local plug_path = data_dir .. "/site/autoload/plug.vim"
if vim.fn.filereadable(plug_path) == 0 then
  -- vim-plug needs curl to bootstrap itself and git to download plugins.
  if not cli.has("curl") or not cli.has("git") then
    return
  end
  local download = vim
    .system({
      "curl",
      "-fsSL",
      "--create-dirs",
      "-o",
      plug_path,
      "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim",
    }, { text = true })
    :wait()
  if download.code ~= 0 then
    vim.notify("Could not download vim-plug: " .. download.stderr, vim.log.levels.ERROR)
    return
  end
  vim.o.runtimepath = vim.o.runtimepath
end

local vim = vim
local Plug = vim.fn["plug#"]

-- DEFINE PLUGINS --
vim.g.start_time = vim.fn.reltime()
vim.g.loaded_netrw = 1
vim.loader.enable()
vim.call("plug#begin")

Plug("catppuccin/nvim", { ["as"] = "catppuccin" }) --colorscheme
Plug("rose-pine/neovim", { ["as"] = "rose-pine" }) --colorscheme
Plug("nvim-lualine/lualine.nvim") --statusline
Plug("nvim-tree/nvim-web-devicons") --pretty icons
Plug("folke/which-key.nvim") --mappings popup
Plug("romgrk/barbar.nvim") --better buffer tabs
Plug("goolord/alpha-nvim") --pretty startup
Plug("nvim-treesitter/nvim-treesitter") --improved syntax
Plug("nvim-tree/nvim-tree.lua") --file explorer
Plug("windwp/nvim-autopairs") --autopairs
Plug("lewis6991/gitsigns.nvim") --git status in editor
Plug("numToStr/Comment.nvim") --easier comments
Plug("catgoose/nvim-colorizer.lua", { ["as"] = "nvim-colorizer-maintained" }) --hightlight for hex colors
Plug("ibhagwan/fzf-lua") --fuzzy finder and grep
Plug("MeanderingProgrammer/render-markdown.nvim") --render md inline
Plug("emmanueltouzery/decisive.nvim") --view csv files
Plug("j-hui/fidget.nvim") --LSP status
Plug("neovim/nvim-lspconfig") --LSP plugin for nvim
Plug("mason-org/mason.nvim") --package manager external editor tooling
Plug("mason-org/mason-lspconfig.nvim") --link mason and lspconfig plugins
Plug("WhoIsSethDaniel/mason-tool-installer.nvim") --install tools for mason

vim.call("plug#end")

-- Wait until vim-plug has installed the plugins before loading their Lua setup.
for _, plugin in pairs(vim.g.plugs) do
  if vim.fn.isdirectory(plugin.dir) == 0 then
    if cli.has("git") then
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          vim.cmd("PlugInstall --sync")
          vim.notify("Restart Neovim to load the installed plugins.")
        end,
      })
    end
    return
  end
end

-- DEFINE REQUIREMENTS --
-- local configs
require("config.theme")
require("config.mappings")
require("config.options")
require("config.autocmd")
require("config.whitespace").setup()

-- plugins
require("plugins.alpha")
require("plugins.autopairs")
require("plugins.barbar")
require("plugins.colorizer")
require("plugins.colorscheme")
require("plugins.comment")
require("plugins.fzf-lua")
require("plugins.gitsigns")
require("plugins.lualine")
require("plugins.nvim-tree")
require("plugins.render-markdown")
require("plugins.treesitter")
require("plugins.which-key")
require("plugins.lsp")

load_theme()
