local color = require'zehcnas34.color'
local rgb, hsl = color.rgb, color.hsl

-- Clear highlights and set colorscheme name
vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
end
vim.g.colors_name = "zonokai"

local p = color.palette {
    base00    = "#eeeeee",
    base01    = "#c6c6c6",
    base02    = "#023658",
    base03    = "#011827",
    yellow    = "#E2D511",
    orange    = "#FF5C40",
    brown     = "#B26800",
    red       = "#CC1514",
    magenta   = "#E318FF",
    violet    = "#6C71C4",
    blue      = "#3D7599",
    cyan      = "#00FFDA",
    green     = "#A6E22E",
    dark_grey = "#444444",
    lite_grey = "#eeeeee",
}

local function hi(tbl)
    local group = table.remove(tbl, 1)
    assert(group, "`hi` needs a group in position 1")
    vim.api.nvim_set_hl(0, group, tbl)
end

-- ==========================================
-- 1. Standard Editor UI
-- ==========================================
hi { "Normal", fg = p"base00", bg = p"base03", }
hi { "NormalNC", fg = p"base01", bg = p"base03-3", }
hi { "CursorLine", bg = p"base02-6", }
hi { "CursorColumn", bg = p"base02-6", }
hi { "ColorColumn", bg = p"base02-6", }
hi { "CursorLineNr", bg = p"base03-24", fg = p"base00", bold = true, }
hi { "LineNr", fg = p"base00-34", bg = p"base03-24", }
hi { "Folded", fg = p"cyan+24", bg = p"base03-30", }
hi { "FoldColumn", bg = p"base03-30", fg = p"blue-20", }
hi { "SignColumn", bg = p"base03-24", }
hi { "StatusLine", bg = p"base03-30", fg = p"base00", }
hi { "StatusLineNC", bg = p"base03-30", fg = p"base01", }
hi { "TabLine", fg = p"base01", bg = p"base03-24", }
hi { "TabLineFill", fg = p"base00", bg = p"base03-30", }
hi { "TabLineSel", fg = p"base00", bg = p"base02", bold = true, }
hi { "WinSeparator", fg = p"blue-30", }
hi { "VertSplit", fg = p"blue-30", }
hi { "WinBar", bg = p"base02-6", fg = p"base00", }
hi { "WinBarNC", bg = p"base02-6", fg = p"base01", }
hi { "MatchParen", fg = p"base00+3", bg = p"violet-20", bold = true, }
hi { "Visual", fg = p"base03", bg = p"green", }
hi { "VisualNOS", fg = p"base03", bg = p"green-20", }
hi { "Search", fg = p"base00", bg = p"violet-20", }
hi { "IncSearch", fg = p"base00", bg = p"violet", }
hi { "CurSearch", fg = p"base00", bg = p"violet", }
hi { "Pmenu", fg = p"base01", bg = p"base03-3", }
hi { "PmenuSel", fg = p"base02", bg = p"base01", }
hi { "PmenuSbar", bg = p"blue-30", }
hi { "PmenuThumb", bg = p"blue-10", }
hi { "WildMenu", fg = p"base03", bg = p"green", }
hi { "NormalFloat", fg = p"base00", bg = p"base03-3", }
hi { "FloatBorder", fg = p"blue-30", bg = p"base03-3", }
hi { "DiffAdd", fg = p"green+20", bg = p"base02-6", }
hi { "DiffChange", fg = p"orange+20", bg = p"base02-6", }
hi { "DiffDelete", fg = p"red+20", bg = p"base02-6", }
hi { "DiffText", fg = p"base00", bg = p"base02", }
hi { "EndOfBuffer", fg = p"base03-24", }
hi { "Conceal", fg = p"blue-20", }
hi { "NonText", fg = p"base00-34", }
hi { "Whitespace", fg = p"base03-10", }
hi { "SpecialKey", fg = p"base00-34", }
hi { "Directory", fg = p"cyan", }
hi { "Title", fg = p"yellow", bold = true, }
hi { "ErrorMsg", fg = p"red", }
hi { "WarningMsg", fg = p"yellow", }
hi { "MoreMsg", fg = p"green", }
hi { "Question", fg = p"green", }
hi { "SpellBad", undercurl = true, sp = p"red", }
hi { "SpellCap", undercurl = true, sp = p"blue", }
hi { "SpellLocal", undercurl = true, sp = p"cyan", }
hi { "SpellRare", undercurl = true, sp = p"violet", }

