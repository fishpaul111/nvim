return {
  "christoomey/vim-tmux-navigator",
  lazy = true,
  init = function()
    vim.g.tmux_navigator_no_mappings = 1
  end,
  keys = vim.env.TMUX and {
    { "<C-h>", "<cmd>TmuxNavigateLeft<CR>", desc = "Move to left split or pane" },
    { "<C-j>", "<cmd>TmuxNavigateDown<CR>", desc = "Move to lower split or pane" },
    { "<C-k>", "<cmd>TmuxNavigateUp<CR>", desc = "Move to upper split or pane" },
    { "<C-l>", "<cmd>TmuxNavigateRight<CR>", desc = "Move to right split or pane" },
  } or nil,
}
