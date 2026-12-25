return {
  'diniamo/direnv.nvim',
  lazy = false,
  cond = function()
    return vim.fn.executable('direnv') == 1
  end,
  opts = {
    auto_load = true,
  },
}
