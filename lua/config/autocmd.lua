--useful stuff
local augroup = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

-- close nvim-tree if it's last buffer open
vim.api.nvim_create_autocmd("BufEnter", {
	pattern = "*",
	group = augroup,
	callback = function()
		if #vim.api.nvim_list_bufs() == 1 and vim.bo.filetype == "NvimTree" then
	vim.cmd("quit")
	end
	end,
})


-- auto-create missing dirs when saving a file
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

-- spellcheck in md
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	group = augroup,
	command = "setlocal spell wrap",
})


-- disable automatic comment on newline
vim.api.nvim_create_autocmd("FileType", {
		pattern = "*",
			group = augroup,
		callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
		end,
})


-- highlight text on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	pattern = "*",
	group = augroup,
	callback = function()
	vim.highlight.on_yank({ timeout = 300 })
	end,
})


-- reload files on external change
vim.api.nvim_create_autocmd("FocusGained", {
	pattern = "*",
	group = augroup,
	command = "checktime",
})


-- restore cursor pos on file open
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

vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    local startuptime = vim.fn.reltimefloat(vim.fn.reltime(vim.g.start_time))
    vim.g.startup_time_ms = string.format("%.2f ms", startuptime * 1000)
  end,
})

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
					if buf.buflisted and buf.buftype == "" and name ~= "" and buf.filetype ~= "NvimTree" and buf.filetype ~= "alpha" then
						return
					end
				end
			end

			local current = vim.api.nvim_get_current_buf()
			if vim.bo[current].filetype ~= "NvimTree" and vim.bo[current].filetype ~= "alpha" and vim.fn.exists(":Alpha") == 2 then
				vim.cmd("Alpha")
			end
		end)
	end,
})


vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "WinEnter" }, {
   pattern = "*",
   group = augroup,
   callback = function()
      if vim.o.nu and vim.api.nvim_get_mode().mode ~= "i" then
         vim.wo.relativenumber = true
      end
   end,
})

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "CmdlineEnter", "WinLeave" }, {
   pattern = "*",
   group = augroup,
   callback = function()
      if vim.o.nu then
         vim.wo.relativenumber = false
      end
   end,
})
