-- Force the SQL Server tools into Neovim's PATH
local mssql_path = "/opt/mssql-tools18/bin" -- Use the result from 'which sqlcmd'
vim.env.PATH = mssql_path .. ":" .. vim.env.PATH


-- RESIZE THE COMMAND BUFFER TO BE MINIMUM
vim.api.nvim_create_autocmd("CmdwinEnter", {
    callback = function()
        -- Set the height to 3 lines (or 1 for absolute minimum)
        vim.cmd("resize 1")
    end,
})

vim.cmd("runtime ftplugin/man.lua")

require("theprimeagen")
