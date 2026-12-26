-- Helper functions
local function splitstr(str)
  local result = {}
  for match in (str .. ' '):gmatch('(.-) ') do
    if match ~= '' then
      table.insert(result, match)
    end
  end
  return result
end

local function get_args(config)
  local args = type(config.args) == 'function' and (config.args() or {}) or config.args or {}
  local args_str = type(args) == 'table' and table.concat(args, ' ') or args

  config = vim.deepcopy(config)
  config.args = function()
    local new_args = vim.fn.expand(vim.fn.input('Run with args: ', args_str))
    if config.type and config.type == 'java' then
      return new_args
    end
    return splitstr(new_args)
  end
  return config
end

-- HACK: in nvim 0.9+, lspconfig will set &tagfunc to vim.lsp.tagfunc
-- automatically. For lsp that does not support workspace symbol, this function
-- may cause conflict because `cmp-nvim-tags` which uses tags to search
-- workspace symbol, leading to an error when `vim.lsp.tagfunc` is called. To
-- prevent this behavior, we disable it.
--
-- Besides, vim.lsp.tagfunc also has performance issue if you want to use it in
-- auto completion.

-- Occasionally, due to potential execution order issues: you might set tagfunc
-- to nil, but the LSP could re-register it later. So that you may need a
-- "brute force way" to ask neovim will always fallback to the default tag
-- search method immediately.
TAGFUNC_FALLBACK_IMMEDIATELY = function()
  return vim.NIL
end

-- if tagfunc is already registered, nvim lsp will not try to set tagfunc as vim.lsp.tagfunc.
vim.o.tagfunc = 'v:lua.TAGFUNC_FALLBACK_IMMEDIATELY'

-- Key mappings
local function get_dap_keys()
  return {
    {
      '<leader>dB',
      function()
        require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))
      end,
      desc = 'Breakpoint Condition',
    },
    {
      '<leader>db',
      function()
        require('dap').toggle_breakpoint()
      end,
      desc = 'Toggle Breakpoint',
    },
    {
      '<leader>dc',
      function()
        require('dap').continue()
      end,
      desc = 'Run/Continue',
    },
    {
      '<leader>da',
      function()
        require('dap').continue({ before = get_args })
      end,
      desc = 'Run with Args',
    },
    {
      '<leader>dC',
      function()
        require('dap').run_to_cursor()
      end,
      desc = 'Run to Cursor',
    },
    {
      '<leader>dg',
      function()
        require('dap').goto_()
      end,
      desc = 'Go to Line (No Execute)',
    },
    {
      '<leader>di',
      function()
        require('dap').step_into()
      end,
      desc = 'Step Into',
    },
    {
      '<leader>dj',
      function()
        require('dap').down()
      end,
      desc = 'Down',
    },
    {
      '<leader>dk',
      function()
        require('dap').up()
      end,
      desc = 'Up',
    },
    {
      '<leader>dl',
      function()
        require('dap').run_last()
      end,
      desc = 'Run Last',
    },
    {
      '<leader>do',
      function()
        require('dap').step_out()
      end,
      desc = 'Step Out',
    },
    {
      '<leader>dO',
      function()
        require('dap').step_over()
      end,
      desc = 'Step Over',
    },
    {
      '<leader>dP',
      function()
        require('dap').pause()
      end,
      desc = 'Pause',
    },
    {
      '<leader>dr',
      function()
        require('dap').repl.toggle()
      end,
      desc = 'Toggle REPL',
    },
    {
      '<leader>ds',
      function()
        require('dap').session()
      end,
      desc = 'Session',
    },
    {
      '<leader>dt',
      function()
        require('dap').terminate()
      end,
      desc = 'Terminate',
    },
    {
      '<leader>dw',
      function()
        require('dap.ui.widgets').hover()
      end,
      desc = 'Widgets',
    },
  }
end

local function get_dapui_keys()
  return {
    {
      '<leader>du',
      function()
        require('dapui').toggle({})
      end,
      desc = 'Dap UI',
    },
    {
      '<leader>de',
      function()
        require('dapui').eval()
      end,
      desc = 'Eval',
      mode = { 'n', 'v' },
    },
  }
end

local function jdtls_command(command, arguments, on_result)
  local client = vim.lsp.get_clients({ name = 'jdtls' })[1]
  if not client then
    error('jdtls is not attached, open a Java file first')
  end
  client:request('workspace/executeCommand', { command = command, arguments = arguments }, function(err, result)
    assert(not err, err and err.message)
    on_result(result)
  end)
