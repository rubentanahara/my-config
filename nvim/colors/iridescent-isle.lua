-- Iridescent Isle: the marooned.ai brand palette, dark on Midnight and light on Bone.
-- Follows 'background', so `:set background=light` (or <leader>ub) switches variant.
-- Tokens marked "brand" come from the brand file. The rest are derived for editor use.

require('sylow.colors.iridescent-isle')('iridescent-isle', {
  dark = {
    bg = '#0A0A0C', -- brand: Midnight
    surface = '#141318', -- floats, status line
    raised = '#1F1D26', -- cursor line, folds
    selection = '#2C2650',
    border = '#4A4653',
    fg = '#ECE8DF', -- brand: Bone
    muted = '#A39E94', -- brand: Wet Sand
    faint = '#6E6A63', -- line numbers and other non-text only
    accent = '#9D8CFF', -- brand: Dusk
    accent_alt = '#B9AEFF', -- brand: light logo gradient start
    ok = '#8FCFA3',
    warn = '#E5BE7D',
    error = '#F48A94',
    info = '#85BCEB',
    hint = '#7FCFC6',
    diff_add = '#14291C',
    diff_change = '#1B2238',
    diff_delete = '#341820',
    diff_text = '#34406B',
  },
  light = {
    bg = '#ECE8DF', -- brand: Bone
    surface = '#E2DDD1',
    raised = '#D8D2C4',
    selection = '#DAD4F6',
    border = '#ABA496',
    fg = '#0A0A0C', -- brand: Midnight
    muted = '#575249', -- Wet Sand is only ~2:1 on Bone, so this is a darker sand
    faint = '#857F73',
    accent = '#5B47D6', -- brand: Deep Dusk
    accent_alt = '#3B2A9E', -- brand: Abyss
    ok = '#22613A',
    warn = '#944A00',
    error = '#A31F35',
    info = '#1B5788',
    hint = '#155F59',
    diff_add = '#CFE3CC',
    diff_change = '#D3DCEB',
    diff_delete = '#F0CFCF',
    diff_text = '#B3C6E6',
  },
})
