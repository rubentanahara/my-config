local utils = require('sylow.utils')
local ui = require('sylow.utils.ui')
local maps = utils.get_mappings_template()

maps.i['jk'] = { '<ESC>', desc = 'Exit insert mode' }
maps.n['j'] = { "v:count == 0 ? 'gj' : 'j'", expr = true, desc = 'Move cursor down' }
maps.n['k'] = { "v:count == 0 ? 'gk' : 'k'", expr = true, desc = 'Move cursor up' }
maps.n['0'] = { '^', desc = 'First non-blank character' }
maps.i['<C-b>'] = { '<ESC>^i', desc = 'Beginning of line' }
maps.i['<C-e>'] = { '<ESC>$a', desc = 'End of line' }
maps.n['<leader>ss'] = { '<cmd>split<cr>', desc = 'Split horizontal' }
maps.n['<leader>sv'] = { '<cmd>vsplit<cr>', desc = 'Split vertical' }
maps.n['<leader>se'] = { '<C-w>=', desc = 'Equalize splits' }
maps.n['<leader>sc'] = { '<cmd>close<cr>', desc = 'Close current split' }
local function goto_line(default)
  return function()
    utils.without_animation(function()
      vim.cmd('normal! ' .. (vim.v.count > 0 and vim.v.count .. 'G' or default))
    end)
  end
end

maps.n['gg'] = { goto_line('gg0'), desc = 'Go to first line and column' }
maps.n['G'] = { goto_line('G$'), desc = 'Go to last line and column' }
maps.x['gg'] = { goto_line('gg0'), desc = 'Go to first line and column (visual)' }
maps.x['G'] = { goto_line('G$'), desc = 'Go to last line and column (visual)' }
maps.n['<leader><CR>'] = { utils.clear_search, desc = 'Clear search highlight' }
maps.n['<leader>j'] = { '<cmd>w<cr>', desc = 'Save file' }
maps.n['<leader>k'] = { '<cmd>q<cr>', desc = 'Quit' }
maps.n['<leader>n'] = { '<cmd>enew<cr>', desc = 'New file' }
maps.n['gx'] = {
  function()
    vim.ui.open(vim.fn.expand('<cfile>'))
  end,
  desc = 'Open file under cursor',
}

maps.n['<A-j>'] = { '<cmd>m .+1<cr>==', desc = 'Move line down' }
maps.n['<A-k>'] = { '<cmd>m .-2<cr>==', desc = 'Move line up' }
maps.v['<A-j>'] = { ":m '>+1<CR>gv=gv", desc = 'Move selection down' }
maps.v['<A-k>'] = { ":m '<-2<CR>gv=gv", desc = 'Move selection up' }
maps.x['<S-Tab>'] = { '<gv', desc = 'Unindent line' }
maps.x['<Tab>'] = { '>gv', desc = 'Indent line' }
maps.x['<'] = { '<gv', desc = 'Unindent line' }
maps.x['>'] = { '>gv', desc = 'Indent line' }
-- `expr` keeps the count and register, so `3x` and `"_x` work
local function cut_or_delete_blank_line(key)
  return function()
    local on_blank_line = vim.fn.col('.') == 1 and vim.fn.getline('.'):match('^%s*$')
    return on_blank_line and 'dd$' or key
  end
end

maps.n['x'] = { cut_or_delete_blank_line('x'), expr = true, desc = 'Cut character' }
maps.n['X'] = { cut_or_delete_blank_line('X'), expr = true, desc = 'Cut character backward' }
-- `x`, not `v`: `v` includes select mode, where typing over a snippet placeholder must insert the key
maps.x['p'] = { 'P', desc = 'Paste without yanking' }
maps.x['P'] = { 'p', desc = 'Paste and yank' }
maps.n['+'] = { '<C-a>', desc = 'Increment number' }
maps.n['-'] = { '<C-x>', desc = 'Decrement number' }
maps.n['gcb'] = { 'o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', desc = 'Comment below' }
maps.n['gca'] = { 'O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', desc = 'Comment above' }
maps.n['<leader>zc'] = { 'zc', desc = 'Close fold' }
maps.n['<leader>zo'] = { 'zo', desc = 'Open fold' }
maps.n['<leader>za'] = { 'za', desc = 'Toggle fold' }
maps.n['<leader>zC'] = { 'zM', desc = 'Close all folds' }
maps.n['<leader>zA'] = { 'zR', desc = 'Open all folds' }
maps.n['<leader>zX'] = { 'zx', desc = 'Update folds' }
maps.n['[z'] = { '[z', desc = 'Go to start of current fold' }
maps.n[']z'] = { ']z', desc = 'Go to end of current fold' }
maps.n['<leader>xd'] = { vim.diagnostic.open_float, desc = 'Line diagnostics' }
maps.n['<leader>ub'] = { ui.toggle_background, desc = 'Background' }
maps.n['<leader>tn'] = { ui.change_number, desc = 'Toggle line numbers' }
maps.n['<leader>ti'] = { ui.set_indent, desc = 'Set indentation' }
maps.n['<leader>ts'] = { ui.toggle_spell, desc = 'Toggle spell check' }
maps.n['<leader>tw'] = { ui.toggle_wrap, desc = 'Toggle word wrap' }
maps.n['<leader>tc'] = { ui.toggle_conceal, desc = 'Toggle conceal' }
maps.n['<leader>tf'] = { ui.toggle_autoformat, desc = 'Toggle autoformat' }
maps.n['<leader>td'] = { ui.toggle_diagnostics, desc = 'Toggle diagnostics' }
maps.n['<leader>tg'] = { ui.toggle_signcolumn, desc = 'Toggle signcolumn' }
maps.n['<leader>tl'] = { ui.toggle_statusline, desc = 'Toggle statusline' }
maps.n['<leader>tP'] = { ui.toggle_paste, desc = 'Toggle paste mode' }
maps.n['<leader>tt'] = { ui.toggle_tabline, desc = 'Toggle tabline' }
maps.n['<leader>tu'] = { ui.toggle_url_effect, desc = 'Toggle URL highlight' }
maps.n['<leader>ty'] = { ui.toggle_buffer_syntax, desc = 'Toggle syntax highlight (buffer)' }
maps.n['<leader>th'] = { ui.toggle_foldcolumn, desc = 'Toggle foldcolumn' }
maps.n['<leader>tN'] = { ui.toggle_ui_notifications, desc = 'UI notifications' }
maps.n['<leader>tz'] = { ui.toggle_zen_mode, desc = 'Zen mode' }
maps.n['<leader>tp'] = { '<cmd>Markview toggle<cr>', desc = 'Toggle markdown preview' }
maps.n['<leader>mg'] = {
  function()
    if vim.bo.filetype ~= 'markdown' then
      vim.notify('Glow: not a markdown file', vim.log.levels.WARN)
      return
    end
    local win = vim.api.nvim_get_current_win()
    local md_buf = vim.api.nvim_get_current_buf()
    vim.cmd.enew()
    local glow_buf = vim.api.nvim_get_current_buf()
    vim.fn.jobstart({ 'glow', '-p', vim.api.nvim_buf_get_name(md_buf) }, {
      term = true,
      on_exit = function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_set_buf(win, md_buf)
        end
        vim.api.nvim_buf_delete(glow_buf, { force = true })
      end,
    })
    vim.cmd.startinsert()
  end,
  desc = 'Markdown: Glow preview',
}
maps.n['<leader>pl'] = { '<cmd>Lazy<cr>', desc = 'Open Lazy' }

utils.set_mappings(maps, { silent = true, noremap = true })
