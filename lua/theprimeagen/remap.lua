vim.g.mapleader = " "
-- vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- Movement
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Clipboard & Deleting
vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- UI & Quality of Life
vim.keymap.set("i", "<C-c>", "<Esc>")
vim.keymap.set("n", "Q", "<nop>")
vim.keymap.set("n", "<leader>fm", vim.lsp.buf.format)
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
-- vim.keymap.set("n", "<leader><leader>", function() vim.cmd("so") end)

-- -- Quickfix navigation (Very useful for compiler errors)
vim.keymap.set("n", "<C-n>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-p>", "<cmd>cprev<CR>zz")

-- Comments
vim.keymap.set('n', '<leader>cc', 'gcc', { remap = true })
vim.keymap.set('v', '<leader>c', 'gc', { remap = true })

-- Undo tree
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle)

-- Move between windows
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Close all other windows, keeping only the current one
vim.keymap.set('n', 'co', ':only<CR>', { desc = 'Close all other windows' })
vim.keymap.set('n', '<leader>tm', ':terminal ', { desc = 'Terminal' })
vim.keymap.set('n', '<C-q>', '<C-w>x', { desc = 'Swap window with next' })
vim.keymap.set('n', '<C-g>', ':term grep -ri ', { desc = 'Grep Terminal Command' })

vim.keymap.set('n', ']d', function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

-- Jump to previous diagnostic
vim.keymap.set('n', '[d', function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })

vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], {noremap = true})

-- EMACS COMPILATION MODE
local last_compile_cmd = "make"
local last_compile_buf = nil  -- track the previous buffer

