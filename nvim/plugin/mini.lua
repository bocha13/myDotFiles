vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

local bufremove = require("mini.bufremove")
local surround = require("mini.surround")
local indentscope = require("mini.indentscope")
local pairs = require("mini.pairs")
local tabline = require("mini.tabline")
local statusline = require("mini.statusline")

pairs.setup({})
bufremove.setup({})
statusline.setup({
  content = {
    active = function()
      local filename = vim.fn.expand('%:t')
      local location = '%l:%c %p%%'
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
      mode = mode:upper()
      local git = MiniStatusline.section_git({ trunc_width = 40, icon = '' })
      local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75, icon = '' })

      if git ~= '' then
        git = '[' .. git .. ' ]'
      end

      return MiniStatusline.combine_groups({
        { hl = mode_hl,                 strings = { mode } },
        { hl = 'MiniStatuslineDevinfo', strings = { git } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = { filename } },
        '%=',
        { hl = 'MiniStatuslineDevinfo',  strings = { diagnostics } },
        { hl = mode_hl,                  strings = { location } },
      })
    end,

    inactive = function()
      return MiniStatusline.combine_groups({
        { hl = 'MiniStatuslineInactive', strings = { '%f' } },
      })
    end,
  },
  use_icons = false,
})
tabline.setup({
  show_icons = false,
  format = function(buf_id, label)
    local has_errors = #vim.diagnostic.get(buf_id, { severity = vim.diagnostic.severity.ERROR }) > 0
    local suffix = (has_errors) and " ●" or ""
    return " " .. tabline.default_format(buf_id, label) .. suffix .. " "
  end,
  tabpage_section = 'left'
})
surround.setup({
  mappings = {
    add = "gza",
    delete = "gzd",
    find = "gzf",
    find_left = "gzF",
    highlight = "gzh",
    replace = "gzr",
    update_n_lines = "gzn",
  },
})
indentscope.setup({
  symbol = "│",
  options = { try_as_border = true },
})
local base16 = require("mini.base16")
local hi = function(name, opts) vim.api.nvim_set_hl(0, name, opts) end

