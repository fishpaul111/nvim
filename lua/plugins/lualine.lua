local has_git = require("config.cli").has("git")

local diagnostics = {
  "diagnostics",
  sources = { "nvim_diagnostic" },
  sections = { "error", "warn" },
  symbols = { error = " ", warn = " " },
  colored = true,
  update_in_insert = false,
  always_visible = true,
  cond = function()
    return vim.bo.filetype ~= "markdown"
  end,
}

local diff = {
  "diff",
  colored = true,
  symbols = { added = " ", modified = " ", removed = " " },
  source = function()
    local status = vim.b.gitsigns_status_dict
    if status then
      return { added = status.added, modified = status.changed, removed = status.removed }
    end
  end,
}

local mode = {
  "mode",
  fmt = function(str)
    return "-- " .. str .. " --"
  end,
}

local branch = {
  "branch",
  icon = "",
}

local progress = function()
  local current_line = vim.fn.line(".")
  local total_lines = vim.fn.line("$")
  local line_ratio = current_line / total_lines
  return math.floor(line_ratio * 100) .. "%%"
end

local opts = {
  options = {
    icons_enabled = true,
    theme = "auto",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = { "alpha", "dashboard" },
    always_divide_middle = true,
  },

  sections = {
    lualine_a = has_git and { branch } or {},
    lualine_b = { mode },
    lualine_c = { diagnostics },
    lualine_x = has_git and { diff, "fileformat", "filetype" } or { "fileformat", "filetype" },
    lualine_y = { "location" },
    lualine_z = { progress },
  },
  extensions = { "nvim-tree" },
}

return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = opts,
}
