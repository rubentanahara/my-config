return {
  'stevearc/conform.nvim',
  cmd = 'ConformInfo',
  keys = {
    {
      '<leader>cf',
      function()
        require('conform').format({
          lsp_format = 'fallback',
          async = true,
          timeout_ms = 1000,
        })
      end,
      mode = { 'n', 'v' },
      desc = 'Format file or range (in visual mode)',
    },
  },
  config = function()
    local conform = require('conform')

    local function js_formatter(bufnr)
      local biome_root = vim.fs.find({ 'biome.json', 'biome.jsonc' }, {
        upward = true,
        path = vim.api.nvim_buf_get_name(bufnr),
      })[1]
      return biome_root and { 'biome' } or { 'prettier' }
    end

    conform.setup({
      formatters_by_ft = {
        lua = { 'stylua' },
        javascript = js_formatter,
        javascriptreact = js_formatter,
        typescript = js_formatter,
        typescriptreact = js_formatter,
        kotlin = { 'ktlint' },
        python = { 'black' },
        cs = { 'csharpier' },
        json = { 'jq' },
        yaml = { 'yamlfmt' },
        toml = { 'taplo' },
        swift = { 'swiftformat' },
        sh = { 'shfmt' },
        bash = { 'shfmt' },
        zsh = { 'shfmt' },
        terraform = { 'terraform_fmt' },
        dockerfile = { 'dockerfmt' },
        sql = { 'sqlfmt' },
        ruby = { 'rubocop' },
        markdown = { 'prettier' },
        html = { 'prettier' },
        css = { 'prettier' },
        scss = { 'prettier' },
      },
    })
  end,
}
