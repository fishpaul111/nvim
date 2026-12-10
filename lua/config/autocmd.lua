local augroup = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

-- Open the Alpha dashboard after the last regular listed buffer is deleted.
vim.api.nvim_create_autocmd("BufDelete", {
  group = augroup,
  callback = function(event)
    local deleted = vim.bo[event.buf]
    if deleted.filetype == "NvimTree" or deleted.filetype == "alpha" then
      return
    end

    vim.schedule(function()
      for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if bufnr ~= event.buf and vim.api.nvim_buf_is_valid(bufnr) then
          local buf = vim.bo[bufnr]
          local name = vim.api.nvim_buf_get_name(bufnr)
          if
            buf.buflisted
            and buf.buftype == ""
            and name ~= ""
            and buf.filetype ~= "NvimTree"
            and buf.filetype ~= "alpha"
          then
            return
          end
        end
      end

      local current = vim.api.nvim_get_current_buf()
      if
        vim.bo[current].filetype ~= "NvimTree"
        and vim.bo[current].filetype ~= "alpha"
        and vim.fn.exists(":Alpha") == 2
      then
        vim.cmd("Alpha")
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("QuitPre", {
  group = augroup,
  desc = "Close NvimTree when quitting the last editing window in the tab",
  nested = true,
  callback = function(event)
    if vim.bo[event.buf].filetype == "NvimTree" then
      return
    end

    local current = vim.api.nvim_get_current_win()
    if vim.api.nvim_win_get_config(current).relative ~= "" then
      return
    end

    local tree
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= current and vim.api.nvim_win_get_config(win).relative == "" then
        if vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "NvimTree" then
          return
        end
        tree = win
      end
    end

    if tree then
      vim.api.nvim_win_close(tree, false)
    end
  end,
})

-- Show relative line numbers when entering a buffer/window or returning to normal mode.
vim.api.nvim_create_autocmd({ "BufEnter", "CmdlineLeave", "FocusGained", "InsertLeave", "WinEnter" }, {
  pattern = "*",
  group = augroup,
  callback = function()
    if vim.o.nu and vim.api.nvim_get_mode().mode ~= "i" then
      vim.wo.relativenumber = true
    end
  end,
})

-- Hide relative line numbers while editing, using the command line, or leaving the window.
vim.api.nvim_create_autocmd({ "BufLeave", "CmdlineEnter", "FocusLost", "InsertEnter", "WinLeave" }, {
  pattern = "*",
  group = augroup,
  callback = function()
    if vim.o.nu then
      vim.wo.relativenumber = false
    end
  end,
})

-- Restore the cursor position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*",
  group = augroup,
  callback = function()
    local line = vim.fn.line("'\"")
    if line > 1 and line <= vim.fn.line("$") then
      vim.cmd("normal! g'\"")
    end
  end,
})

-- Create missing parent directories before saving a file.
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  group = augroup,
  callback = function()
    local dir = vim.fn.expand("<afile>:p:h")
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, "p")
    end
  end,
})

-- Disable automatic comment insertion on a new line.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  group = augroup,
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})

-- Enable spell checking and wrapping in Markdown files.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  group = augroup,
  command = "setlocal spell wrap",
})

-- Reload files when Neovim regains focus after an external change.
vim.api.nvim_create_autocmd("FocusGained", {
  pattern = "*",
  group = augroup,
  command = "checktime",
})

-- Highlight text after yanking.
vim.api.nvim_create_autocmd("TextYankPost", {
  pattern = "*",
  group = augroup,
  callback = function()
    vim.highlight.on_yank({ timeout = 300 })
  end,
})

-- Measure and store the editor's startup time after initialization.
vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    local startuptime = vim.fn.reltimefloat(vim.fn.reltime(vim.g.start_time))
    vim.g.startup_time_ms = string.format("%.2f ms", startuptime * 1000)
  end,
})
