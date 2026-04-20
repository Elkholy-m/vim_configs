local telescope = require("telescope")
local builtin = require('telescope.builtin')

telescope.setup({
    defaults = {
        preview = false,
        sorting_strategy = "descending",
        layout_strategy = "bottom_pane",
        layout_config = {
            prompt_position = "bottom",
            width = 0.6,
            height = 10,  -- rows, not percentage — increase for more height
        },

        -- Performance: skip heavy dirs globally
        file_ignore_patterns = {
            "node_modules/", ".cache/", ".npm/", ".cargo/",
            "target/", "dist/", "build/", ".mozilla/",
            ".thunderbird/", ".local/share/Trash/", ".git/",
        },
    },
    extensions = {
        ["ui-select"] = {
            require("telescope.themes").get_dropdown {
                -- opts for ui-select
            }
        }
    }
})

-- Load extensions after setup
telescope.load_extension('dap')
telescope.load_extension("ui-select")

-- Keymaps
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = "Find Files" })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = "Live Grep" })
vim.keymap.set('n', '<leader>fd', builtin.diagnostics, { desc = 'Diagnostics' })
vim.keymap.set('n', '<leader>tp', '<cmd>Telescope resume<cr>', { desc = 'Resume last Telescope picker' })

vim.keymap.set('n', 'fzf', function()
    local temp = os.tmpname()

    -- 1. Create a clean "scratch" buffer for the terminal
    local buf = vim.api.nvim_create_buf(false, true)

    -- 2. Open a horizontal split at the BOTTOM (botright)
    vim.cmd('botright split')
    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)

    -- Optional: Adjust height of the fzf window (e.g., 15 lines)
    vim.api.nvim_win_set_height(win, 3)

    -- 3. Run fzf inside that specific buffer
    vim.fn.termopen('find ~ -type f | fzf > ' .. temp, {
        on_exit = function()
            -- Close the terminal window immediately
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end

            local f = io.open(temp, "r")
            if f then
                local selected = f:read("*all"):gsub("\n", ""):gsub("\r", "")
                f:close()
                os.remove(temp)

                -- 4. Open the selected file in a NEW split at the bottom
                if selected ~= "" then
                    vim.schedule(function()
                        vim.cmd("botright split " .. selected)
                    end)
                end
            end
        end
    })

    vim.cmd("startinsert")
end)

-- Changed <leader>gg to show currently active buffers
vim.keymap.set('n', '<leader>gg', builtin.buffers, { desc = "Show Open Buffers" })

-- Make the telescope border transparency
local colors = {
    bg = "none",
    fg = "#f5f5f5",
    yellow = "#52494e",
    border = "#52494e",
}

local hl_groups = {
    TelescopeNormal          = { bg = colors.bg },
    TelescopeBorder          = { fg = colors.border, bg = colors.bg },
    TelescopePromptNormal    = { bg = colors.bg },
    TelescopePromptBorder    = { fg = colors.yellow, bg = colors.bg },
    TelescopePromptPrefix    = { fg = colors.yellow, bg = colors.bg },
    TelescopeResultsNormal   = { bg = colors.bg },
    TelescopeResultsBorder   = { fg = colors.border, bg = colors.bg },
    TelescopePreviewNormal   = { bg = colors.bg },
    TelescopePreviewBorder   = { fg = colors.border, bg = colors.bg },
}

for group, settings in pairs(hl_groups) do
    vim.api.nvim_set_hl(0, group, settings)
end
