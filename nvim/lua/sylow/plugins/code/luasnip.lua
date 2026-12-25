local is_windows = vim.fn.has('win32') == 1

-- Local helper functions
local function setup_luasnip()
  return {
    history = true,
    delete_check_events = 'TextChanged',
    region_check_events = 'CursorMoved',
    update_events = 'TextChanged,TextChangedI',
  }
end

local function configure_luasnip(_, opts)
  local luasnip = require('luasnip')
  luasnip.config.setup(opts)

  -- Load snippets from various sources
  vim.tbl_map(function(type)
    require('luasnip.loaders.from_' .. type).lazy_load()
  end, { 'vscode', 'snipmate', 'lua' })

  -- Custom snippet paths
  require('luasnip.loaders.from_vscode').lazy_load({
    paths = { vim.fn.stdpath('config') .. '/snippets' },
  })

  -- Filetype extensions for documentation snippets
  local filetype_extensions = {
    lua = { 'luadoc' },
    typescript = { 'tsdoc' },
    javascript = { 'jsdoc' },
    python = { 'pydoc' },
    rust = { 'rustdoc' },
    cs = { 'csharpdoc' },
    cpp = { 'cppdoc' },
  }

  for ft, exts in pairs(filetype_extensions) do
    luasnip.filetype_extend(ft, exts)
  end
end

return {
  -- Friendly snippets collection
  {
    'rafamadriz/friendly-snippets',
    lazy = true,
    config = function()
      require('luasnip.loaders.from_vscode').lazy_load()
    end,
  },

  -- Additional snippets
  {
    'zeioth/NormalSnippets',
    lazy = true,
    dependencies = { 'L3MON4D3/LuaSnip' },
  },

  -- Telescope integration for snippets. `:Telescope luasnip` loads it.
  -- Don't add `cmd = 'Telescope'`: two owners of one command can delete it, depending on load order
  {
    'benfowler/telescope-luasnip.nvim',
    dependencies = {
      'L3MON4D3/LuaSnip',
      'nvim-telescope/telescope.nvim',
    },
  },

  -- Main LuaSnip plugin
  {
    'L3MON4D3/LuaSnip',
    build = not is_windows and 'make install_jsregexp' or nil,
    dependencies = {
      'rafamadriz/friendly-snippets',
      'zeioth/NormalSnippets',
    },
    opts = setup_luasnip,
    config = configure_luasnip,
  },
}
