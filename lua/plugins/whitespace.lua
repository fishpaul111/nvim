return {
  "johnfrankmorgan/whitespace.nvim",
  main = "whitespace-nvim",
  opts = {
    ignored_filetypes = {
      "TelescopePrompt",
      "snacks_picker_input",
      "Trouble",
      "help",
      "dashboard",
      "alpha",
      "git",
      "NvimTree",
      "markdown",
    },
  },
  config = function(_, opts)
    local whitespace = require("whitespace-nvim")
    whitespace.setup(opts)
    vim.api.nvim_create_user_command("StripTrailingWhitespace", whitespace.trim, {
      desc = "Strip trailing whitespace in the current buffer",
    })

    vim.api.nvim_create_autocmd("BufWritePre", {
      group = vim.api.nvim_create_augroup("user_whitespace", { clear = true }),
      desc = "Strip trailing whitespace before saving",
      callback = function(event)
        local buf = event.buf
        local buffer_opts = vim.bo[buf]
        local path = vim.api.nvim_buf_get_name(buf)
        local policy = vim.b[buf].editorconfig or {}
        if
          buffer_opts.buftype == ""
          and buffer_opts.modifiable
          and not buffer_opts.binary
          and not vim.tbl_contains(opts.ignored_filetypes, buffer_opts.filetype)
          and not path:lower():match("%.md$")
          and policy.trim_trailing_whitespace == nil
        then
          vim.api.nvim_buf_call(buf, function()
            vim.cmd.StripTrailingWhitespace()
          end)
        end
      end,
    })
  end,
}
