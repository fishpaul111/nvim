local M = {}
local work = require("config.work_hooks")
local namespace = vim.api.nvim_create_namespace("whitespace")
local format_names = { unix = "LF", dos = "CRLF", mac = "CR" }
local editorconfig_formats = { lf = "unix", crlf = "dos", cr = "mac" }
local ending = { unix = "\n", dos = "\r\n", mac = "\r" }

-- Return whether a buffer contains a named, editable text file.
local function is_text(buf)
  local opts = vim.bo[buf]
  local name = vim.api.nvim_buf_get_name(buf)
  return opts.buftype == "" and not opts.binary and type(name) == "string" and name ~= ""
end

-- Return whether a buffer's file name has a Markdown extension.
local function is_markdown(buf)
  return vim.endswith(vim.api.nvim_buf_get_name(buf):lower(), ".md")
end

-- Resolve EditorConfig and project rules for the buffer, or return nil if excluded.
local function policy_for(buf)
  local policy = vim.b[buf].editorconfig
  policy = type(policy) == "table" and policy or {}
  local path = vim.api.nvim_buf_get_name(buf)
  local project = work.project(path)
  if project then
    if work.excluded(path, project, "exclude") then
      return nil
    end
    if work.excluded(path, project, "exclude_eof") then
      policy.insert_final_newline = "false"
    end
  end
  return policy, project
end

