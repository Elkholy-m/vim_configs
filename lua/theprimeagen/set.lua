vim.opt.guicursor = ""

vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile= true


vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

vim.opt.scrolloff = 8;
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.opt.colorcolumn = ""

-- vim.g.db_adapter_sqlserver = 'sqlcmd -W -w 1000'
vim.g.mapleader = " "

-- Disable automatic execution on write
vim.g.db_ui_execute_on_save = 0

vim.opt.ignorecase = true  -- Ignore case when searching
vim.opt.smartcase = true   -- Case-sensitive if pattern contains uppercase