local palettes = {
  dark = {
    base16 = {
      base00 = "#1d2021", -- bg0 (background)
      base01 = "#191b1c", -- mantle
      base02 = "#282828", -- bg1 (surface0)
      base03 = "#3c3836", -- bg3 (surface1)
      base04 = "#504945", -- bg5 (surface2)
      base05 = "#d5c4a1", -- fg0 (foreground)
      base06 = "#cfb995", -- fg1 (subtext1)
      base07 = "#a89984", -- grey2 (subtext0)
      base08 = "#ea6962", -- red
      base09 = "#e78a4e", -- orange (peach)
      base0A = "#d8a657", -- yellow
      base0B = "#a9b665", -- green
      base0C = "#89b482", -- aqua (teal)
      base0D = "#7daea3", -- blue
      base0E = "#d3869b", -- purple (mauve)
      base0F = "#141617", -- bg_dim (crust)
    },
    p = {
      base     = "#1d2021", -- bg0
      mantle   = "#191b1c",
      crust    = "#141617", -- bg_dim
      surface0 = "#282828", -- bg1
      surface1 = "#3c3836", -- bg3
      surface2 = "#504945", -- bg5
      overlay0 = "#7c6f64", -- grey0
      overlay1 = "#928374", -- grey1
      text     = "#d5c4a1", -- fg0
      subtext1 = "#cfb995", -- fg1
      subtext0 = "#a89984", -- grey2
      red      = "#ea6962",
      peach    = "#e78a4e", -- orange
      yellow   = "#d8a657",
      green    = "#a9b665",
      teal     = "#89b482", -- aqua
      blue     = "#7daea3",
      lavender = "#7c9fad",
      mauve    = "#d3869b", -- purple
    },
    diff = {
      add    = "#32361a", -- bg_diff_green
      delete = "#3c1f1e", -- bg_diff_red
      change = "#0d3138", -- bg_diff_blue
      text   = "#473c29", -- bg_visual_yellow
    },
    conflict = {
      ours   = "#333e34", -- bg_visual_green
      base   = "#473c29", -- bg_visual_yellow
      theirs = "#2e3b3b", -- bg_visual_blue
    },
  },
  light = {
    base16 = {
      base00 = "#f5e4d8", -- bg0 (background)
      base01 = "#f6e7dc", -- mantle (bg2)
      base02 = "#f6e7dc", -- bg1 (surface0)
      base03 = "#b8aba2", -- bg3 (surface1)
      base04 = "#b8aba2", -- bg4 (surface2)
      base05 = "#3a1911", -- fg0 (foreground)
      base06 = "#2c130d", -- fg1 (subtext1)
      base07 = "#7f7974", -- grey2 (subtext0)
      base08 = "#562b00", -- red
      base09 = "#6f4b26", -- orange (peach)
      base0A = "#7b5521", -- yellow
      base0B = "#653e00", -- green
      base0C = "#875c26", -- aqua (teal)
      base0D = "#805f36", -- blue
      base0E = "#563819", -- purple (mauve)
      base0F = "#f6e7dc", -- bg5 (crust)
    },
    p = {
      base     = "#f5e4d8", -- bg0
      mantle   = "#f6e7dc", -- bg2
      crust    = "#f6e7dc", -- bg5
      surface0 = "#f6e7dc", -- bg1
      surface1 = "#b8aba2", -- bg3
      surface2 = "#b8aba2", -- bg4
      overlay0 = "#7b726c", -- grey0
      overlay1 = "#7f7974", -- grey1
      text     = "#3a1911", -- fg0
      subtext1 = "#2c130d", -- fg1
      subtext0 = "#7f7974", -- grey2
      red      = "#562b00",
      peach    = "#6f4b26", -- orange
      yellow   = "#7b5521",
      green    = "#653e00",
      teal     = "#875c26", -- aqua
      blue     = "#805f36",
      lavender = "#a7824b", -- bright_blue
      mauve    = "#563819", -- purple
    },
    diff = {
      add    = "#e4edc8", -- bg_diff_green
      delete = "#f8e4c9", -- bg_diff_red
      change = "#e0e9d3", -- bg_diff_blue
      text   = "#f9eabf", -- bg_visual_yellow
    },
    conflict = {
      ours   = "#dde5c2", -- bg_visual_green
      base   = "#f9eabf", -- bg_visual_yellow
      theirs = "#d9e1cc", -- bg_visual_blue
    },
  },
}

