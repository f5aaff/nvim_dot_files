vim.g.mapleader = ","
vim.g.maplocalleader = ","
-- clipboard gubbins
vim.opt.clipboard = "unnamedplus"

-- Load compatibility shims first: several plugin specs rely on the
-- LazyVim / Snacks globals that are not installed here.
require("conf.compat")

require("conf.lazy")

require("conf")


