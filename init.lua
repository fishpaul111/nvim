vim.g.start_time = vim.fn.reltime()

require("config.mappings")
require("config.options")
require("config.autocmd")
require("config.whitespace").setup()
require("config.lazy")
require("config.cli").report_missing()
require("config.theme").load()
