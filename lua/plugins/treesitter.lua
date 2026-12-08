local treesitter = require("nvim-treesitter")
local cli = require("config.cli")

treesitter.setup()

-- nvim-treesitter invokes the external CLI here to fetch and compile parsers.
if cli.can_install_treesitter() then
  treesitter.install({
    "bash",
    "c",
    "css",
    "cpp",
    "go",
    "html",
    "java",
    "javascript",
    "json",
    "lua",
    "markdown",
    "markdown_inline",
    "python",
    "rust",
    "tsx",
    "typescript",
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "bash",
    "sh",
    "c",
    "css",
    "cpp",
    "go",
    "html",
    "java",
    "javascript",
    "json",
    "lua",
    "markdown",
    "python",
    "rust",
    "typescript",
    "typescriptreact",
  },
  callback = function()
    local ok = pcall(vim.treesitter.start)
    if ok then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
