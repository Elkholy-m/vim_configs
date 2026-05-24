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

    if color == "no-clown-fiesta" then
        -- 1. Run the theme configurations FIRST
        require("no-clown-fiesta").setup({
            theme = "dim",          -- Options: "dark", "dim", "light"
            transparent = false,     -- Set to true to use your terminal's background window color
            styles = {
                -- Customize fonts for different scopes (:h nvim_set_hl)
                comments = { italic = true },
                keywords = { bold = true },
                functions = {},
                variables = {},
                type = { bold = true },
                lsp = { underline = true },
                match_paren = { underline = true },
            },
        })

        -- 2. Turn on termguicolors and activate the theme SECOND
        vim.o.termguicolors = true
        vim.cmd([[colorscheme no-clown-fiesta]])
    end


    vim.cmd.colorscheme(color)
    local function adjust_color(hex, amount)
        local r = math.min(255, math.max(0, bit.band(bit.rshift(hex, 16), 0xFF) + amount))
        local g = math.min(255, math.max(0, bit.band(bit.rshift(hex, 8),  0xFF) + amount))
        local b = math.min(255, math.max(0, bit.band(hex, 0xFF) + amount))
        return bit.bor(bit.lshift(r, 16), bit.lshift(g, 8), b)
    end

    local normal_hl = vim.api.nvim_get_hl(0, { name = "Normal" })
    local bg = normal_hl.bg or 0x1e1e2e

    -- Lighten by 20 — increase if you need more contrast
    local float_bg = adjust_color(bg, 20)

    vim.api.nvim_set_hl(0, "NormalFloat", { bg = float_bg })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = float_bg, fg = float_bg })
    -- Define the color for the breakpoint sign
    -- 'fg' is the icon color, 'ctermfg' is for 256-color terminals
    vim.api.nvim_set_hl(0, 'DapBreakpoint', { fg = '#e06c75', ctermfg = 168 })
    vim.api.nvim_set_hl(0, 'DapLogPoint', { fg = '#61afef', ctermfg = 110 })
    vim.api.nvim_set_hl(0, 'DapStopped', { fg = '#98c379', ctermfg = 108 })

    vim.api.nvim_set_hl(0, "Pmenu", { bg = "#1e1e2e", fg = "#cdd6f4" })
    vim.api.nvim_set_hl(0, "PmenuSel", { bg = "#313244", fg = "#cdd6f4" })
    vim.api.nvim_set_hl(0, "PmenuSbar", { bg = "#1e1e2e" })
    vim.api.nvim_set_hl(0, "PmenuThumb", { bg = "#45475a" })

    -- Make the virtual text a faded grey or italics
    vim.api.nvim_set_hl(0, 'DapStoppedLineHL', { italic = true, fg = '#5c6370' })


end

ColorMyPencils("no-clown-fiesta")
