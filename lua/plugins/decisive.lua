return {
  "emmanueltouzery/decisive.nvim",
  keys = {
    {
      "<leader>cca",
      function()
        require("decisive").align_csv({})
      end,
      ft = "csv",
      desc = "Align CSV columns",
    },
    {
      "<leader>ccA",
      function()
        require("decisive").align_csv_clear({})
      end,
      ft = "csv",
      desc = "Clear CSV alignment",
    },
  },
}
