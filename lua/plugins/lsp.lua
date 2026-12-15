-- ** TAKEN FROM KICKSTART.NVIM **

-- [[ LSP Configuration ]]
-- Brief aside: **What is LSP?**
--
-- LSP is an initialism you've probably heard, but might not understand what it is.
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a particular
-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
-- processes that communicate with some "client" - in this case, Neovim!
--
-- LSP provides Neovim with features like:
--  - Go to definition
--  - Find references
--  - Autocompletion
--  - Symbol Search
--  - and more!
--
-- Thus, Language Servers are external tools that must be installed separately from
-- Neovim. This is where `mason` and related plugins come into play.
--
-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
-- and elegantly composed help section, `:help lsp-vs-treesitter`

local function setup_lsp_mappings()
  local highlight_group = vim.api.nvim_create_augroup("lsp-highlight", { clear = true })
  vim.api.nvim_create_autocmd("LspDetach", {
    group = highlight_group,
    callback = function(event)
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = "textDocument/documentHighlight" })) do
        if client.id ~= event.data.client_id then
          return
        end
      end
      vim.api.nvim_buf_call(event.buf, vim.lsp.buf.clear_references)
      vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = event.buf })
    end,
  })
  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if not client then
        return
      end

      local function map(key, method, action, desc)
        if client:supports_method("textDocument/" .. method, event.buf) then
          vim.keymap.set("n", "<leader>l" .. key, action, { buffer = event.buf, desc = desc })
        end
      end

      map("d", "definition", vim.lsp.buf.definition, "Go to definition")
      map("D", "declaration", vim.lsp.buf.declaration, "Go to declaration")
      if client:supports_method("textDocument/definition", event.buf) then
        vim.keymap.set("n", "<C-LeftMouse>", vim.lsp.buf.definition, {
          buffer = event.buf,
          desc = "Go to definition",
        })
      end
      map("r", "references", vim.lsp.buf.references, "Find references")
      map("i", "implementation", vim.lsp.buf.implementation, "Go to implementation")
      map("t", "typeDefinition", vim.lsp.buf.type_definition, "Go to type definition")
      map("n", "rename", vim.lsp.buf.rename, "Rename symbol")
      map("a", "codeAction", vim.lsp.buf.code_action, "Code actions")
      map("k", "hover", vim.lsp.buf.hover, "Show hover documentation")
      map("h", "inlayHint", function()
        local filter = { bufnr = event.buf }
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
      end, "Toggle inlay hints")
      vim.keymap.set("n", "<leader>lR", function()
        local clients = vim.lsp.get_clients({ bufnr = event.buf })
        if #clients == 0 then
          vim.notify("No LSP client attached to this buffer", vim.log.levels.WARN)
          return
        end

        for _, attached_client in ipairs(clients) do
          vim.lsp.stop_client(attached_client.id)
        end

        vim.defer_fn(function()
          vim.cmd.edit()
        end, 100)
      end, { buffer = event.buf, desc = "Restart LSP" })

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      if
        client:supports_method("textDocument/documentHighlight", event.buf)
        and #vim.api.nvim_get_autocmds({ group = highlight_group, buffer = event.buf, event = "CursorHold" }) == 0
      then
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
          buffer = event.buf,
          group = highlight_group,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
          buffer = event.buf,
          group = highlight_group,
          callback = vim.lsp.buf.clear_references,
        })
      end
    end,
  })
end

-- Enable the following language servers
--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--  See `:help lsp-config` for information about keys and how to configure
---@type table<string, vim.lsp.Config>
local servers = {
  bashls = {},
  ruff = {
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false
    end,
  },
  clangd = {},
  -- gopls = {},
  pyright = {},
  -- tsc = {},
  --
  -- Some languages (like rust) have entire language plugins that can be useful:
  --    https://github.com/mrcjkb/rustaceanvim
  --
  -- But for many setups, the LSP (`rust_analyzer`) will work just fine
  -- rust_analyzer = {},

  -- Special Lua Config, as recommended by neovim help docs
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if
          path ~= vim.fn.stdpath("config")
          and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
        then
          return
        end
      end

      local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
      client.config.settings.Lua = vim.tbl_deep_extend("force", current_settings.Lua, {
        runtime = {
          version = "LuaJIT",
          path = { "lua/?.lua", "lua/?/init.lua" },
        },
        workspace = {
          checkThirdParty = false,
          -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
          --  See https://github.com/neovim/nvim-lspconfig/issues/3189
          library = vim.api.nvim_get_runtime_file("", true),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = {
        format = { enable = false }, -- Disable formatting (formatting is done by stylua)
      },
    },
  },
}

return {
  { "j-hui/fidget.nvim", opts = {} },
  { "mason-org/mason.nvim", opts = {} },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "j-hui/fidget.nvim", "mason-org/mason.nvim" },
    config = function()
      setup_lsp_mappings()
      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = { automatic_enable = false },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason-lspconfig.nvim" },
    opts = { ensure_installed = vim.list_extend(vim.tbl_keys(servers), { "shellcheck", "stylua" }) },
  },
}
