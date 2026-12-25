-- Iridescent Isle, high contrast: pure black or white with text at 7:1 or better (WCAG AAA).
-- Follows 'background' like iridescent-isle.

require('sylow.colors.iridescent-isle')('iridescent-isle-high-contrast', {
  dark = {
    bg = '#000000',
    surface = '#101014',
    raised = '#1E1C28',
    selection = '#2A2160',
    border = '#8F8A9C',
    fg = '#FFFFFF',
    muted = '#CFCAC0',
    faint = '#B5B0A6',
    accent = '#C2B8FF',
    accent_alt = '#D9D3FF',
    ok = '#9FEBB5',
    warn = '#FFD48A',
    error = '#FFB3B9',
    info = '#A3D3FF',
    hint = '#96EBE1',
    diff_add = '#0C3A1D',
    diff_change = '#0B1226',
    diff_delete = '#4F1520',
    diff_text = '#1C2C5E',
  },
  light = {
    bg = '#FFFFFF',
    surface = '#F4F1EA',
    raised = '#E8E3D8',
    selection = '#DDD7FF',
    border = '#6E6A63',
    fg = '#000000',
    muted = '#3D3932',
    faint = '#524E46',
    accent = '#3B2A9E', -- brand: Abyss
    accent_alt = '#2E2180', -- brand: light logo gradient end
    ok = '#0F4423',
    warn = '#523400',
    error = '#7D0F22',
    info = '#0C3F68',
    hint = '#0A4541',
    diff_add = '#C4EBC4',
    diff_change = '#DFE9FB',
    diff_delete = '#FBD0D0',
    diff_text = '#C3D7FA',
  },
})
