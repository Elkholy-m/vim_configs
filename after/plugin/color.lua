function ColorMyPencils(color)
    color = color or "gruber-darker"
    if color == "gruber-darker" then
        require("gruber-darker").setup({
            bold = false,
            invert = {
                signs = false,
                tabline = false,
                visual = false,
            },
            italic = {
                strings = false,
                comments = false,
                operators = false,
                folds = false,
            },
            undercurl = true,
            underline = true,
        })
    end


    vim.cmd.colorscheme(color)
	--
	--    local highlights = {
	--        "LineNr",
	--        "SignColumn",
	--        "StatusLine",
	--        "StatusLineNC",
	--        "Normal",
	--        "NormalNC",
	--        "EndOfBuffer",
	--    }
	--       --BACKGROUND COLOR
	--    for _, group in ipairs(highlights) do
	--        vim.api.nvim_set_hl(0, group, { bg = "none" })
	--    end
	--
	-- vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#1e1e2e" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#1e1e2e", fg = "#1e1e2e" })

    -- Define the color for the breakpoint sign
    -- 'fg' is the icon color, 'ctermfg' is for 256-color terminals
    vim.api.nvim_set_hl(0, 'DapBreakpoint', { fg = '#e06c75', ctermfg = 168 })
    vim.api.nvim_set_hl(0, 'DapLogPoint', { fg = '#61afef', ctermfg = 110 })
    vim.api.nvim_set_hl(0, 'DapStopped', { fg = '#98c379', ctermfg = 108 })

    -- vim.api.nvim_set_hl(0, "Pmenu", { bg = "#1e1e2e", fg = "#cdd6f4" })
    -- vim.api.nvim_set_hl(0, "PmenuSel", { bg = "#313244", fg = "#cdd6f4" })
    -- vim.api.nvim_set_hl(0, "PmenuSbar", { bg = "#1e1e2e" })
    -- vim.api.nvim_set_hl(0, "PmenuThumb", { bg = "#45475a" })

    -- Make the virtual text a faded grey or italics
    vim.api.nvim_set_hl(0, 'DapStoppedLineHL', { italic = true, fg = '#5c6370' })


end

ColorMyPencils("gruber-darker")
