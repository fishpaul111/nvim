-- theme choice is saved in a file for persistence on restart
-- lualine follows the active colorscheme automatically

local theme_file = vim.fn.stdpath("config") .. "/lua/config/saved_theme"
local M = {}

-- Apply the colorscheme name saved for the next Neovim startup.
function M.load()
  local file = io.open(theme_file, "r")
  local theme = "lukin"
  if file then
    local saved = vim.trim(file:read("*l") or "")
    file:close()
    if saved ~= "" then
      theme = saved
    end
  end

  local ok, err = pcall(vim.cmd.colorscheme, theme)
  if not ok then
    vim.notify(tostring(err) .. "; using lukin instead", vim.log.levels.WARN)
    vim.cmd.colorscheme("lukin")
  end
end

return M
