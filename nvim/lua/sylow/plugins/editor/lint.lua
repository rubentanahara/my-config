local function lint_on_change()
  local lint = require('lint')
  lint.linters_by_ft = { swift = { 'swiftlint' }, zsh = { 'zsh' } }
  vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
    group = vim.api.nvim_create_augroup('sylow_lint', { clear = true }),
    callback = function()
      lint.try_lint()
    end,
  })
  lint.try_lint()
end

return {
  'mfussenegger/nvim-lint',
  ft = { 'swift', 'zsh' },
  config = lint_on_change,
}
