vim.g.start_time = vim.fn.reltime()
vim.g.startup_cwd = vim.fn.getcwd()

require("config.mappings")
require("config.options")
require("config.autocmd")
require("config.lazy")
require("config.cli").report_missing()
require("config.theme").load()