end

local function setup_java_debugger(dap)
  dap.adapters.java = function(callback)
    jdtls_command('vscode.java.startDebugSession', nil, function(port)
      callback({
        type = 'server',
        host = '127.0.0.1',
        port = port,
        enrich_config = function(config, on_config)
          jdtls_command('vscode.java.resolveMainClass', nil, function(classes)
            local current_file = vim.api.nvim_buf_get_name(0)
            local main = vim.iter(classes):find(function(class)
              return class.filePath == current_file
            end) or classes[1]
            assert(main, 'jdtls found no main class')
            jdtls_command('vscode.java.resolveClasspath', { main.mainClass, main.projectName or vim.NIL }, function(paths)
              on_config(vim.tbl_extend('force', config, {
                mainClass = main.mainClass,
                projectName = main.projectName,
                modulePaths = paths[1],
                classPaths = paths[2],
              }))
            end)
          end)
        end,
      })
    end)
  end
  dap.configurations.java = {
    { type = 'java', request = 'launch', name = 'Launch current file', console = 'internalConsole' },
  }
end

-- Language-specific debugger configurations
local function setup_language_debuggers()
  local dap = require('dap')
  local utils = require('sylow.utils')
  local is_windows = utils.is_windows()
  local is_mac = utils.is_mac()
  local is_arm = utils.is_arm64()

  -- C#
  if is_mac and is_arm then
    require('netcoredbg-macOS-arm64').setup()
  else
    local mason_path = vim.fn.stdpath('data') .. '/mason/packages/netcoredbg/netcoredbg'
    local netcoredbg_adapter = {
      type = 'executable',
      command = mason_path,
      args = { '--interpreter=vscode' },
    }

    dap.adapters.netcoredbg = netcoredbg_adapter -- needed for normal debugging
    dap.adapters.coreclr = netcoredbg_adapter -- needed for unit test debugging
    dap.configurations.cs = {
      {
        type = 'coreclr',
        name = 'NetCoreDbg: Launch',
        request = 'launch',
        cwd = '${fileDirname}',
        program = function()
          return utils.smart_dll_picker()
        end,
      },
    }
  end

  -- Python
  dap.adapters.python = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. '/mason/packages/debugpy/venv/bin/python',
    args = { '-m', 'debugpy.adapter' },
  }
  dap.configurations.python = {
    {
      type = 'python',
      request = 'launch',
      name = 'Launch file',
      program = '${file}',
    },
  }

  -- C/C++/Rust
  dap.adapters.codelldb = {
    type = 'server',
    port = '${port}',
    executable = {
      command = vim.fn.stdpath('data') .. '/mason/bin/codelldb',
      args = { '--port', '${port}' },
      detached = not is_windows,
    },
  }

  -- C/C++
  dap.configurations.cpp = {
    {
      name = 'Debug Executable',
      type = 'codelldb',
      request = 'launch',
      program = function()
        -- Find all executable files in build or cmake-build directories
        local search_dirs = {
          vim.fn.getcwd() .. '/build/',
          vim.fn.getcwd() .. '/cmake-build/',
          vim.fn.getcwd() .. '/target/debug/', -- Added for Rust-like projects
        }

        local executables = {}
        for _, dir in ipairs(search_dirs) do
          local files = vim.fn.globpath(dir, '*', false, true)
          local dir_executables = vim.tbl_filter(function(file)
            local filename = vim.fn.fnamemodify(file, ':t')
            return not filename:match('^%.')
              and not filename:match('%.so$')
              and not filename:match('%.a$')
              and not filename:match('%.d$')
          end, files)

          vim.list_extend(executables, dir_executables)
        end

        -- If only one executable found, use it
        if #executables == 1 then
          return executables[1]
        end

        -- If multiple executables, let user choose
        if #executables > 1 then
          local co = coroutine.running()
          if co then
            vim.ui.select(executables, {
              prompt = 'Select executable to debug:',
              format_item = function(file)
                return vim.fn.fnamemodify(file, ':t')
              end,
            }, function(choice)
              coroutine.resume(co, choice)
            end)
            return coroutine.yield()
          end
          return executables[1]
        end

        -- Fallback to manual input if no executables found
        return vim.fn.input('Path to executable: ', vim.fn.getcwd(), 'file')
      end,
      cwd = '${workspaceFolder}',
      stopOnEntry = false,
    },
  }

  dap.configurations.c = dap.configurations.cpp
  dap.configurations.zig = dap.configurations.cpp

  -- Rust
  dap.configurations.rust = {
    {
      name = 'Debug Executable',
      type = 'codelldb',
      request = 'launch',
      program = function()
        -- Find all executable files in target/debug directory
        local debug_dir = vim.fn.getcwd() .. '/target/debug/'
        local files = vim.fn.globpath(debug_dir, '*', false, true)

        -- Filter out files that are not executables
        local executables = vim.tbl_filter(function(file)
          local filename = vim.fn.fnamemodify(file, ':t')
          -- Ignore common non-executable files
          return not filename:match('^%.') -- Ignore hidden files
            and not filename:match('%.so$') -- Ignore shared libraries
            and not filename:match('%.a$') -- Ignore static libraries
            and not filename:match('%.d$') -- Ignore dependency files
            and not filename:match('%.rlib$') -- Ignore Rust library files
        end, files)

        -- If only one executable found, use it
        if #executables == 1 then
          return executables[1]
        end

        -- If multiple executables, let user choose
        if #executables > 1 then
          -- Use a coroutine to handle the async selection
          local co = coroutine.running()
          if co then
            vim.ui.select(executables, {
              prompt = 'Select executable to debug:',
              format_item = function(file)
                return vim.fn.fnamemodify(file, ':t')
              end,
            }, function(choice)
              coroutine.resume(co, choice)
            end)
            return coroutine.yield()
          else
            -- Fallback if not in coroutine context
            print('Multiple executables found, using first one: ' .. executables[1])
            return executables[1]
          end
        end

        -- Fallback to manual input if no executables found
        return vim.fn.input('Path to executable: ', debug_dir, 'file')
      end,
      cwd = '${workspaceFolder}',
      stopOnEntry = false,
    },
  }

  -- Go
  dap.adapters.delve = {
    type = 'server',
    port = '${port}',
    executable = {
      command = vim.fn.stdpath('data') .. '/mason/packages/delve/dlv',
      args = { 'dap', '-l', '127.0.0.1:${port}' },
    },
  }
  dap.configurations.go = {
    {
      type = 'delve',
      name = 'Debug file',
      request = 'launch',
      program = './${relativeFileDirname}',
    },
  }

  -- JavaScript/TypeScript
  dap.adapters['pwa-node'] = {
    type = 'server',
    host = 'localhost',
    port = '${port}',
    executable = {
      command = vim.fn.stdpath('data') .. '/mason/bin/js-debug-adapter',
      args = { '${port}' },
    },
  }
  dap.configurations.javascript = {
    {
      name = 'Launch',
      type = 'pwa-node',
      request = 'launch',
      program = '${file}',
      cwd = '${workspaceFolder}',
    },
  }
  dap.configurations.typescript = dap.configurations.javascript
  dap.configurations.javascriptreact = dap.configurations.javascript
  dap.configurations.typescriptreact = dap.configurations.javascript

  -- Lua
  dap.adapters.nlua = function(callback, config)
    callback({ type = 'server', host = config.host or '127.0.0.1', port = config.port or 8086 })
  end
  dap.configurations.lua = {
    {
      type = 'nlua',
      request = 'attach',
      name = 'Attach to Neovim',
    },
  }

  dap.adapters.rdbg = function(callback, config)
    callback({
      type = 'server',
      host = '127.0.0.1',
      port = '${port}',
      executable = {
        command = 'rdbg',
        args = { '--open', '--port', '${port}', '-c', '--', 'ruby', config.script },
      },
    })
  end
  dap.configurations.ruby = {
    { type = 'rdbg', request = 'attach', name = 'Debug current file', script = '${file}', localfs = true },
  }

  local bashdb_dir = vim.fn.stdpath('data') .. '/mason/packages/bash-debug-adapter/extension/bashdb_dir'
  dap.adapters.bashdb = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. '/mason/bin/bash-debug-adapter',
  }
  dap.configurations.sh = {
    {
      type = 'bashdb',
      request = 'launch',
      name = 'Debug current script',
      program = '${file}',
      cwd = '${fileDirname}',
      pathBashdb = bashdb_dir .. '/bashdb',
      pathBashdbLib = bashdb_dir,
      pathBash = vim.fn.exepath('bash'),
      pathCat = 'cat',
      pathMkfifo = 'mkfifo',
      pathPkill = 'pkill',
      args = {},
      env = {},
      terminalKind = 'integrated',
    },
  }

  if is_mac then
    dap.adapters['lldb-dap'] = { type = 'executable', command = 'xcrun', args = { 'lldb-dap' } }
  end

  -- Dart/Flutter
  dap.adapters.dart = {
    type = 'executable',
    command = 'dart',
    args = { 'debug_adapter' },
  }
  dap.adapters.flutter = {
    type = 'executable',
    command = 'flutter',
    args = { 'debug_adapter' },
  }
  dap.configurations.dart = {
    {
      type = 'dart',
      request = 'launch',
      name = 'Launch Dart',
      program = '${workspaceFolder}/lib/main.dart',
    },
  }

  setup_java_debugger(dap)

  -- Kotlin
  dap.adapters.kotlin = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. '/mason/bin/kotlin-debug-adapter',
  }
  dap.configurations.kotlin = {
    {
      type = 'kotlin',
      request = 'launch',
      name = 'Debug current file',
      mainClass = function()
        local source_path = vim.api.nvim_buf_get_name(0):match('/src/main/%a+/(.+)%.kt$')
        assert(source_path, 'expected a file under src/main/<language>/')
        return (source_path:gsub('/', '.')) .. 'Kt'
      end,
      projectRoot = '${workspaceFolder}',
      enableJsonLogging = false,
    },
    {
      type = 'kotlin',
      request = 'attach',
      name = 'Attach to remote process',
      port = 5005,
      hostName = 'localhost',
      projectRoot = vim.fn.getcwd(),
      timeout = 2000,
    },
  }