-- ==========================================
-- 2. Standard Syntax Highlighting
-- ==========================================
hi { "Comment", fg = p"blue-20", }
hi { "Constant", fg = p"yellow", }
hi { "String", fg = p"magenta", }
hi { "Character", fg = p"magenta", }
hi { "Number", fg = p"violet", }
hi { "Boolean", fg = p"violet", }
hi { "Float", fg = p"violet", }
hi { "Identifier", fg = p"green", }
hi { "Function", fg = p"cyan", bold = true, }
hi { "Statement", fg = p"blue", bold = true, }
hi { "Conditional", fg = p"blue", bold = true, }
hi { "Repeat", fg = p"blue", bold = true, }
hi { "Label", fg = p"blue", }
hi { "Operator", fg = p"yellow", bold = true, }
hi { "Keyword", fg = p"blue", bold = true, }
hi { "Exception", fg = p"blue", bold = true, }
hi { "PreProc", fg = p"blue+20", }
hi { "Include", fg = p"blue+20", }
hi { "Define", fg = p"blue+20", }
hi { "Macro", fg = p"blue+20", }
hi { "PreCondit", fg = p"blue+20", }
hi { "Type", fg = p"orange+34", }
hi { "StorageClass", fg = p"blue", bold = true, }
hi { "Structure", fg = p"blue", bold = true, }
hi { "Typedef", fg = p"blue", bold = true, }
hi { "Special", fg = p"orange", }
hi { "SpecialChar", fg = p"orange", }
hi { "Tag", fg = p"yellow", }
hi { "Delimiter", fg = p"base01", }
hi { "SpecialComment", fg = p"blue-20", }
hi { "Debug", fg = p"orange", }
hi { "Underlined", underline = true, }
hi { "Ignore", fg = p"base03", }
hi { "Error", fg = p"base01", bg = p"red+20", }
hi { "Todo", fg = p"base00+3", bold = true, }

-- ==========================================
-- 3. TreeSitter Highlight Groups
-- ==========================================
hi { "@variable", fg = p"green" }
hi { "@variable.builtin", fg = p"orange" }
hi { "@variable.parameter", fg = p"green" }
hi { "@variable.member", fg = p"green" }
hi { "@field", fg = p"green" }
hi { "@property", fg = p"green" }
hi { "@parameter", fg = p"green" }

hi { "@keyword", link = "Keyword" }
hi { "@keyword.function", link = "Keyword" }
hi { "@keyword.operator", fg = p"yellow", bold = true }
hi { "@keyword.return", link = "Keyword" }
hi { "@exception", link = "Exception" }

hi { "@function", link = "Function" }
hi { "@function.builtin", fg = p"cyan", bold = true }
hi { "@function.macro", fg = p"cyan", bold = true }
hi { "@method", link = "Function" }
hi { "@constructor", fg = p"cyan" }

hi { "@comment", link = "Comment" }
hi { "@punctuation.bracket", fg = p"base01" }
hi { "@punctuation.delimiter", fg = p"base01" }
hi { "@punctuation.special", fg = p"base01" }

hi { "@string", link = "String" }
hi { "@string.escape", fg = p"orange" }
hi { "@string.regex", fg = p"yellow" }

hi { "@constant", link = "Constant" }
hi { "@constant.builtin", fg = p"violet" }
hi { "@type", link = "Type" }
hi { "@type.builtin", fg = p"orange+34" }

hi { "@tag", fg = p"yellow", bold = true }
hi { "@tag.attribute", fg = p"green" }
hi { "@tag.delimiter", fg = p"base01" }

-- ==========================================
-- 4. LSP Semantic Token Highlights
-- ==========================================
hi { "@lsp.type.class", link = "Type" }
hi { "@lsp.type.decorator", link = "Function" }
hi { "@lsp.type.enum", link = "Type" }
hi { "@lsp.type.enumMember", link = "Constant" }
hi { "@lsp.type.function", link = "Function" }
hi { "@lsp.type.interface", link = "Type" }
hi { "@lsp.type.method", link = "Function" }
hi { "@lsp.type.namespace", link = "Identifier" }
hi { "@lsp.type.parameter", fg = p"green" }
hi { "@lsp.type.property", fg = p"green" }
hi { "@lsp.type.struct", link = "Type" }
hi { "@lsp.type.type", link = "Type" }
hi { "@lsp.type.variable", link = "Identifier" }

