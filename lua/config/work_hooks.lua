local M = {}

local fit = "/grmn/prj/fit/"
local projects = {
  {
    root = fit .. "machamp/",
    target = "py38",
    clang = true,
    exclude = { "^PMA/.*%.pb%.[ch]$", "^FIT/", "^PB/", "^configs/.*%.cobra%.cfg$" },
  },
  {
    root = fit .. "machop/",
    target = "py310",
    preserve_quotes = true,
    clang = true,
    extra_clang_types = true,
    exclude = { "^APP/imu_fusion/AHRS/madgwick_revised" },
    exclude_eof = { "^bootloaders/", "%.cobra%.cfg$", "^prj/fit/config%.csv" },
  },
  {
    root = fit .. "savanna/",
    target = "py310",
    preserve_quotes = true,
    clang = true,
    extra_clang_types = true,
    exclude = { "^test/tools/bin/libftdi1%-config$" },
    exclude_eof = { "^bootloaders/", "%.cobra%.cfg$" },
  },
  {
    -- Add more project configurations here.
  },
}

-- Return the work-project configuration that owns a path, if any.
function M.project(path)
  if type(path) ~= "string" or path == "" then
    return
  end
  for _, project in ipairs(projects) do
    if project.root and vim.startswith(path, project.root) then
      return project
    end
  end
end

-- Check whether a path matches one of a project's exclusion patterns.
function M.excluded(path, project, key)
  local relative = path:sub(#project.root + 1)
  for _, pattern in ipairs(project[key] or {}) do
    if relative:find(pattern) then
      return true
    end
  end
  return false
end

-- Find an executable in a cached pre-commit environment for a repository revision.
function M.executable(repo, rev, name)
  local cache = vim.env.PRE_COMMIT_HOME or vim.fs.joinpath(vim.env.XDG_CACHE_HOME or "~/.cache", "pre-commit")
  cache = vim.fs.normalize(cache)
  local dirs = vim.uv.fs_scandir(cache)
  if not dirs then
    return nil
  end
  while true do
    local dir, kind = vim.uv.fs_scandir_next(dirs)
    if not dir then
      return nil
    end
    if kind == "directory" and vim.startswith(dir, "repo") then
      local path = vim.fs.joinpath(cache, dir)
      local fetch = io.open(vim.fs.joinpath(path, ".git", "FETCH_HEAD"), "r")
      if fetch then
        local source = fetch:read("*l") or ""
        fetch:close()
        if source:find("tag '" .. rev .. "'", 1, true) and vim.endswith(source, "/" .. repo) then
          for _, executable in ipairs(vim.fn.globpath(path, "py_env-*/bin/" .. name, false, true)) do
            if vim.fn.executable(executable) == 1 then
              return executable
            end
          end
        end
      end
    end
  end
end

-- Find a Garmin clang-format version pin in the nearest applicable style file.
function M.clang_version(path, default)
  local found_style = false
  for dir in vim.fs.parents(path) do
    local style = io.open(vim.fs.joinpath(dir, ".clang-format"), "r")
      or io.open(vim.fs.joinpath(dir, "_clang-format"), "r")
    if style then
      found_style = true
      local first = style:read("*l") or ""
      local body = style:read("*a") or ""
      style:close()
      local version = first:match("^#!?[ \t]*garmin%-clang%-format%-(%d+)%s*$")
      if version then
        return version
      end
      if not (first .. "\n" .. body):match("BasedOnStyle:%s*['\"]?InheritParentConfig%f[%W]") then
        break
      end
    end
  end
  return found_style and default or nil
end

-- Build formatter arguments and environment for a project's Ruff wrapper.
function M.python_formatter(path, project)
  local rev = project.ruff_rev or "production/3.9.0"
  local wrapper = M.executable("technology/codingstandards", rev, "garmin-ruff-format")
  local argv = wrapper and { wrapper } or { "ruff", "format" }
  argv[#argv + 1] = "--target-version=" .. project.target
  if project.preserve_quotes then
    vim.list_extend(argv, { "--config", 'format.quote-style = "preserve"' })
  end
  vim.list_extend(argv, { "--stdin-filename", path, "-" })
  local settings = { cwd = project.root }
  if wrapper then
    settings.env = { PATH = vim.fs.dirname(wrapper) .. ":" .. (vim.env.PATH or "") }
  end
  return argv, settings
end

-- Resolve a project-pinned whitespace hook, falling back to PATH.
function M.whitespace_fixer(name, project)
  return (project and M.executable("external/tools/pre-commit-hooks", "production/v6.0.0.garmin.2", name))
    or (vim.fn.executable(name) == 1 and name or nil)
end

return M
