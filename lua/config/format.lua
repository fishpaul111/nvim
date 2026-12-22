local M = {}

local marker_name = ".nvim-clang-format"
local supported_pins = { ["13"] = true, ["22"] = true }
local default_clang_formats = { "clang-format-22", "clang-format", "clang-format-13" }

local stylua = "stylua"
local ruff = "ruff"
local shfmt = "shfmt"
local prettier = "prettier"
M.dependencies = {
  { name = "clang-format", commands = default_clang_formats, reason = "C and C++ formatting" },
  { name = stylua, commands = { stylua }, reason = "Lua formatting" },
  { name = ruff, commands = { ruff }, reason = "Python formatting" },
  { name = shfmt, commands = { shfmt }, reason = "Shell formatting" },
  { name = prettier, commands = { prettier }, reason = "Markdown formatting" },
}

-- Display a formatter warning to the user.
local function warn(message)
  vim.notify(message, vim.log.levels.WARN, { title = "Run formatter" })
end

-- Run a formatter command and return its output, warning on failure unless quiet.
local function run_command(argv, stdin, quiet)
  -- Convert process-launch failures into a result instead of throwing.
  local ok, result = pcall(function()
    return vim.system(argv, { stdin = stdin, text = true }):wait(10000)
  end)
  if not ok or result.code ~= 0 then
    local detail = ok and vim.trim(result.stderr or "") or tostring(result)
    if ok and detail == "" then
      detail = "exit code " .. result.code
    end
    if not quiet then
      warn(argv[1] .. ": " .. detail)
    end
    return nil
  end
  return result.stdout or ""
end

-- Return the first available executable from a list of candidates.
local function first_available(commands, cli)
  for _, command in ipairs(commands) do
    if cli.has(command) then
      return cli.command(command)
    end
  end
end

-- Resolve a requested clang-format version.
local function find_clang_version(version, cli)
  local command = "clang-format-" .. version
  if cli.has(command) then
    return cli.command(command)
  end
  if cli.has("clang-format") then
    local reported = run_command({ "clang-format", "--version" }, nil, true)
    if reported and reported:match("version%s+(%d+)") == version then
      return "clang-format"
    end
  end
end

-- Build clang-format arguments using the project's version pin or default.
local function clang_args(path, cli)
  local marker = vim.fs.find(marker_name, { path = vim.fs.dirname(path), upward = true, type = "file" })[1]
  local command
  if marker then
    local ok, lines = pcall(vim.fn.readfile, marker, "", 2)
    if not ok then
      warn("Could not read " .. marker)
      return nil
    end
    local version = vim.trim(lines[1] or "")
    if #lines ~= 1 or not supported_pins[version] then
      warn(marker .. " must contain one line with 13 or 22.")
      return nil
    end
    command = find_clang_version(version, cli)
    if not command then
      warn(marker .. " requires clang-format " .. version .. ". Install clang-format-" .. version .. ".")
      return nil
    end
  else
    command = first_available(default_clang_formats, cli)
    if not command then
      warn("Install clang-format for C and C++ formatting. See doc/DEPENDENCIES.md.")
      return nil
    end
  end
  return { command, "--style=file", "--fallback-style=LLVM", "--assume-filename=" .. path }
end

-- Select formatter arguments for the file's type.
local function formatter_args(path, filetype, cli)
  if filetype == "c" or filetype == "cpp" then
    return clang_args(path, cli)
  elseif filetype == "lua" then
    local argv = { stylua, "--search-parent-directories", "--stdin-filepath", path }
    if vim.fs.relpath(vim.fn.stdpath("config"), path) then
      vim.list_extend(argv, { "--indent-type", "Spaces", "--indent-width", "2" })
    end
    argv[#argv + 1] = "-"
    return argv
  elseif filetype == "python" then
    return { ruff, "format", "--stdin-filename", path, "-" }
  elseif filetype == "sh" or filetype == "bash" then
    return { shfmt, "--filename", path, "-" }
  elseif filetype == "zsh" then
    return { shfmt, "-ln", "zsh", "-i", "2", "--filename", path, "-" }
  elseif filetype == "markdown" then
    return {
      prettier,
      "--parser",
      "markdown",
      "--prose-wrap",
      "always",
      "--print-width",
      "100",
      "--stdin-filepath",
      path,
    }
  end
  warn("No formatter configured for " .. (filetype ~= "" and filetype or "this filetype") .. ".")
end

-- Format the current editable file while preserving its view and newline policy.
function M.run()
  local buf = vim.api.nvim_get_current_buf()
  local opts = vim.bo[buf]
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" or opts.buftype ~= "" or not opts.modifiable or opts.binary then
    warn("Open a named, editable text file to format it.")
    return
  end

  local cli = require("config.cli")
  local argv = formatter_args(path, opts.filetype, cli)
  if not argv or not cli.ensure(argv[1]) then
    return
  end
  local original = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if #original == 1 and original[1] == "" then
    return
  end
  local input = table.concat(original, "\n") .. (opts.endofline and "\n" or "")
  local output = run_command(argv, input)
  -- Ruff can return no stdout for an excluded file.
  if not output or (opts.filetype == "python" and output == "") then
    return
  end

  local lines = vim.split((output:gsub("\n$", "")), "\n", { plain = true })
  if not vim.deep_equal(lines, original) then
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.fn.winrestview(view)
  end
  local editorconfig = vim.b[buf].editorconfig
  local endofline = output:sub(-1) == "\n"
  if
    (type(editorconfig) ~= "table" or editorconfig.insert_final_newline ~= "false") and opts.endofline ~= endofline
  then
    opts.endofline = endofline
    opts.modified = true
  end
end

return M