end

-- Base DAP setup
local function setup_dap()
  vim.api.nvim_set_hl(0, 'DapStoppedLine', { default = true, link = 'Visual' })

  -- Setup language configurations
  setup_language_debuggers()

  -- VSCode launch.json support
  local vscode = require('dap.ext.vscode')
  local json = require('plenary.json')
  vscode.json_decode = function(str)
    return vim.json.decode(json.json_strip_comments(str))
  end
end

-- DAP UI setup
local function setup_dapui(_, opts)
  local dap = require('dap')
  local dapui = require('dapui')
  dapui.setup(opts)

  -- Auto open/close DAP UI
  dap.listeners.before.attach.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.launch.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
  end
  dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
  end
end

-- Mason DAP setup
local function setup_mason_dap()
  return {
    automatic_installation = true,
    -- nvim-dap adapter names, not Mason package names (those are silently skipped)
    ensure_installed = {
      'coreclr', -- C#
      'codelldb', -- C/C++/Rust
      'python', -- Python
      'js', -- JavaScript/TypeScript
      'dart', -- Dart/Flutter
      'kotlin', -- Kotlin
      'delve', -- Go
    },
  }
end

return {
  -- Main DAP plugin
  {
    'mfussenegger/nvim-dap',
    keys = get_dap_keys,
    dependencies = {
      'rcarriga/nvim-dap-ui',
      'theHamsta/nvim-dap-virtual-text',
      'jay-babu/mason-nvim-dap.nvim',
      'jbyuki/one-small-step-for-vimkind',
    },
    config = setup_dap,
  },

  -- DAP Virtual Text
  {
    'theHamsta/nvim-dap-virtual-text',
    dependencies = { 'mfussenegger/nvim-dap' },
    opts = {
      enabled = true,
      highlight_changed_variables = true,
      show_stop_reason = true,
    },
  },

  -- DAP UI
  {
    'rcarriga/nvim-dap-ui',
    dependencies = {
      'mfussenegger/nvim-dap',
      'nvim-neotest/nvim-nio',
    },
    keys = get_dapui_keys,
    opts = {
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      layouts = {
        {
          elements = {
            { id = 'scopes', size = 0.25 },
            { id = 'breakpoints', size = 0.25 },
            { id = 'stacks', size = 0.25 },
            { id = 'watches', size = 0.25 },
          },
          size = 40,
          position = 'left',
        },
        {
          elements = {
            { id = 'repl', size = 0.5 },
            { id = 'console', size = 0.5 },
          },
          size = 10,
          position = 'bottom',
        },
      },
    },
    config = setup_dapui,
  },

  -- Mason DAP integration
  {
    'jay-babu/mason-nvim-dap.nvim',
    dependencies = {
      'williamboman/mason.nvim',
      'mfussenegger/nvim-dap',
    },
    cmd = { 'DapInstall', 'DapUninstall' },
    opts = setup_mason_dap,
  },
}
