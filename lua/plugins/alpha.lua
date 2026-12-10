return {
  "goolord/alpha-nvim",
  main = "alpha",
  opts = function()
    local dashboard = require("alpha.themes.dashboard")
    local config_dir = vim.fn.stdpath("config")
    dashboard.section.header.val = {
      [[                          ,]],
      [[               ()       _/{]],
      [[        ,_         o  .'   './`>]],
      [[        _}\_ O       / a ((  =<]],
      [[   <`\.'    '. o     '.,__,.'\_>]],
      [[    >    )) e \           \)]],
      [[   <_/'.,___,.']],
      [[          (/]],
    }

    dashboard.section.buttons.val = {
      dashboard.button("n", "  New file", ":ene <BAR> startinsert <CR>"),
      dashboard.button(
        "p",
        "󰍉  Find file",
        [[<cmd>lua if require("config.cli").ensure("fzf") then require("fzf-lua").files({ cwd = vim.g.startup_cwd }) end<CR>]]
      ),
      dashboard.button("e", "  Tree", ":NvimTreeOpen<CR>"),
      dashboard.button("d", "  Diff", "<cmd>DiffviewOpen<CR>"),
      dashboard.button("c", "  Config", "<cmd>edit " .. vim.fn.fnameescape(config_dir .. "/") .. "<CR>"),
      dashboard.button(
        "m",
        "  Mappings",
        "<cmd>edit " .. vim.fn.fnameescape(config_dir .. "/lua/config/mappings.lua") .. "<CR>"
      ),
      dashboard.button("q", "󰅙  Quit", ":q!<CR>"),
    }

    dashboard.section.footer.val = function()
      return vim.g.startup_time_ms or "[[]]"
    end

    dashboard.section.buttons.opts.hl = "Keyword"
    dashboard.opts.opts.noautocmd = true
    return dashboard.opts
  end,
}
