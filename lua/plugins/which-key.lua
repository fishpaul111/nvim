local wk = require("which-key")
local opts = {
    mode = "n", -- only in normal mode
	prefix = "<leader>",
	delay = 1000,
}
-- WIP
wk.register({
u = { desc = "open url" },
{ "<leader>f", desc = "grep" },
{ "<leader>F", desc = "grep under cursor" },
{ "<leader>e", desc = "view filetree" },
{ "<leader>R", desc = "reload nvim config" },
{ "<leader>w", desc = "write" },
{ "<leader>q", desc = "close buffer" },
}, 
{
    delay = 1000,
})
