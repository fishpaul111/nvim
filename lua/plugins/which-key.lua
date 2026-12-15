return {
  "folke/which-key.nvim",
  opts = {
    delay = 1000,
    preset = "modern",
    spec = {
      { "<leader>d", group = "Diffview" },
      { "<leader>l", group = "LSP" },
      { "<leader>x", group = "Splits" },
      { "<leader>g", group = "Grep" },
    },
    replace = {
      -- Format only the labels shown in the popup; leave the mappings themselves unchanged.
      desc = {
        -- Keep which-key's default cleanup for group labels and command-derived descriptions.
        { "<Plug>%(?(.*)%)?", "%1" },
        { "^%+", "" },
        { "<[cC]md>", "" },
        { "<[cC][rR]>", "" },
        { "<[sS]ilent>", "" },
        { "^lua%s+", "" },
        { "^call%s+", "" },
        { "^:%s*", "" },
        -- Capitalize the first letter without changing leading symbols or the rest of the label.
        {
          "^(%W*)(%l)",
          function(prefix, initial)
            return prefix .. initial:upper()
          end,
        },
      },
    },
    icons = {
      mappings = false,
    },
  },
}
