return {
  'NvChad/nvim-colorizer.lua',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    filetypes = {
      '*',
      '!lazy',
      '!mason',
      -- The Sass parser is slow to attach, so only run it where Sass variables exist
      sass = { sass = { enable = true, parsers = { 'css' } } },
      scss = { sass = { enable = true, parsers = { 'css' } } },
    },
    user_default_options = {
      RGB = true,
      RRGGBB = true,
      names = true,
      RRGGBBAA = true,
      AARRGGBB = false,
      rgb_fn = true,
      hsl_fn = true,
      css = true,
      css_fn = true,
      mode = 'background',
      tailwind = true,
      virtualtext = '■',
    },
    buftypes = {
      '*',
      '!prompt',
      '!popup',
    },
  },
}
