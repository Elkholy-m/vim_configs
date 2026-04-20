local dap = require('dap')
local dapui = require('dapui')
dapui.setup({
  icons = { expanded = "▾", collapsed = "▸" },
  mappings = {
    expand = { "<CR>", "<2-LeftMouse>" },
    open = "o",
    remove = "d",
    edit = "e",
    repl = "r",
    toggle = "t",
  },
  layouts = {
    {
      elements = {
        { id = "stacks",      size = 0.25 },
        { id = "scopes",      size = 0.25 },
        { id = "breakpoints", size = 0.25 },
        { id = "repl",        size = 0.25 },
      },
      size = 10,
      position = 'bottom'
    },
  },
  floating = {
    max_height = nil,
    max_width = nil,
    border = "single",
    mappings = {
      close = { "q", "<Esc>" },
    },
  },
})

-- ==========================================
-- 1. Build the project before the debug
-- ==========================================
local function build_and_debug()
    -- Build from the project root if we already know it, otherwise cwd
    local build_cwd = _G.current_dap_project_root or vim.fn.getcwd()
    print("Building project in: " .. build_cwd)
    vim.fn.jobstart("dotnet build", {
        cwd = build_cwd,
        on_exit = function(_, code)
            if code == 0 then
                print("Build successful! Starting debugger...")
                dap.continue()
            else
                print("Build FAILED. Check your code.")
            end
        end
    })
end

-- ==========================================
-- 2. Get the dll path automatically
-- ==========================================

function Get_highest_net_folder(bin_debug_path)
  local dirs = vim.fn.glob(bin_debug_path .. "/net*", false, true)
  if #dirs == 0 then
    error("No netX.Y folders found in " .. bin_debug_path)
  end
  table.sort(dirs, function(a, b)
    local ver_a = tonumber(a:match("net(%d+)%.%d+"))
    local ver_b = tonumber(b:match("net(%d+)%.%d+"))
    return ver_a > ver_b
  end)
  return dirs[1]
end

function Build_dll_path()
    local solution_root = nil

    local root_file = vim.fs.find({ "*.sln", ".git" }, { upward = true })[1]
    if root_file then
        solution_root = vim.fs.dirname(root_file)
    else
        local buf_path = vim.api.nvim_buf_get_name(0)
        if buf_path and buf_path ~= "" then
            local csproj_file = vim.fs.find(function(name)
                return name:match("%.csproj$")
            end, { path = vim.fs.dirname(buf_path), upward = true, type = "file" })[1]
            if csproj_file then
                solution_root = vim.fs.dirname(csproj_file)
            end
        end
        if not solution_root then
            solution_root = vim.fn.getcwd()
        end
    end

    local all_projects = vim.fn.glob(solution_root .. "/**/*.csproj", false, true)
    if #all_projects == 0 then
        all_projects = vim.fn.glob(solution_root .. "/*.csproj", false, true)
    end
    if #all_projects == 0 then
        vim.notify("No .csproj files found under: " .. solution_root, vim.log.levels.ERROR)
        return nil
    end

    local runnable_projects = {}
    for _, project in ipairs(all_projects) do
        local content = vim.fn.readfile(project)
        local is_runnable = false
        for _, line in ipairs(content) do
            if line:find("<OutputType>Exe</OutputType>") or line:find("Microsoft.NET.Sdk.Web") then
                is_runnable = true
                break
            end
        end
        if is_runnable then
            table.insert(runnable_projects, project)
        end
    end

    if #runnable_projects == 0 then
        vim.notify("No Exe/Web projects found — falling back to all .csproj files.", vim.log.levels.WARN)
        runnable_projects = all_projects
    end

    local selected_project = ""
    if #runnable_projects == 1 then
        selected_project = runnable_projects[1]
    else
        local choices = { "Select the startup project:" }
        for i, path in ipairs(runnable_projects) do
            table.insert(choices, i .. ". " .. vim.fn.fnamemodify(path, ":t"))
        end
        local choice = vim.fn.inputlist(choices)
        if choice < 1 or choice > #runnable_projects then return nil end
        selected_project = runnable_projects[choice]
    end

    local project_dir  = vim.fn.fnamemodify(selected_project, ":p:h")
    local project_name = vim.fn.fnamemodify(selected_project, ":t:r")
    local bin_debug_path = project_dir .. "/bin/Debug"

    local ok, highest_net_folder = pcall(Get_highest_net_folder, bin_debug_path)
    if not ok then
        vim.notify("Could not find build output in " .. bin_debug_path .. "\nDid you run 'dotnet build' first?", vim.log.levels.ERROR)
        return nil
    end

    local dll_path = highest_net_folder .. "/" .. project_name .. ".dll"
    _G.current_dap_project_root = project_dir
    return dll_path
end