local function apply_theme(variant)
  local theme = palettes[variant] or palettes.dark
  base16.setup({ palette = theme.base16, use_cterm = false })

  local p = theme.p

  -- Diagnostic overrides
  hi("DiagnosticWarn", { fg = p.yellow })
  hi("DiagnosticSignWarn", { fg = p.yellow })
  hi("DiagnosticVirtualTextWarn", { fg = p.yellow })
  hi("DiagnosticUnderlineWarn", { sp = p.yellow, underline = true })

  -- UI overrides
  hi("CmpItemMenu", { fg = p.surface2 })
  hi("CursorLineNr", { fg = p.text, bg = p.surface0 })
  hi("CursorLine", { bg = p.surface0 })
  hi("FloatBorder", { bg = p.overlay0, fg = p.surface2 })
  hi("GitSignsChange", { fg = p.blue })
  hi("GitsignsAdd", { fg = p.teal })
  hi("gitsignsDelete", { fg = p.red })
  hi("LineNrAbove", { fg = p.overlay0 })
  hi("LineNrBelow", { fg = p.overlay0 })
  hi("LineNrNC", { fg = p.overlay0 })
  hi("LspInfoBorder", { link = "FloatBorder" })
  hi("NormalFloat", { bg = p.crust })
  hi("Pmenu", { bg = p.crust, fg = p.text })
  hi("PmenuSel", { bg = p.surface0, fg = p.text })
  hi("TelescopePreviewBorder", { bg = p.crust, fg = p.crust })
  hi("TelescopePreviewNormal", { bg = p.crust })
  hi("TelescopePreviewTitle", { fg = p.surface2, bg = p.crust })
  hi("TelescopePromptBorder", { bg = p.surface0, fg = p.surface0 })
  hi("TelescopePromptCounter", { fg = p.mauve, bold = true })
  hi("TelescopePromptNormal", { bg = p.surface0 })
  hi("TelescopePromptPrefix", { bg = p.surface0 })
  hi("TelescopePromptTitle", { fg = p.text, bg = p.surface0 })
  hi("TelescopeResultsBorder", { bg = p.mantle, fg = p.mantle })
  hi("TelescopeResultsNormal", { bg = p.mantle })
  hi("TelescopeResultsTitle", { fg = p.surface2, bg = p.mantle })
  hi("TelescopeSelection", { bg = p.surface0 })
  hi("WinSeparator", { bg = p.base, fg = p.blue })
  hi("YankHighlight", { bg = p.surface2 })
  hi("FidgetTask", { fg = p.text })
  hi("FidgetTitle", { fg = p.peach })
  hi("FloatTitle", { fg = p.text, bg = p.surface0, bold = true })
  hi("FloatFooter", { fg = p.surface2, bg = p.surface0, italic = true })
  hi("IblIndent", { fg = p.surface0 })
  hi("IblScope", { fg = p.overlay0 })

  -- Syntax overrides
  hi("Boolean", { fg = p.mauve })
  hi("Number", { fg = p.mauve })
  hi("Float", { fg = p.mauve })
  hi("PreProc", { fg = p.mauve })
  hi("PreCondit", { fg = p.mauve })
  hi("Include", { fg = p.mauve })
  hi("Define", { fg = p.mauve })
  hi("Conditional", { fg = p.red })
  hi("Repeat", { fg = p.red })
  hi("Keyword", { fg = p.red })
  hi("Typedef", { fg = p.red })
  hi("Exception", { fg = p.red })
  hi("Statement", { fg = p.red })
  hi("Error", { fg = p.red })
  hi("StorageClass", { fg = p.peach })
  hi("Tag", { fg = p.peach })
  hi("Label", { fg = p.peach })
  hi("Structure", { fg = p.peach })
  hi("Operator", { fg = p.peach })
  hi("Title", { fg = p.peach })
  hi("Special", { fg = p.yellow })
  hi("SpecialChar", { fg = p.yellow })
  hi("Type", { fg = p.yellow, bold = true })
  hi("Function", { fg = p.green, bold = true })
  hi("Delimiter", { fg = p.text })
  hi("Ignore", { fg = p.text })
  hi("Macro", { fg = p.teal })
  hi("Comment", { fg = p.subtext0 })

  -- Treesitter
  hi("TSAnnotation", { fg = p.mauve })
  hi("TSAttribute", { fg = p.mauve })
  hi("TSBoolean", { fg = p.mauve })
  hi("TSCharacter", { fg = p.teal })
  hi("TSCharacterSpecial", { link = "SpecialChar" })
  hi("TSComment", { link = "Comment" })
  hi("TSConditional", { fg = p.red })
  hi("TSConstBuiltin", { fg = p.mauve })
  hi("TSConstMacro", { fg = p.mauve })
  hi("TSConstant", { fg = p.text })
  hi("TSConstructor", { fg = p.green })
  hi("TSDebug", { link = "Debug" })
  hi("TSDefine", { link = "Define" })
  hi("TSEnvironment", { link = "Macro" })
  hi("TSEnvironmentName", { link = "Type" })
  hi("TSError", { link = "Error" })
  hi("TSException", { fg = p.red })
  hi("TSField", { fg = p.blue })
  hi("TSFloat", { fg = p.mauve })
  hi("TSFuncBuiltin", { fg = p.green })
  hi("TSFuncMacro", { fg = p.green })
  hi("TSFunction", { fg = p.green })
  hi("TSFunctionCall", { fg = p.green })
  hi("TSInclude", { fg = p.red })
  hi("TSKeyword", { fg = p.red })
  hi("TSKeywordFunction", { fg = p.red })
  hi("TSKeywordOperator", { fg = p.peach })
  hi("TSKeywordReturn", { fg = p.red })
  hi("TSLabel", { fg = p.peach })
  hi("TSLiteral", { link = "String" })
  hi("TSMath", { fg = p.blue })
  hi("TSMethod", { fg = p.green })
  hi("TSMethodCall", { fg = p.green })
  hi("TSNamespace", { fg = p.yellow })
  hi("TSNone", { fg = p.text })
  hi("TSNumber", { fg = p.mauve })
  hi("TSOperator", { fg = p.peach })
  hi("TSParameter", { fg = p.text })
  hi("TSParameterReference", { fg = p.text })
  hi("TSPreProc", { link = "PreProc" })
  hi("TSProperty", { fg = p.blue })
  hi("TSPunctBracket", { fg = p.text })
  hi("TSPunctDelimiter", { link = "Delimiter" })
  hi("TSPunctSpecial", { fg = p.blue })
  hi("TSRepeat", { fg = p.red })
  hi("TSStorageClass", { fg = p.peach })
  hi("TSStorageClassLifetime", { fg = p.peach })
  hi("TSStrike", { fg = p.text })
  hi("TSString", { fg = p.teal })
  hi("TSStringEscape", { fg = p.green })
  hi("TSStringRegex", { fg = p.green })
  hi("TSStringSpecial", { link = "SpecialChar" })
  hi("TSSymbol", { fg = p.text })
  hi("TSTag", { fg = p.peach })
  hi("TSTagAttribute", { fg = p.green })
  hi("TSTagDelimiter", { fg = p.green })
  hi("TSText", { fg = p.green })
  hi("TSTextReference", { link = "Constant" })
  hi("TSTitle", { link = "Title" })
  hi("TSTodo", { link = "Todo" })
  hi("TSType", { fg = p.yellow, bold = true })
  hi("TSTypeBuiltin", { fg = p.yellow, bold = true })
  hi("TSTypeDefinition", { fg = p.yellow, bold = true })
  hi("TSTypeQualifier", { fg = p.peach, bold = true })
  hi("TSURI", { fg = p.blue })
  hi("TSVariable", { fg = p.text })
  hi("TSVariableBuiltin", { fg = p.mauve })

  -- @-style treesitter captures
  hi("@annotation", { link = "TSAnnotation" })
  hi("@attribute", { link = "TSAttribute" })
  hi("@boolean", { link = "TSBoolean" })
  hi("@character", { link = "TSCharacter" })
  hi("@character.special", { link = "TSCharacterSpecial" })
  hi("@comment", { link = "TSComment" })
  hi("@conceal", { link = "Grey" })
  hi("@conditional", { link = "TSConditional" })
  hi("@constant", { link = "TSConstant" })
  hi("@constant.builtin", { link = "TSConstBuiltin" })
  hi("@constant.macro", { link = "TSConstMacro" })
  hi("@constructor", { link = "TSConstructor" })
  hi("@debug", { link = "TSDebug" })
  hi("@define", { link = "TSDefine" })
  hi("@error", { link = "TSError" })
  hi("@exception", { link = "TSException" })
  hi("@field", { link = "TSField" })
  hi("@float", { link = "TSFloat" })
  hi("@function", { link = "TSFunction" })
  hi("@function.builtin", { link = "TSFuncBuiltin" })
  hi("@function.call", { link = "TSFunctionCall" })
  hi("@function.macro", { link = "TSFuncMacro" })
  hi("@include", { link = "TSInclude" })
  hi("@keyword", { link = "TSKeyword" })
  hi("@keyword.function", { link = "TSKeywordFunction" })
  hi("@keyword.operator", { link = "TSKeywordOperator" })
  hi("@keyword.return", { link = "TSKeywordReturn" })
  hi("@label", { link = "TSLabel" })
  hi("@math", { link = "TSMath" })
  hi("@method", { link = "TSMethod" })
  hi("@method.call", { link = "TSMethodCall" })
  hi("@namespace", { link = "TSNamespace" })
  hi("@none", { link = "TSNone" })
  hi("@number", { link = "TSNumber" })
  hi("@operator", { link = "TSOperator" })
  hi("@parameter", { link = "TSParameter" })
  hi("@parameter.reference", { link = "TSParameterReference" })
  hi("@preproc", { link = "TSPreProc" })
  hi("@property", { link = "TSProperty" })
  hi("@punctuation.bracket", { link = "TSPunctBracket" })
  hi("@punctuation.delimiter", { link = "TSPunctDelimiter" })
  hi("@punctuation.special", { link = "TSPunctSpecial" })
  hi("@repeat", { link = "TSRepeat" })
  hi("@storageclass", { link = "TSStorageClass" })
  hi("@storageclass.lifetime", { link = "TSStorageClassLifetime" })
  hi("@strike", { link = "TSStrike" })
  hi("@string", { link = "TSString" })
  hi("@string.escape", { link = "TSStringEscape" })
  hi("@string.regex", { link = "TSStringRegex" })
  hi("@string.special", { link = "TSStringSpecial" })
  hi("@symbol", { link = "TSSymbol" })
  hi("@tag", { link = "TSTag" })
  hi("@tag.attribute", { link = "TSTagAttribute" })
  hi("@tag.delimiter", { link = "TSTagDelimiter" })
  hi("@text", { link = "TSText" })
  hi("@text.danger", { link = "TSDanger" })
  hi("@text.diff.add", { link = "diffAdded" })
  hi("@text.diff.delete", { link = "diffRemoved" })
  hi("@text.emphasis", { link = "TSEmphasis" })
  hi("@text.environment", { link = "TSEnvironment" })
  hi("@text.environment.name", { link = "TSEnvironmentName" })
  hi("@text.literal", { link = "TSLiteral" })
  hi("@text.math", { link = "TSMath" })
  hi("@text.note", { link = "TSNote" })
  hi("@text.reference", { link = "TSTextReference" })
  hi("@text.strike", { link = "TSStrike" })
  hi("@text.strong", { link = "TSStrong" })
  hi("@text.title", { link = "TSTitle" })
  hi("@text.todo", { link = "TSTodo" })
  hi("@text.todo.checked", { link = "Green" })
  hi("@text.todo.unchecked", { link = "Ignore" })
  hi("@text.underline", { link = "TSUnderline" })
  hi("@text.uri", { link = "TSURI" })
  hi("@text.warning", { link = "TSWarning" })
  hi("@todo", { link = "TSTodo" })
  hi("@type", { link = "TSType" })
  hi("@type.builtin", { link = "TSTypeBuiltin" })
  hi("@type.definition", { link = "TSTypeDefinition" })
  hi("@type.qualifier", { link = "TSTypeQualifier" })
  hi("@uri", { link = "TSURI" })
  hi("@variable", { link = "TSVariable" })
  hi("@variable.builtin", { link = "TSVariableBuiltin" })

  -- LSP semantic tokens
  hi("@lsp.type.class", { link = "TSType" })
  hi("@lsp.type.comment", { link = "TSComment" })
  hi("@lsp.type.decorator", { link = "TSFunction" })
  hi("@lsp.type.enum", { link = "TSType" })
  hi("@lsp.type.enumMember", { link = "TSProperty" })
  hi("@lsp.type.events", { link = "TSLabel" })
  hi("@lsp.type.function", { link = "TSFunction" })
  hi("@lsp.type.interface", { link = "TSType" })
  hi("@lsp.type.keyword", { link = "TSKeyword" })
  hi("@lsp.type.macro", { link = "TSConstMacro" })
  hi("@lsp.type.method", { link = "TSMethod" })
  hi("@lsp.type.modifier", { link = "TSTypeQualifier" })
  hi("@lsp.type.namespace", { link = "TSNamespace" })
  hi("@lsp.type.number", { link = "TSNumber" })
  hi("@lsp.type.operator", { link = "TSOperator" })
  hi("@lsp.type.parameter", { link = "TSParameter" })
  hi("@lsp.type.property", { link = "TSProperty" })
  hi("@lsp.type.regexp", { link = "TSStringRegex" })
  hi("@lsp.type.string", { link = "TSString" })
  hi("@lsp.type.struct", { link = "TSType" })
  hi("@lsp.type.type", { link = "TSType" })
  hi("@lsp.type.typeParameter", { link = "TSTypeDefinition" })
  hi("@lsp.type.variable", { link = "TSVariable" })

  -- Diff highlights
  hi("DiffAdd", { bg = theme.diff.add })
  hi("DiffDelete", { bg = theme.diff.delete })
  hi("DiffChange", { bg = theme.diff.change })
  hi("DiffText", { bg = theme.diff.text })
  -- Git conflict marker highlights (matchadd-based, no plugin needed)
  hi("GitConflictMarkerOurs", { bg = theme.conflict.ours, bold = true })
  hi("GitConflictMarkerBase", { bg = theme.conflict.base, bold = true })
  hi("GitConflictMarkerTheirs", { bg = theme.conflict.theirs, bold = true })

  -- Word reference highlights (cursor on word highlights all occurrences)
  hi("LspReferenceText", { bg = p.surface1 })
  hi("LspReferenceRead", { bg = p.surface1 })
  hi("LspReferenceWrite", { bg = p.surface1 })

  -- Visual selection
  hi("Visual", { bg = p.surface2 })

  -- MiniIndentscope
  hi("MiniIndentscopeSymbol", { fg = p.subtext0 })

  -- MiniTabline
  hi("MiniTablineCurrent", { fg = p.text, bg = p.surface1, bold = true })
  hi("MiniTablineHidden", { fg = p.overlay1, bg = p.crust, bold = true })
  hi("MiniTablineModifiedCurrent", { fg = p.teal, bg = p.surface1, bold = true })
  hi("MiniTablineModifiedHidden", { fg = p.teal, bg = p.crust, bold = true })

  -- MiniStatusline
  hi("MiniStatuslineDevinfo", { fg = p.text })
  hi("MiniStatuslineFilename", { fg = p.text, bg = p.mantle })

  -- Sync lualine theme with the active palette
  if _G.LualineApplyPalette then
    pcall(_G.LualineApplyPalette, p)
  end
end

_G.MiniThemeVariant = "dark"
apply_theme(_G.MiniThemeVariant)
vim.opt.background = _G.MiniThemeVariant

function _G.Toggle_colorscheme()
  _G.MiniThemeVariant = _G.MiniThemeVariant == "dark" and "light" or "dark"
  apply_theme(_G.MiniThemeVariant)
  vim.opt.background = _G.MiniThemeVariant
  print("Colorscheme: " .. _G.MiniThemeVariant)
end

vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    vim.fn.matchadd("GitConflictMarkerOurs", "^<<<<<<< .*$")
    vim.fn.matchadd("GitConflictMarkerBase", "^\\(|\\{7\\}\\|=======\\).*$")
    vim.fn.matchadd("GitConflictMarkerTheirs", "^>>>>>>> .*$")
  end,
})
