-- Only required if you have packer configured as `opt`
vim.cmd [[packadd packer.nvim]]

return require('packer').startup(function(use)
    -- Packer can manage itself
    use 'wbthomason/packer.nvim'

    use {
        'nvim-telescope/telescope.nvim', tag = '*',
        requires = {
            'nvim-lua/plenary.nvim',
            -- optional but recommended
            { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
            { 'nvim-telescope/telescope-ui-select.nvim' }, -- This is for code action UI
        }
    }

    use {
        'nvim-telescope/telescope-dap.nvim',
        requires = {
            { 'nvim-telescope/telescope.nvim' },
            { 'mfussenegger/nvim-dap' },
        }
    }

    use {
        'nvim-treesitter/nvim-treesitter',
        branch = 'master',
        run = ':TSUpdate'
    }

    use('nvim-treesitter/playground')

    use('mbbill/undotree')

    -- Lsp
    use {
        'seblyng/roslyn.nvim',
        config = function()
            -- We leave this empty or minimal because
            -- your logic will live in after/plugin/
        end
    }

    -- Optional: for Autocompletion
    use 'hrsh7th/nvim-cmp'     -- The completion engine
    use 'hrsh7th/cmp-nvim-lsp' -- LSP source for nvim-cmp
    use({
        "L3MON4D3/LuaSnip",
        tag = "v2.*",                 -- Follow latest release
        run = "make install_jsregexp" -- Optional: for better regex support
    })
    use 'rafamadriz/friendly-snippets' -- This is to handle c# snippets
    use 'saadparwaiz1/cmp_luasnip'    -- Snippet source for nvim-cmp
    use {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup({
                registries = {
                    "github:mason-org/mason-registry",
                    "github:Crashdummyy/mason-registry",
                },
            })
        end
    }

    use({ "Issafalcon/lsp-overloads.nvim" })

    use {
        "williamboman/mason-lspconfig.nvim",
        after = "mason.nvim", -- This ensures Mason loads FIRST
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "html",
                    "cssls",
                    "ts_ls",
                    "gopls",
                    "pyright",
                    "clangd"
                }, -- Now this will be valid
                automatic_installation = true,
            })
        end
    }

    use {
        "neovim/nvim-lspconfig",
        after = "mason-lspconfig.nvim", -- This ensures the bridge is ready
    }

    -- colorscheme
    use { "blazkowolf/gruber-darker.nvim" }
    use { 'AlexvZyl/nordic.nvim' }
    use {
        'aktersnurra/no-clown-fiesta.nvim',
        config = function()
            -- 1. Run the theme configurations FIRST
        end
    }


    -- Debuger
    -- In your Packer startup block
    use 'mfussenegger/nvim-dap' -- The Debug Adapter Protocol core
    use { "rcarriga/nvim-dap-ui", requires = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } }
    use 'nvim-neotest/nvim-nio'
    use({
        "theHamsta/nvim-dap-virtual-text",
        requires = { "mfussenegger/nvim-dap", "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("nvim-dap-virtual-text").setup({
                enabled = true,                     -- enable this plugin (the default)
                enabled_commands = true,            -- create commands DapVirtualTextEnable, DapVirtualTextDisable, etc.
                highlight_changed_variables = true, -- highlight changed values with a different color
                highlight_new_as_changed = false,   -- highlight new variables in the same way as changed variables
                show_stop_reason = true,            -- show stop reason when stopped on a breakpoint
                commented = false,                  -- prefix virtual text with comment string
                only_manually_hidden = false,       -- only hide virtual text when issued a command
                virt_text_pos = 'eol',              -- position of virtual text, see `:h nvim_buf_set_extmark()`
            })
        end
    })

    -- Lualine
    -- use {
    --     'nvim-lualine/lualine.nvim',
    --     requires = { 'nvim-tree/nvim-web-devicons', opt = true
    --     }
    -- }

    -- Folding the methods loops ..etc
    use {
        'kevinhwang91/nvim-ufo',
        requires = 'kevinhwang91/promise-async'
    }

    -- Oil to handle file structure
    use({
        "stevearc/oil.nvim",
        config = function()
            require("oil").setup()
        end,
    })
    use { "nvim-tree/nvim-web-devicons" }


    -- This plugin is for surrounding characters to a text
    use({
        "kylechui/nvim-surround",
        tag = "*", -- Use for stability; omit to use main branch for the latest features
        config = function()
            require("nvim-surround").setup({
                -- Configuration here, or leave empty for defaults
            })
        end
    })

    -- TMUX Navigator
    use 'christoomey/vim-tmux-navigator'

    -- Treesitter Object
    use({
        "nvim-treesitter/nvim-treesitter-textobjects",
        after = "nvim-treesitter",
        requires = "nvim-treesitter/nvim-treesitter",
    })

    -- Auto Pair
    use {
        "windwp/nvim-autopairs",
        event = "insertenter",
        config = function()
            require("nvim-autopairs").setup {
                enable_check_bracket_line = false,
            }
        end
    }

    -- SQL Connection
    use({
        'tpope/vim-dadbod',
        requires = {
            'kristijanhusak/vim-dadbod-ui',
            'kristijanhusak/vim-dadbod-completion',
        }
    })
end)
