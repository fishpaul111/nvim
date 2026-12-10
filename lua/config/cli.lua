local M = {}

local dependencies = {
  { name = "git", commands = { "git" }, reason = "plugin installation and Git integrations" },
  { name = "curl", commands = { "curl" }, reason = "downloads for Mason tools" },
  { name = "unzip", commands = { "unzip" }, reason = "extracting Mason tool archives" },
  { name = "node", commands = { "node" }, reason = "running Pyright" },
  { name = "npm", commands = { "npm" }, reason = "installing Pyright with Mason" },
  { name = "fzf", commands = { "fzf" }, reason = "fuzzy finder mappings" },
  { name = "rg", commands = { "rg" }, reason = "search mappings" },
  {
    name = "clipboard provider (xclip, xsel, wl-clipboard, pbcopy, or win32yank)",
    reason = "the unnamedplus system clipboard",
    -- Check whether any supported clipboard provider is installed.
    available = function()
      return M.has_clipboard_provider()
    end,
  },
}
vim.list_extend(dependencies, require("config.format").dependencies)

-- Normalize an executable command path before checking or running it.
function M.command(command)
  return vim.fs.normalize(command)
end

-- Check whether an executable is available on PATH.
function M.has(command)
  return vim.fn.executable(M.command(command)) == 1
end

-- Return whether at least one command in a list is available.
function M.has_any(commands)
  for _, command in ipairs(commands) do
    if M.has(command) then
      return true
    end
  end
  return false
end

-- Detect whether a supported system clipboard provider is installed.
function M.has_clipboard_provider()
  return M.has_any({ "xclip", "xsel", "win32yank", "win32yank.exe" })
    or (M.has("wl-copy") and M.has("wl-paste"))
    or (M.has("pbcopy") and M.has("pbpaste"))
end

-- Check for a command and warn once when it is missing.
function M.ensure(command)
  if M.has(command) then
    return true
  end
  vim.notify_once(
    "Missing executable: " .. M.command(command) .. ". See lua/config/DEPENDENCIES.md for setup instructions.",
    vim.log.levels.WARN,
    { title = "Neovim dependency" }
  )
  return false
end

-- Notify once about command-line dependencies that are missing.
function M.report_missing()
  if M.reported then
    return
  end

  local missing = {}
  for _, dependency in ipairs(dependencies) do
    local available = dependency.available and dependency.available() or M.has_any(dependency.commands or {})
    if not available then
      table.insert(missing, string.format("%s — %s", dependency.name, dependency.reason))
    end
  end

  if #missing == 0 then
    M.reported = true
    return
  end

  M.reported = true
  -- Defer the dependency notice until Neovim can display it safely.
  vim.schedule(function()
    vim.notify(
      table.concat({
        "Missing command line programs:",
        "  " .. table.concat(missing, "\n  "),
        "Install the tools you need; see lua/config/DEPENDENCIES.md for setup instructions.",
      }, "\n"),
      vim.log.levels.WARN,
      { title = "Neovim setup" }
    )
  end)
end

return M
