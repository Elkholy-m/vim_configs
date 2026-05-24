-- 1. ADD THE SAFETY WRAPPER HERE (At the top of your config)
local status, util = pcall(require, "lsp-overloads.util")
if status then
    local original_close = util.close_window
    util.close_window = function(winid)
        if winid and vim.api.nvim_win_is_valid(winid) then
            pcall(original_close, winid)
        end
    end
end

-- ==========================================
-- 1. General LSP Keymaps (Universal for all LSPs)
-- ==========================================
-- Track which clients have already been set up
local overloads_clients = {}

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', { clear = true }),
  callback = function(args)
    local opts = { buffer = args.buf, remap = false }
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    if client and client.server_capabilities.signatureHelpProvider then
      client.server_capabilities.semanticTokensProvider = nil

      -- Only set up overloads ONCE per client id
      if not overloads_clients[client.id] then
        overloads_clients[client.id] = true
        local overloads = require("lsp-overloads")
        overloads.setup(client, {
          ui = {
            border = "rounded",
            zindex = 100,
            focusable = true,
          },
          keymaps = {
            next_signature = "<C-n>",
            previous_signature = "<C-m>",
            close_signature = "<Esc>",
          },
          display_automatically = false,
        })
      end

      -- Use the Lua API directly — avoids the vim.cmd timing issue entirely
      local trigger_overloads = function()
        local ok, err = pcall(vim.cmd, "LspOverloadsSignature")
        if not ok then
          -- Fallback to native signature help if command isn't ready
          vim.lsp.buf.signature_help()
        end
      end

      vim.keymap.set('i', '<C-s>', trigger_overloads, opts)
      vim.keymap.set('n', 'gs', trigger_overloads, opts)
    end

    ------------------------------------------------------------------
    -- STANDARD LSP MAPS
    ------------------------------------------------------------------
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>rr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('i', '<C-h>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<leader>vws',
      "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>",
      opts
    )

    ------------------------------------------------------------------
    -- INLAY HINTS
    ------------------------------------------------------------------
    if client.server_capabilities.inlayHintProvider then
      vim.lsp.inlay_hint.enable(false, { bufnr = args.buf })
    end

  end,
})
-- ==========================================
-- 2. Roslyn (C#) Configuration
-- ==========================================
local capabilities = require('cmp_nvim_lsp').default_capabilities()

require('roslyn').setup({
    args = {
        '--logLevel=Information',
        '--extensionLogDirectory=' .. vim.fs.dirname(vim.lsp.log.get_filename()),
        '--stdio',
    },
    config = {
        capabilities = capabilities, -- Crucial for completion to work
        settings = {
            ["csharp|background_analysis"] = {
                dotnet_analyzer_diagnostics_scope = "fullSolution",
                dotnet_show_compiler_diagnostics_scope = "fullSolution",
            },
        }
    }
})

-- ==========================================
-- 3. nvim-cmp (Completion UI Setup)
-- ==========================================
require("luasnip.loaders.from_vscode").lazy_load()
local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup({
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }),

        -- Navigate up the list with Ctrl + k
        ['<C-p>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),

        -- ['<leader><Tab>'] = cmp.mapping(function(fallback)
        --     if cmp.visible() then cmp.select_next_item()
        --     elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
        --     else fallback() end
        -- end, { 'i' }),
    }),
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'luasnip' },
    }, {
        { name = 'buffer' },
    })
})

-- SQL CMP Setup
cmp.setup.filetype({ "sql", "mysql", "plsql" }, {
    sources = cmp.config.sources({
        { name = 'vim-dadbod-completion' },
        { name = 'buffer' },
    })
})

vim.keymap.set('n', '<leader>dbu', '<cmd>DBUIToggle<cr>', { desc = 'Toggle DB UI' })
vim.keymap.set('n', '<leader>dbf', '<cmd>DBUIFindBuffer<cr>', { desc = 'Find current buffer in DB UI' })
vim.keymap.set('n', '<leader>dbr', '<cmd>DBUIRenameBuffer<cr>', { desc = 'Rename DB buffer' })

-- ==========================================
-- 4. Global diagnostic config
-- ==========================================

-- Global Diagnostics Config
vim.diagnostic.config({
    virtual_text = false,     -- Hides the "guide" text at the end of the line
    signs = true,             -- Keeps the icons (Error/Warning) in the left gutter
    underline = true,         -- Keeps the colored line under the error
    update_in_insert = false,
    severity_sort = true,
    float = {
        focusable = false,    -- Makes the window non-interactive so it doesn't grab focus
        scope = "cursor",
        style = 'minimal',
        border = 'rounded',
        source = 'always',
        header = '',
        prefix = '',
    },
})
-- Show diagnostics in a floating window when the cursor holds (stays still)
vim.api.nvim_create_autocmd("CursorHold", {
    callback = function()
        vim.diagnostic.open_float(nil, { focusable = false })
    end,
})


-- ==========================================
-- 5. Configure Lsp For HTML CSS JS TS
-- ==========================================

-- Define the servers you want
local servers = { "html", "cssls", "ts_ls" }

for _, server in ipairs(servers) do
    -- 1. Configure the server (this replaces .setup)
    vim.lsp.config(server, {
        capabilities = capabilities,
        -- If you have specific settings, put them here
    })

    -- 2. Enable the server
    vim.lsp.enable(server)
end

-- ==========================================
-- 6. Manual C# Auto-Namespace & Boilerplate
-- ==========================================
local function cs_boilerplate()
    local full_path = vim.fn.expand("%:p:h")
    local file_name = vim.fn.expand("%:t:r")

    local root_dir  = nil
    local root_name = nil

    local path = full_path
    while path ~= "/" and path ~= "" do
        local files = vim.fn.glob(path .. "/*.csproj", false, true)
        if #files > 0 then
            root_dir  = path
            root_name = vim.fn.fnamemodify(files[1], ":t:r")
            break
        end
        local parent = vim.fn.fnamemodify(path, ":h")
        if parent == path then break end  -- reached filesystem root
        path = parent
    end

    if not root_dir then
        local git = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
        root_dir  = (git and git ~= "") and git or full_path
        root_name = vim.fn.fnamemodify(root_dir, ":t")
    end

    local relative_path = full_path:sub(#root_dir + 2)
    local namespace = root_name
    if relative_path ~= "" then
        namespace = root_name .. "." .. relative_path:gsub("/", "."):gsub("\\", ".")
    end

    vim.api.nvim_buf_set_lines(0, 0, -1, false, {
        "namespace " .. namespace .. ";",
        "",
        "public class " .. file_name,
        "{",
        "    ",
        "}",
    })

    vim.api.nvim_win_set_cursor(0, { 5, 4 })
end

vim.api.nvim_create_autocmd("BufNewFile", {
    pattern = "*.cs",
    callback = cs_boilerplate,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    pattern = "*.cs",
    callback = function()
        local lines    = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        local is_empty = #lines == 0 or (#lines == 1 and lines[1] == "")
        if is_empty then
            cs_boilerplate()
        end
    end,
})
