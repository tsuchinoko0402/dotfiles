-- Leaderキーをスペースキーに設定
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.lazy")
require("config.lsp")
require("config.options")
require("config.keymaps")
