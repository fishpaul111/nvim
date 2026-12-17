local has_git = require("config.cli").has("git")
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  if not has_git then
    return
  end

  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("Could not clone lazy.nvim:\n" .. output, vim.log.levels.ERROR)
    return
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  install = { missing = has_git, colorscheme = { "lukin" } },
  pkg = { enabled = false },
  rocks = { enabled = false },
  performance = { rtp = { reset = false } }, -- turn runtime path reset off
})
