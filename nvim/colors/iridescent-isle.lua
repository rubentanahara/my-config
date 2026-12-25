-- Iridescent Isle: the marooned.ai brand palette, dark on Midnight and light on Bone.
-- Follows 'background', so `:set background=light` (or <leader>ub) switches variant.
-- Tokens marked "brand" come from the brand file. The rest are derived for editor use.

local palettes = {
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
}

vim.cmd('highlight clear')
vim.g.colors_name = 'iridescent-isle'

local c = palettes[vim.o.background]

local groups = {
  -- Editor
  Normal = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.surface },
  FloatBorder = { fg = c.border, bg = c.surface },
  FloatTitle = { fg = c.accent, bg = c.surface, bold = true },
  WinSeparator = { fg = c.border },
  Cursor = { fg = c.bg, bg = c.accent },
  CursorLine = { bg = c.raised },
  CursorColumn = { link = 'CursorLine' },
  ColorColumn = { bg = c.surface },
  CursorLineNr = { fg = c.accent, bold = true },
  LineNr = { fg = c.faint },
  SignColumn = { fg = c.faint },
  FoldColumn = { fg = c.faint },
  Folded = { fg = c.muted, bg = c.raised },
  NonText = { fg = c.faint },
  Whitespace = { fg = c.border },
  SpecialKey = { fg = c.faint },
  Conceal = { fg = c.muted },
  Visual = { bg = c.selection },
  Search = { fg = c.fg, bg = c.selection, underline = true },
  CurSearch = { fg = c.bg, bg = c.accent },
  IncSearch = { link = 'CurSearch' },
  Substitute = { fg = c.bg, bg = c.error },
  MatchParen = { fg = c.accent_alt, bg = c.selection, bold = true },
  Pmenu = { fg = c.fg, bg = c.surface },
  PmenuSel = { fg = c.bg, bg = c.accent },
  PmenuSbar = { bg = c.raised },
  PmenuThumb = { bg = c.border },
  WildMenu = { link = 'PmenuSel' },
  QuickFixLine = { bg = c.selection },
  StatusLine = { fg = c.fg, bg = c.surface },
  StatusLineNC = { fg = c.muted, bg = c.surface },
  TabLine = { fg = c.muted, bg = c.surface },
  TabLineFill = { bg = c.bg },
  TabLineSel = { fg = c.accent, bg = c.bg, bold = true },
  WinBar = { fg = c.fg, bold = true },
  WinBarNC = { fg = c.muted },
  Title = { fg = c.accent, bold = true },
  Directory = { fg = c.accent },
  ModeMsg = { fg = c.muted },
  MoreMsg = { fg = c.ok },
  Question = { fg = c.accent },
  OkMsg = { fg = c.ok },
  ErrorMsg = { fg = c.error },
  WarningMsg = { fg = c.warn },
  SpellBad = { sp = c.error, undercurl = true },
  SpellCap = { sp = c.warn, undercurl = true },
  SpellLocal = { sp = c.info, undercurl = true },
  SpellRare = { sp = c.hint, undercurl = true },

  -- Syntax (treesitter captures and LSP semantic tokens link to these by default)
  Comment = { fg = c.muted, italic = true },
  Constant = { fg = c.warn },
  String = { fg = c.ok },
  Identifier = { fg = c.fg },
  Function = { fg = c.accent_alt },
  Statement = { fg = c.accent },
  Operator = { fg = c.muted },
  Delimiter = { fg = c.muted },
  PreProc = { fg = c.accent },
  Type = { fg = c.info },
  Special = { fg = c.hint },
  Underlined = { fg = c.accent, underline = true },
  Error = { fg = c.error },
  Todo = { fg = c.accent, bold = true },
  ['@variable'] = { fg = c.fg },
  ['@variable.builtin'] = { fg = c.error },
  ['@markup.heading'] = { fg = c.accent_alt, bold = true },
  ['@markup.raw'] = { fg = c.ok },
  ['@markup.quote'] = { fg = c.muted, italic = true },

  -- Diagnostics
  DiagnosticError = { fg = c.error },
  DiagnosticWarn = { fg = c.warn },
  DiagnosticInfo = { fg = c.info },
  DiagnosticHint = { fg = c.hint },
  DiagnosticOk = { fg = c.ok },
  DiagnosticUnderlineError = { sp = c.error, undercurl = true },
  DiagnosticUnderlineWarn = { sp = c.warn, undercurl = true },
  DiagnosticUnderlineInfo = { sp = c.info, undercurl = true },
  DiagnosticUnderlineHint = { sp = c.hint, undercurl = true },
  DiagnosticUnderlineOk = { sp = c.ok, undercurl = true },
  DiagnosticDeprecated = { sp = c.error, strikethrough = true },
  LspReferenceText = { bg = c.raised },

  -- Diff
  DiffAdd = { bg = c.diff_add },
  DiffChange = { bg = c.diff_change },
  DiffDelete = { fg = c.error, bg = c.diff_delete },
  DiffText = { bg = c.diff_text },
  Added = { fg = c.ok },
  Changed = { fg = c.info },
  Removed = { fg = c.error },

  -- Plugins that hard-code colours unreadable on Bone
  CoverageCovered = { fg = c.ok },
  CoveragePartial = { fg = c.warn },
  CoverageUncovered = { fg = c.error },
  NeoTreeDimText = { fg = c.faint },
  NeoTreeDotfile = { fg = c.muted },
  NeoTreeFileStats = { fg = c.muted },
  NeoTreeFileStatsHeader = { fg = c.muted, bold = true },
  NeoTreeGitConflict = { fg = c.error, bold = true },
  NeoTreeGitUntracked = { fg = c.warn, italic = true },
  NeoTreeMessage = { fg = c.muted, italic = true },
  NeoTreeModified = { fg = c.warn },
  NeoTreeTabInactive = { fg = c.muted, bg = c.surface },
  NeoTreeTabSeparatorActive = { fg = c.border },
  NeoTreeTabSeparatorInactive = { fg = c.border, bg = c.surface },
  NeoTreeTitleBar = { fg = c.bg, bg = c.accent },
  NeotestAdapterName = { fg = c.accent, bold = true },
  NeotestDir = { fg = c.info },
  NeotestExpandMarker = { fg = c.faint },
  NeotestFailed = { fg = c.error },
  NeotestFile = { fg = c.info },
  NeotestIndent = { fg = c.faint },
  NeotestMarked = { fg = c.warn, bold = true },
  NeotestNamespace = { fg = c.accent },
  NeotestPassed = { fg = c.ok },
  NeotestRunning = { fg = c.warn },
  NeotestSkipped = { fg = c.muted },
  NeotestTarget = { fg = c.error },
  NeotestWatching = { fg = c.warn },
  NeotestWinSelect = { fg = c.accent, bold = true },
}

-- Markview mixes its own heading bars, which come out heavy on light backgrounds
for level = 1, 6 do
  groups['MarkviewPalette' .. level] = { fg = c.accent_alt, bg = c.surface }
end

local notify_levels = { ERROR = c.error, WARN = c.warn, INFO = c.info, DEBUG = c.muted, TRACE = c.hint }
for level, color in pairs(notify_levels) do
  for _, part in ipairs({ 'Border', 'Icon', 'Title' }) do
    groups['Notify' .. level .. part] = { fg = color }
  end
end

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

-- Built-in terminal, colours 0-7 then 8-15
local black, white = c.raised, c.fg
if vim.o.background == 'light' then
  black, white = c.fg, c.raised
end
local ansi = { black, c.error, c.ok, c.warn, c.info, c.accent, c.hint, white }
for i, color in ipairs(ansi) do
  vim.g['terminal_color_' .. (i - 1)] = color
  vim.g['terminal_color_' .. (i + 7)] = color
end
vim.g.terminal_color_8 = c.muted -- bright black is used for dim text
