-- On demand only: <C-g> in insert mode asks Claude. Automatic requests are off by default
return {
  'ramanshrivastava/claude-complete.nvim',
  event = 'InsertEnter',
  opts = {},
}