-- Diagnose whitespace and newline issues in a loaded text buffer.
local function check(buf, saved)
  if not vim.api.nvim_buf_is_loaded(buf) or not is_text(buf) then
    return
  end

  local opts = vim.bo[buf]
  local policy = policy_for(buf)
  if not policy then
    vim.diagnostic.reset(namespace, buf)
    return
  end
  local markdown = is_markdown(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local issues = {}
  -- Append a diagnostic using the buffer's zero-based row and column coordinates.
  local function add(row, col, message, end_col)
    issues[#issues + 1] = {
      lnum = row,
      col = col,
      end_col = end_col,
      message = message,
      severity = vim.diagnostic.severity.WARN,
      source = "whitespace",
    }
  end

  for i, line in ipairs(lines) do
    local cr = line:find("\r", 1, true)
    if cr then
      add(i - 1, cr - 1, "Unexpected carriage return; check for mixed line endings", cr)
    end
    local text = line:gsub("\r$", "")
    local trailing = text:find("[ \t\v\f]+$")
    if trailing and policy.trim_trailing_whitespace ~= "false" then
      local keep = markdown and trailing > 1 and text:sub(-2) == "  " and 2 or 0
      if trailing <= #text - keep then
        add(i - 1, trailing - 1, "Trailing whitespace", #text - keep)
      end
    end
  end

  local last = #lines
  if
    (last > 1 or lines[1] ~= "")
    and policy.insert_final_newline ~= "false"
    and not (opts.endofline or (saved and opts.fixendofline))
  then
    add(last - 1, #lines[last], "Missing final newline")
  elseif last > 1 and lines[last] == "" and policy.insert_final_newline ~= "false" then
    add(last - 1, 0, "Extra blank line at end of file")
  end

  local expected = editorconfig_formats[policy.end_of_line] or vim.b[buf].whitespace_original_format
  local on_disk = vim.b[buf].whitespace_saved_format
  if expected and on_disk and on_disk ~= expected then
    add(0, 0, "Expected " .. format_names[expected] .. " line endings; file has " .. format_names[on_disk])
  elseif expected and opts.fileformat ~= expected then
    add(
      0,
      0,
      "Writing this buffer will change line endings from "
        .. format_names[expected]
        .. " to "
        .. format_names[opts.fileformat]
    )
  end
  vim.diagnostic.set(namespace, buf, issues)
end

-- Detect a uniform line-ending format in text, returning nil for mixed or absent endings.
local function uniform_format(text)
  local rest, crlf = text:gsub("\r\n", "")
  local lf = rest:find("\n", 1, true) ~= nil
  local cr = rest:find("\r", 1, true) ~= nil
  if crlf > 0 and not lf and not cr then
    return "dos"
  elseif crlf == 0 and lf and not cr then
    return "unix"
  elseif crlf == 0 and cr and not lf then
    return "mac"
  end
end

-- Apply the configured pre-commit whitespace hooks to a temporary copy of the text.
local function fix_copy(input, markdown, policy, project)
  local target = policy.end_of_line
  if not editorconfig_formats[target] then
    target = ({ unix = "lf", dos = "crlf", mac = "cr" })[uniform_format(input)] or "auto"
  end
  local path = vim.fn.tempname() .. (markdown and ".md" or ".txt")
  -- Catch file or hook errors so the temporary file can be removed afterward.
  local ok, output = pcall(function()
    local file = assert(io.open(path, "wb"))
    local written, err = file:write(input)
    local closed, close_err = file:close()
    assert(written, err)
    assert(closed, close_err)
    local hooks = {
      { "end-of-file-fixer", skip = policy.insert_final_newline == "false" },
      { "mixed-line-ending", "--fix=" .. target },
      { "trailing-whitespace-fixer", "--markdown-linebreak-ext=md", skip = policy.trim_trailing_whitespace == "false" },
    }
    for _, hook in ipairs(hooks) do
      if not hook.skip then
        local name = hook[1]
        local executable = work.whitespace_fixer(name, project)
        if not executable then
          error("Missing " .. name .. ". Install pre-commit-hooks; see lua/config/DEPENDENCIES.md.", 0)
        end
        hook[1] = executable
        hook[#hook + 1] = path
        local result = vim.system(hook, { text = true }):wait(10000)
        if result.code ~= 0 and (result.code ~= 1 or vim.trim(result.stderr or "") ~= "") then
          error(name .. ": " .. vim.trim((result.stderr or "") .. (result.stdout or "")))
        end
      end
    end
    file = assert(io.open(path, "rb"))
    local contents, read_err = file:read("*a")
    file:close()
    return assert(contents, read_err)
  end)
  vim.fn.delete(path)
  if not ok then
    vim.notify(output, vim.log.levels.WARN, { title = "Fix whitespace" })
    return nil
  end
  return output
end

-- Fix whitespace in the current buffer according to EditorConfig and project policy.
function M.fix()
  local buf = vim.api.nvim_get_current_buf()
  local opts = vim.bo[buf]
  if not is_text(buf) or not opts.modifiable then
    vim.notify("Open a named, editable text file to fix whitespace.", vim.log.levels.WARN)
    return
  end
  local original = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if #original == 1 and original[1] == "" and vim.api.nvim_buf_get_offset(buf, 1) == 0 then
    return
  end
  local policy, project = policy_for(buf)
  if not policy then
    vim.notify("This file is excluded by the work project's pre-commit config.", vim.log.levels.INFO)
    return
  end
  -- In a mixed file Neovim normally leaves literal CRs in its LF buffer.
  local format = table.concat(original, "\n"):find("\r", 1, true) and "unix" or opts.fileformat
  local input = table.concat(original, ending[format]) .. (opts.endofline and ending[format] or "")
  local output = fix_copy(input, is_markdown(buf), policy, project)
  if not output then
    return
  end
  local result_format = uniform_format(output) or opts.fileformat
  local normalized = output:gsub("\r\n", "\n"):gsub("\r", "\n")
  if policy.insert_final_newline == "false" and not opts.endofline then
    normalized = normalized:gsub("\n$", "")
  end
  local eol = normalized:sub(-1) == "\n"
  local lines = vim.split((normalized:gsub("\n$", "")), "\n", { plain = true })
  if not vim.deep_equal(original, lines) then
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.fn.winrestview(view)
  end
  if opts.fileformat ~= result_format or opts.endofline ~= eol then
    opts.fileformat = result_format
    opts.endofline = eol
    opts.modified = true
  end
  check(buf, false)
end

-- Register whitespace diagnostics and saved-format tracking autocmds.
function M.setup()
  local group = vim.api.nvim_create_augroup("user_whitespace", { clear = true })
  vim.diagnostic.config({ virtual_text = true }, namespace)

  vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = group,
    -- Capture the on-disk line-ending format, then check the new buffer.
    callback = function(event)
      local buf = event.buf
      if not is_text(buf) then
        return
      end
      -- Capture the detected format before EditorConfig applies any project preference.
      local observed
      if event.event == "BufReadPost" and (vim.bo[buf].endofline or vim.api.nvim_buf_line_count(buf) > 1) then
        observed = vim.bo[buf].fileformat
      end
      vim.b[buf].whitespace_original_format = observed
      vim.b[buf].whitespace_saved_format = observed
      -- Wait until the buffer event completes before querying its final state.
      vim.schedule(function()
        check(buf, false)
      end)
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    -- Refresh the saved format after writes and recheck newline diagnostics.
    callback = function(event)
      local buf = event.buf
      if not is_text(buf) or vim.fn.fnamemodify(event.match, ":p") ~= vim.api.nvim_buf_get_name(buf) then
        return
      end
      local opts = vim.bo[buf]
      local format_override = vim.v.cmdarg:match("%s%+%+ff=(%a+)") or vim.v.cmdarg:match("%s%+%+fileformat=(%a+)")
      local observed
      if opts.endofline or opts.fixendofline or vim.api.nvim_buf_line_count(buf) > 1 then
        observed = format_override or opts.fileformat
      end
      vim.b[buf].whitespace_saved_format = observed
      if not vim.b[buf].whitespace_original_format then
        vim.b[buf].whitespace_original_format = observed
      end
      check(buf, true)
    end,
  })
end

return M
