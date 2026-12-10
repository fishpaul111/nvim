return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose", "DiffviewToggleFiles", "DiffviewRefresh" },
  keys = {
    { "<leader>do", "<cmd>DiffviewOpen<cr>", desc = "Open working-tree diff" },
    { "<leader>df", "<cmd>DiffviewFileHistory --follow %<cr>", desc = "File history" },
    { "<leader>dh", "<cmd>DiffviewFileHistory --all<cr>", desc = "Repository history" },
    { "<leader>dt", "<cmd>DiffviewToggleFiles<cr>", desc = "Toggle file panel" },
    { "<leader>dr", "<cmd>DiffviewRefresh<cr>", desc = "Refresh diff" },
    { "<leader>dq", "<cmd>DiffviewClose<cr>", desc = "Close diff or history" },
  },
  opts = {
    git_cmd = { "sh", vim.fn.stdpath("config") .. "/scripts/diffview-git.sh" },
  },
}
