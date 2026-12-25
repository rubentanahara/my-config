local utils = require('sylow.utils')
local get_icon = utils.get_icon

-- The marooned.ai mark, traced from the website's SVG
local logo = {
  '                                    ▄███▙▖',
  '                   ▄▄▄▄▄▖           ▜████▌',
  '           ▗▄▄██████████████▙▄▄       ▀▘  ',
  '        ▗▄██████████████████████▙▄        ',
  '       ▟██████████████████████████▙▖      ',
  '     ▗██████████████████████████████▖     ',
  '     ████████████████████████████████     ',
  '    ▐████████████████████████████████▌    ',
  '    ▟████████████████████████████████▌    ',
  '    ▜████████████████████████████████     ',
  '    ▝███████████████████████████████▘     ',
  '     ▀█████████████████████████████▘      ',
  '      ▝▜█████████████████████████▛▘       ',
  '        ▝▀████████████████████▛▀          ',
  '            ▀▀▀██████████▛▀▀▘             ',
}
local wordmark = { 'marooned', '.ai' }
local steps = 16

-- Brand logo gradients: start, middle (at 45%) and end
local gradients = {
  dark = { 0xECE8DF, 0x9D8CFF, 0x3B2A9E },
  light = { 0xB9AEFF, 0x7B68EE, 0x2E2180 },
}

local function mix(from, to, amount)
  local color = 0
  for shift = 16, 0, -8 do
    local a, b = bit.band(bit.rshift(from, shift), 0xFF), bit.band(bit.rshift(to, shift), 0xFF)
    color = color + bit.lshift(math.floor(a + (b - a) * amount + 0.5), shift)
  end
  return color
end

local function set_logo_colors()
  local from, middle, to = unpack(gradients[vim.o.background])
  for step = 0, steps do
    local t = step / steps
    local color = t < 0.45 and mix(from, middle, t / 0.45) or mix(middle, to, (t - 0.45) / 0.55)
    vim.api.nvim_set_hl(0, 'DashboardLogo' .. step, { fg = color })
  end
end

-- How far a cell is along the gradient, from 0 to 1. The droplet has its own gradient
local function gradient_position(row, col)
  local x, y = (col - 4) / 33, (row - 1.6) / 13.4
  if row <= 3 and col > 34 then
    x, y = (col - 36) / 6, row / 3
  end
  return math.min(math.max(((x - 0.15) * 0.7 + (y - 0.1) * 0.85) / 1.2125, 0), 1)
end

local function color_logo()
  local buf = vim.iter(vim.api.nvim_list_bufs()):find(function(b)
    return vim.bo[b].filetype == 'dashboard'
  end)
  if not buf then
    return
  end
  local ns = vim.api.nvim_create_namespace('dashboard_logo')
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local function highlight(row, from, to, group)
    vim.api.nvim_buf_set_extmark(buf, ns, row, from, { end_col = to, hl_group = group, priority = 5000 })
  end

  for i, art in ipairs(logo) do
    local line = vim.api.nvim_buf_get_lines(buf, i, i + 1, false)[1]
    local padding = #line - #art
    local starts = vim.str_utf_pos(art)
    for col, start in ipairs(starts) do
      local step = math.floor(gradient_position(i - 0.5, col - 0.5) * steps + 0.5)
      highlight(i, padding + start - 1, padding + (starts[col + 1] or #art + 1) - 1, 'DashboardLogo' .. step)
    end
  end

  local row = #logo + 2
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  highlight(row, 0, #line - #wordmark[2], 'Normal')
  highlight(row, #line - #wordmark[2], #line, 'Title')
end

return {
  'nvimdev/dashboard-nvim',
  event = 'VimEnter',
  init = function()
    set_logo_colors()
    vim.api.nvim_create_autocmd('ColorScheme', { callback = set_logo_colors })
    vim.api.nvim_create_autocmd('User', { pattern = 'DashboardLoaded', callback = color_logo })
  end,
  opts = {
    theme = 'doom',
    hide = {
      statusline = false,
      tabline = false,
      winbar = false,
    },
    config = {
      header = vim.iter({ '', logo, '', table.concat(wordmark), '', '' }):flatten():totable(),
      center = {
        {
          action = 'Telescope find_files',
          desc = ' Find file',
          icon = get_icon('Find'),
          key = 'f',
        },
        {
          action = 'e $MYVIMRC',
          desc = ' Config',
          icon = get_icon('Vim'),
          key = 'c',
        },
        {
          action = 'qa',
          desc = ' Quit',
          icon = get_icon('BufferClose'),
          key = 'q',
        },
      },
      footer = function()
        local stats = require('lazy').stats()
        local ms = (math.floor(stats.startuptime * 100 + 0.5) / 100)

        local lines = {}
        local win_height = vim.api.nvim_win_get_height(0)
        local used_lines = #logo + 5 + 1 + (4 * 2)
        local padding_lines = math.max(3, win_height - used_lines)

        for _ = 1, padding_lines do
          table.insert(lines, '')
        end

        table.insert(
          lines,
          '⚡️  Neovim loaded ' .. stats.loaded .. '/' .. stats.count .. ' plugins in ' .. ms .. 'ms'
        )

        return lines
      end,
    },
  },
}
