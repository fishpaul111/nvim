local M = {}
local work = require("config.work_hooks")

local marker_name = ".nvim-clang-format"
local supported_pins = { ["13"] = true, ["22"] = true }
local default_clang_formats = { "clang-format-22", "clang-format", "clang-format-13" }

local stylua = "stylua"
local ruff = "ruff"
local shfmt = "shfmt"
M.dependencies = {
  { name = "clang-format", commands = default_clang_formats, reason = "C and C++ formatting" },
  { name = stylua, commands = { stylua }, reason = "Lua formatting" },
  { name = ruff, commands = { ruff }, reason = "Python formatting" },
  { name = shfmt, commands = { shfmt }, reason = "shell formatting" },
}

-- Display a formatter warning to the user.
local function warn(message)
  vim.notify(message, vim.log.levels.WARN, { title = "Run formatter" })
end

-- Run a formatter command and return its output, warning on failure unless quiet.
local function run_command(argv, stdin, settings, quiet)
  -- Convert process-launch failures into a result instead of throwing.
  local ok, result = pcall(function()
    return vim.system(argv, vim.tbl_extend("force", { stdin = stdin, text = true }, settings or {})):wait(10000)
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

-- Resolve a requested clang-format version, including the Garmin installation path.
local function find_clang_version(version, allow_garmin, cli)
  local command = "clang-format-" .. version
  local candidates = allow_garmin and { "~/.local/garmin_clang_format/" .. command, command } or { command }
  local found = first_available(candidates, cli)
  if found then
    return found
  end
  if cli.has("clang-format") then
    local reported = run_command({ "clang-format", "--version" }, nil, nil, true)
    if reported and reported:match("version%s+(%d+)") == version then
      return "clang-format"
    end
  end
end

-- Build clang-format arguments using the project's version pin or default.
local function clang_args(path, cli, project)
  local is_work_project = project and project.clang
  local work_version = work.clang_version(path, is_work_project and "9" or nil)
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
    command = find_clang_version(version, is_work_project or work_version ~= nil, cli)
    if not command then
      warn(marker .. " requires clang-format " .. version .. ". Install clang-format-" .. version .. ".")
      return nil
    end
  else
    command = work_version and find_clang_version(work_version, true, cli)
    if not command then
      command = first_available(default_clang_formats, cli)
      if not command then
        warn("Install clang-format for C and C++ formatting. See lua/config/DEPENDENCIES.md.")
        return nil
      end
      if work_version then
        vim.notify_once(
          "Garmin's clang-format " .. work_version .. " is unavailable; using " .. command .. ".",
          vim.log.levels.INFO,
          { title = "Run formatter" }
        )
      end
    end
  end
  return { command, "--style=file", "--fallback-style=LLVM", "--assume-filename=" .. path }
end

-- Select formatter arguments and settings for the file's type and project.
local function formatter_args(path, filetype, cli)
  local project = work.project(path)
  if project and work.excluded(path, project, "exclude") then
    warn("This file is excluded by the work project's pre-commit config.")
    return nil
  end
  local clang_types = { java = true, javascript = true, objc = true, cs = true }
  if filetype == "c" or filetype == "cpp" or (project and project.extra_clang_types and clang_types[filetype]) then
    return clang_args(path, cli, project)
  elseif filetype == "lua" then
    local argv = { stylua, "--search-parent-directories", "--stdin-filepath", path }
    if vim.fs.relpath(vim.fn.stdpath("config"), path) then
      vim.list_extend(argv, { "--indent-type", "Spaces", "--indent-width", "2" })
    end
    argv[#argv + 1] = "-"
    return argv
  elseif filetype == "python" then
    if project then
      return work.python_formatter(path, project)
    end
    return { ruff, "format", "--stdin-filename", path, "-" }
  elseif filetype == "sh" or filetype == "bash" then
    return { shfmt, "--filename", path, "-" }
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
  local argv, settings = formatter_args(path, opts.filetype, cli)
  if not argv or not cli.ensure(argv[1]) then
    return
  end
  local original = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if #original == 1 and original[1] == "" then
    return
  end
  local input = table.concat(original, "\n") .. (opts.endofline and "\n" or "")
  local output = run_command(argv, input, settings)
  -- Ruff can return no stdout for a file excluded by the wrapper's config.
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