local function emacs_compile(cmd)
    if not cmd or cmd == "" then return end
    last_compile_cmd = cmd
     -- Wipe the previous compilation buffer if it still exists
    if last_compile_buf and vim.api.nvim_buf_is_valid(last_compile_buf) then
        -- If it's currently displayed in a window, close that window too
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == last_compile_buf then
                vim.api.nvim_win_close(win, true)
            end
        end
        vim.api.nvim_buf_delete(last_compile_buf, { force = true })
    end

    local function setup_compilation_syntax(buf)
        vim.api.nvim_buf_call(buf, function()
            vim.bo.syntax = "on"
            vim.cmd([[
            syntax clear
            syntax match CompileHeader  /^-\*-.*/
            syntax match CompileCmd     /^Command:.*/
            syntax match CompileSuccess /Compilation finished/
            syntax match CompileFail    /Compilation exited abnormally.*/
            syntax match CompileError   /\v(([a-zA-Z]:)?[\/\\a-zA-Z0-9_\.\-]+)+:\d+(:\d+)?/

            highlight default link CompileHeader  Comment
            highlight default link CompileCmd     Title
            highlight default link CompileSuccess DiagnosticOk
            highlight default link CompileFail    DiagnosticError
            highlight default link CompileError   DiagnosticError
            ]])
        end)
    end

    local source_win = vim.api.nvim_get_current_win()
    -- 1. Create a clean scratch buffer
    local buf = vim.api.nvim_create_buf(false, true)
    last_compile_buf = buf
    vim.bo[buf].buftype    = "nofile"
    vim.bo[buf].bufhidden  = "hide"
    vim.bo[buf].modifiable = true
    vim.bo[buf].swapfile   = false

    -- 2. Open in a vertical split to the right
    vim.cmd("rightbelow split")
    
    local compile_win = vim.api.nvim_get_current_win()
    -- Set filetype LAST after opening the window so window-local settings take hook

    vim.api.nvim_set_current_buf(buf)
    vim.bo[buf].filetype   = "compilation"
    vim.api.nvim_buf_set_name(buf, "*compilation*")
    setup_compilation_syntax(buf)

    local header = {
        "-*- mode: compilation; default-directory: " .. vim.fn.getcwd() .. " -*-",
        "Command: " .. cmd,
        string.rep("-", 60),
        "",
    }
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, header)
    local header_size = #header

    local line_to_qf = {}
    local all_output = {}

    -- Helper: append lines to the buffer safely
    local function append_lines(lines)
        if #lines == 1 and lines[1] == "" then return end
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, -1, -1, false, lines)
        vim.bo[buf].modifiable = false

        if vim.api.nvim_win_is_valid(compile_win) then
            local line_count = vim.api.nvim_buf_line_count(buf)
            vim.api.nvim_win_set_cursor(compile_win, { line_count, 0 })
            vim.api.nvim_buf_call(buf, function()
                vim.cmd("syntax sync fromstart")
            end)
        end
    end

    vim.bo[buf].modifiable = false

    -- 3. Run command asynchronously
    vim.fn.jobstart(cmd, {
        stdout_buffered = false,
        stderr_buffered = false,

        on_stdout = function(_, data)
            if not data then return end
            vim.schedule(function()
                for _, line in ipairs(data) do
                    if line ~= "" then table.insert(all_output, line) end
                end
                append_lines(data)
            end)
        end,

        on_stderr = function(_, data)
            if not data then return end
            vim.schedule(function()
                for _, line in ipairs(data) do
                    if line ~= "" then table.insert(all_output, line) end
                end
                append_lines(data)
            end)
        end,

        on_exit = function(_, exit_code)
            vim.schedule(function()
                local status = exit_code == 0
                and "Compilation finished"
                or  "Compilation exited abnormally with code " .. exit_code

                vim.bo[buf].modifiable = true
                vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "", status })
                vim.bo[buf].modifiable = false

                -- Feed output into quickfix
                vim.fn.setqflist({}, "r", { title = cmd, lines = all_output })

                -- Build line_to_qf map
                local qflist = vim.fn.getqflist()
                local qf_idx = 0
                for buf_line = header_size + 1, vim.api.nvim_buf_line_count(buf) do
                    local text = vim.api.nvim_buf_get_lines(buf, buf_line - 1, buf_line, false)[1] or ""
                    if text ~= "" and not text:match("^Compilation") then
                        qf_idx = qf_idx + 1
                        if qflist[qf_idx] and qflist[qf_idx].valid == 1 then
                            line_to_qf[buf_line] = qf_idx
                        end
                    end
                end
            end)
        end,
    })

    -- 4. Jump to error keymap
    vim.keymap.set("n", "<CR>", function()
        local line_num = vim.api.nvim_win_get_cursor(0)[1]
        local qf_index = line_to_qf[line_num]

        if qf_index then
            if vim.api.nvim_win_is_valid(source_win) then
                vim.api.nvim_set_current_win(source_win)
                vim.cmd("cc " .. qf_index)
                vim.api.nvim_set_current_win(compile_win)
            else
                vim.cmd("cc " .. qf_index)
            end
        else
            vim.notify("No valid error on this line.", vim.log.levels.INFO)
        end
    end, { buffer = buf, silent = true, desc = "Jump to error" })
end

-- 5. Trigger keymap
vim.keymap.set("n", "tm", function()
    vim.ui.input({
        prompt     = "Compile command: ",
        default    = last_compile_cmd,
        completion = "shellcmd",
    }, function(input)
        emacs_compile(input)
    end)
end, { desc = "Emacs-style compilation" })

-- 6. Clean and reliable Syntax highlighting definition
local group = vim.api.nvim_create_augroup("EmacsCompilationSyntax", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    pattern = "compilation",
    group = group,
    callback = function(args)
        -- Use standard vim vim-syntax logic cleanly
        vim.bo[args.buf].syntax = "on"
        vim.cmd([[
            syntax clear
            syntax match CompileHeader  /^-\*-.*/
            syntax match CompileCmd     /^Command:.*/
            syntax match CompileSuccess /Compilation finished/
            syntax match CompileFail    /Compilation exited abnormally.*/
            
            " A robust error regex matching traditional file.ext:line paths and .NET/MSBuild errors
            syntax match CompileError   /\v(([a-zA-Z]:)?[\/\\a-zA-Z0-9_\.\-]+)+:\d+(:\d+)?/

            highlight default link CompileHeader  Comment
            highlight default link CompileCmd     Title
            highlight default link CompileSuccess DiagnosticOk
            highlight default link CompileFail    DiagnosticError
            highlight default link CompileError   DiagnosticError
        ]])

    end,
})
