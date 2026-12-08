local treesitter = require("nvim-treesitter")

treesitter.setup()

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
