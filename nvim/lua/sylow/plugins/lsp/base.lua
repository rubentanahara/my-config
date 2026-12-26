local lsp_utils = require('sylow.utils.lsp')
local utils = require('sylow.utils')
local get_icon = utils.get_icon

local function setup_mason()
  return {
    registries = {
      'github:nvim-java/mason-registry',
      'github:mason-org/mason-registry',
      'github:Crashdummyy/mason-registry',
    },
    ui = {
      icons = {
        package_installed = get_icon('MasonInstalled'),
        package_uninstalled = get_icon('MasonUninstalled'),
        package_pending = get_icon('MasonPending'),
      },
    },
  }
end

local MACOS_ONLY_TOOLS = {
  'swiftformat',
  'swiftlint',
  'xcbeautify',
  'xcode-build-server',
  'xcodegen',
  'xcodeprojectcli',
}

local function setup_mason_tool_installer()
  local opts = {
    ensure_installed = {
      -- Formatters
      'clang-format', -- cpp,c'
      'stylua', -- lua
      'prettier', -- js,ts
      { 'csharpier', version = '1.2.6' }, -- cs, newer versions need a newer .NET runtime
      'shfmt', -- sh
      'dockerfmt',
      'sqlfmt',
      'rubocop',
      'java-debug-adapter',
      'bash-debug-adapter',
      -- 'rustfmt', -- rust
      'black', -- python
      'xmlformatter',
      'ktfmt', -- kotlin'
      'yamlfmt',
      -- Linters
      'bacon', -- rust
      'ktlint', -- kotlin'
      -- LSP
      'roslyn', --cs
      'jdtls', --java
    },
    auto_update = false,
    run_on_start = true,
    start_delay = 3000,
    -- Names above are Mason's own, so skip the lookups that would load these plugins (and all of nvim-dap)
    integrations = { ['mason-lspconfig'] = false, ['mason-nvim-dap'] = false },
  }
  if utils.is_mac() then
    vim.list_extend(opts.ensure_installed, MACOS_ONLY_TOOLS)
  end
  return opts
end

local function setup_mason_lspconfig()
  return {
    ensure_installed = {
      'clangd', --cpp,c
      'lua_ls', -- lua
      'ts_ls', -- js,ts
      'eslint', -- js,ts lint
      'biome', -- js,ts lint/format
      'rust_analyzer', -- rust
      'pyright', -- python
      'kotlin_lsp',
      'taplo',
      'yamlls',
      'jsonls',
      'html',
      'cssls',
      'bashls',
      'terraformls',
      'ruby_lsp',
      'intelephense', -- php
      'zls',
    },
    -- stylua is a formatter (run via conform.nvim), not a language server.
    -- nvim-lspconfig ships a `stylua` config using `stylua --lsp`, which only
    -- exists in stylua nightly; on stable it exits 2. Keep it from auto-enabling.
    automatic_enable = { exclude = { 'stylua', 'stylua3p_ls', 'rust_analyzer', 'dockerls' } },
  }
end

local mason_keys = {
  { '<leader>mo', '<cmd>Mason<cr>', desc = 'Mason' },
  { '<leader>mi', '<cmd>MasonInstall<cr>', desc = 'Mason Install' },
  { '<leader>mu', '<cmd>MasonUninstall<cr>', desc = 'Mason Uninstall' },
  { '<leader>ma', '<cmd>MasonUninstallAll<cr>', desc = 'Mason Uninstall All' },
  { '<leader>ml', '<cmd>MasonLog<cr>', desc = 'Mason Log' },
  { '<leader>mU', '<cmd>MasonUpdate<cr>', desc = 'Mason Update' },
}

local mason_cmds = {
  'Mason',
  'MasonInstall',
  'MasonUninstall',
  'MasonUninstallAll',
  'MasonLog',
  'MasonUpdate',
}

return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    'williamboman/mason.nvim',
    cmd = mason_cmds,
    keys = mason_keys,
    build = ':MasonUpdate',
    opts = setup_mason,
  },
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    event = 'VeryLazy',
    dependencies = { 'williamboman/mason.nvim' },
    opts = setup_mason_tool_installer,
    config = function(_, opts)
      local installer = require('mason-tool-installer')
      installer.setup(opts)
      installer.run_on_start() -- the plugin does this on VimEnter, which has already passed
    end,
  },
  {
    'williamboman/mason-lspconfig.nvim',
    event = 'VeryLazy', -- vim.lsp.enable() also attaches to buffers that are already open
    -- nvim-lspconfig provides the server commands, so it must be loaded before servers are enabled
    dependencies = { 'williamboman/mason.nvim', 'neovim/nvim-lspconfig' },
    opts = setup_mason_lspconfig,
    config = function(_, opts)
      lsp_utils.apply_server_settings() -- before setup, which enables the installed servers
      require('mason-lspconfig').setup(opts)
      vim.lsp.enable('jdtls') -- the nvim-java registry entry has no lspconfig mapping, so it is not auto-enabled
    end,
  },
  {
    'neovim/nvim-lspconfig',
    config = function()
      lsp_utils.apply_default_lsp_settings()
    end,
  },
}