-- ==========================================
-- 3. Pick a running dotnet process to attach to
-- ==========================================
local function pick_dotnet_process()
    local handle = io.popen("ps aux | grep 'dotnet' | grep -v grep")
    if not handle then
        vim.notify("Could not list processes", vim.log.levels.ERROR)
        return nil
    end

    local lines = {}
    for line in handle:lines() do
        table.insert(lines, line)
    end
    handle:close()

    if #lines == 0 then
        vim.notify(
            "No running dotnet processes found.\nStart your app first with 'dotnet run' in a terminal.",
            vim.log.levels.ERROR
        )
        return nil
    end

    -- Parse PID and command from ps aux output
    local processes = {}
    for _, line in ipairs(lines) do
        local pid, command = line:match("^%S+%s+(%d+)%s+%S+%s+%S+%s+%S+%s+%S+%s+%S+%s+%S+%s+%S+%s+%S+%s+(.+)$")
        if pid and command then
            table.insert(processes, { pid = tonumber(pid), label = pid .. "  →  " .. command })
        end
    end

    if #processes == 0 then
        vim.notify("Could not parse any dotnet processes.", vim.log.levels.ERROR)
        return nil
    end

    local choices = { "Attach to which process?" }
    for i, proc in ipairs(processes) do
        table.insert(choices, i .. ". " .. proc.label)
    end

    local choice = vim.fn.inputlist(choices)
    if choice < 1 or choice > #processes then return nil end

    return processes[choice].pid
end

-- ==========================================
-- 4. Attach UI to DAP Events
-- ==========================================
dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open({ reset = true })
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

-- ==========================================
-- 5. Configure .NET DAP Adapter
-- ==========================================
dap.adapters.coreclr = {
  type = 'executable',
  command = 'netcoredbg',
  args = {'--interpreter=vscode'}
}

-- ==========================================
-- 6. Map Filetypes to Debugger
-- ==========================================
dap.configurations.cs = {
    {
        type = "coreclr",
        name = "launch - netcoredbg",
        request = "launch",
        program = function()
            return Build_dll_path()
        end,
        env = {
                ASPNETCORE_ENVIRONMENT = "Development",
                ASPNETCORE_URLS = "http://localhost:5000"
        },
        cwd = function()
            return _G.current_dap_project_root or vim.fn.getcwd()
        end,
    },
}

-- ==========================================
-- 7. Keymaps
-- ==========================================
vim.keymap.set('n', '<F5>',      build_and_debug,                                                          { desc = "Build and Debug" })
vim.keymap.set('n', '<F9>',      function() dap.continue() end,                                            { desc = "Debug: Continue" })
vim.keymap.set('n', '<F10>',     function() dap.step_over() end,                                           { desc = "Debug: Step Over" })
vim.keymap.set('n', '<F11>',     function() dap.step_into() end,                                           { desc = "Debug: Step Into" })
vim.keymap.set('n', '<F12>',     function() dap.step_out() end,                                            { desc = "Debug: Step Out" })
vim.keymap.set('n', '<leader>b', function() dap.toggle_breakpoint() end,                                   { desc = "Debug: Toggle Breakpoint" })
vim.keymap.set('n', '<leader>B', function() dap.set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, { desc = "Debug: Conditional Breakpoint" })
vim.keymap.set('n', '<leader>dr', function() dap.repl.open() end,                                          { desc = "Debug: Open REPL" })
vim.keymap.set('n', '<leader>dl', function() dap.run_last() end,                                           { desc = "Debug: Run Last" })
vim.keymap.set('n', '<leader>dt', function() dap.terminate() end,                                          { desc = "Debug: Terminate" })
vim.keymap.set('n', '<leader>rc', function() dap.run_to_cursor() end,                                      { desc = "Debug: Run to Cursor" })

vim.keymap.set('n', '<leader>C', function()
    dap.clear_breakpoints()
    vim.notify("Breakpoints Cleared", vim.log.levels.INFO)
end, { desc = "Debug: Clear All Breakpoints" })

vim.keymap.set('n', '<leader>L',  "<cmd>Telescope dap list_breakpoints<cr>",                               { desc = "Debug: List Breakpoints" })
vim.keymap.set('n', '<leader>dI', function() require("dapui").eval() end,                                  { desc = "Debug: Inspect Variable" })
vim.keymap.set('n', '<leader>di', function() require("dapui").eval(nil, { enter = true }) end,             { desc = "Debug: Inspect Variable (enter)" })

-- ==========================================
-- 8. DAP Icons
-- ==========================================
local dap_icons = {
    Breakpoint          = { text = "B", texthl = "DapBreakpoint", linehl = "", numhl = "" },
    BreakpointCondition = { text = "C", texthl = "DapBreakpoint", linehl = "", numhl = "" },
    BreakpointRejected  = { text = "R", texthl = "DapBreakpoint", linehl = "", numhl = "" },
    LogPoint            = { text = "",  texthl = "DapLogPoint",   linehl = "", numhl = "" },
    Stopped             = { text = "",  texthl = "DapStopped",    linehl = "DapStopped",  numhl = "DapStopped" },
}

for name, config in pairs(dap_icons) do
    vim.fn.sign_define("Dap" .. name, config)
end