-- ==========================================
-- 5. Neovim Diagnostics
-- ==========================================
hi { "DiagnosticError", fg = p"red" }
hi { "DiagnosticWarn", fg = p"yellow" }
hi { "DiagnosticInfo", fg = p"cyan" }
hi { "DiagnosticHint", fg = p"green" }
hi { "DiagnosticOk", fg = p"green" }

hi { "DiagnosticUnderlineError", undercurl = true, sp = p"red" }
hi { "DiagnosticUnderlineWarn", undercurl = true, sp = p"yellow" }
hi { "DiagnosticUnderlineInfo", undercurl = true, sp = p"cyan" }
hi { "DiagnosticUnderlineHint", undercurl = true, sp = p"green" }

hi { "DiagnosticVirtualTextError", fg = p"red-10", bg = p"base03" }
hi { "DiagnosticVirtualTextWarn", fg = p"yellow-10", bg = p"base03" }
hi { "DiagnosticVirtualTextInfo", fg = p"cyan-10", bg = p"base03" }
hi { "DiagnosticVirtualTextHint", fg = p"green-10", bg = p"base03" }

-- ==========================================
-- 6. Plugin: Mini.nvim
-- ==========================================

-- MiniStatusline
hi { "MiniStatuslineModeNormal", fg = p"base03", bg = p"blue-30", bold = true }
hi { "MiniStatuslineModeVisual", fg = p"base03", bg = p"violet-30", bold = true }
hi { "MiniStatuslineModeCommand", fg = p"base03", bg = p"cyan-30", bold = true }
hi { "MiniStatuslineModeInsert", fg = p"base03", bg = p"yellow-30", bold = true }
hi { "MiniStatuslineModeOther", fg = p"base03", bg = p"orange-30", bold = true }
hi { "MiniStatuslineFilename", fg = p"base00", bg = p"base02-6" }
hi { "MiniStatuslineDevinfo", fg = p"base01", bg = p"base03-30" }
hi { "MiniStatuslineFileinfo", fg = p"base01", bg = p"base03-30" }
hi { "MiniStatuslineInactive", fg = p"base01", bg = p"base03-30" }

-- MiniPick
hi { "MiniPickNormal", fg = p"base00", bg = p"base03-3" }
hi { "MiniPickBorder", fg = p"blue-30", bg = p"base03-3" }
hi { "MiniPickMatchCurrent", fg = p"cyan", bg = p"base02", bold = true }
hi { "MiniPickMatchMarked", fg = p"base00", bg = p"violet-20" }

-- MiniFiles
hi { "MiniFilesNormal", fg = p"base00", bg = p"base03-3" }
hi { "MiniFilesBorder", fg = p"blue-30", bg = p"base03-3" }
hi { "MiniFilesFile", fg = p"base00" }
hi { "MiniFilesDirectory", fg = p"cyan", bold = true }
hi { "MiniFilesCursorLine", bg = p"base02-6" }
hi { "MiniFilesTitle", fg = p"yellow", bg = p"base03-3", bold = true }
hi { "MiniFilesTitleFocused", fg = p"green", bg = p"base03-3", bold = true }

-- MiniHipatterns
hi { "MiniHipatternsFixme", fg = p"base03", bg = p"red", bold = true }
hi { "MiniHipatternsHack", fg = p"base03", bg = p"orange", bold = true }
hi { "MiniHipatternsTodo", fg = p"base03", bg = p"yellow", bold = true }
hi { "MiniHipatternsNote", fg = p"base03", bg = p"cyan", bold = true }

-- MiniIndentscope
hi { "MiniIndentscopeSymbol", fg = p"blue-20" }

-- MiniTrailspace
hi { "MiniTrailspace", bg = p"red-20" }

-- MiniJump
hi { "MiniJump", fg = p"base03", bg = p"orange", bold = true }

-- ==========================================
-- 7. Plugin: Git (Gitsigns, Neogit, Diffview)
-- ==========================================

-- Gitsigns
hi { "GitSignsAdd", fg = p"green+20", bg = p"base03-24" }
hi { "GitSignsChange", fg = p"orange+20", bg = p"base03-24" }
hi { "GitSignsDelete", fg = p"red+20", bg = p"base03-24" }

-- Neogit
hi { "NeogitDiffAddition", fg = p"green+20", bg = p"base03-3" }
hi { "NeogitDiffDeletion", fg = p"red+20", bg = p"base03-3" }
hi { "NeogitDiffContextHighlight", bg = p"base02-6" }
hi { "NeogitHunkHeader", fg = p"cyan", bg = p"base02-6", bold = true }
hi { "NeogitHunkHeaderHighlight", fg = p"cyan", bg = p"base02", bold = true }

-- Diffview
hi { "DiffviewFileStatusModified", fg = p"orange+20" }
hi { "DiffviewFileStatusAdded", fg = p"green+20" }
hi { "DiffviewFileStatusDeleted", fg = p"red+20" }

-- ==========================================
-- 8. Plugin: Blink.cmp
-- ==========================================
hi { "BlinkCmpMenu", fg = p"base01", bg = p"base03-3" }
hi { "BlinkCmpMenuBorder", fg = p"blue-30", bg = p"base03-3" }
hi { "BlinkCmpLabel", fg = p"base00" }
hi { "BlinkCmpLabelMatch", fg = p"cyan", bold = true }
hi { "BlinkCmpDoc", fg = p"base00", bg = p"base03-3" }
hi { "BlinkCmpDocBorder", fg = p"blue-30", bg = p"base03-3" }
hi { "BlinkCmpScrollBarFg", bg = p"blue-10" }
hi { "BlinkCmpScrollBarBg", bg = p"blue-30" }

-- ==========================================
-- 9. Plugin: Which-Key
-- ==========================================
hi { "WhichKey", fg = p"cyan", bold = true }
hi { "WhichKeySeparator", fg = p"base01" }
hi { "WhichKeyGroup", fg = p"blue", bold = true }
hi { "WhichKeyDesc", fg = p"base00" }
hi { "WhichKeyFloat", bg = p"base03-3" }
hi { "WhichKeyBorder", fg = p"blue-30", bg = p"base03-3" }

-- ==========================================
-- 10. Plugin: Oil.nvim & Nvim-Tree
-- ==========================================
hi { "OilDir", link = "Directory" }
hi { "OilLink", fg = p"cyan", underline = true }
hi { "NvimTreeRootFolder", fg = p"yellow", bold = true }
hi { "NvimTreeFolderIcon", fg = p"blue-10" }
hi { "NvimTreeFolderName", fg = p"cyan", bold = true }
hi { "NvimTreeEmptyFolderName", fg = p"blue-20" }
hi { "NvimTreeOpenedFolderName", fg = p"cyan", bold = true }
hi { "NvimTreeSpecialFile", fg = p"orange", bold = true }

-- ==========================================
-- 11. Legacy Lowercase Aliases for Safety
-- ==========================================
hi { "normal", link = "Normal" }
hi { "comment", link = "Comment" }
-- Standard Monokai used purple for Constant and yellow for String,
-- but the legacy config defined constant = magenta, and statement = blue.
-- We map these lowercases precisely to their legacy values to preserve the exact experience.
hi { "constant", fg = p"magenta" }
hi { "identifier", fg = p"cyan-20" }
hi { "statement", fg = p"blue" }
hi { "preproc", fg = p"blue+20" }
hi { "type", fg = p"orange+34" }
hi { "delimiter", link = "Delimiter" }
hi { "error", link = "Error" }
hi { "todo", link = "Todo" }
hi { "cursearch", link = "CurSearch" }
hi { "search", link = "Search" }
hi { "cursorline", link = "CursorLine" }
hi { "cursorcolumn", link = "CursorColumn" }
hi { "cursorlinenr", link = "CursorLineNr" }
hi { "linenr", link = "LineNr" }
hi { "folded", link = "Folded" }
hi { "signcolumn", link = "SignColumn" }
hi { "foldcolumn", link = "FoldColumn" }
hi { "Added", fg = p"green+20" }
hi { "Changed", fg = p"orange+20" }
hi { "Removed", fg = p"red+20" }
hi { "WinSeparator", fg = p"blue-30" }
