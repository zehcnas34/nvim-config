-- vim: foldmethod=marker
-- Zonokai: port of https://github.com/zehcnas34/zonokai-emacs
--
--   :colorscheme zonokai      blue (dark), the original default
--   :colorscheme zonokai-red  red (light), the RGB complement of blue
--
-- Options (set before loading), mirroring the emacs defcustoms:
--   vim.g.zonokai_string_italic   = false  -- zk-string-italics
--   vim.g.zonokai_distinct_fringe = true   -- zk-distinct-fringe

local rgb = require('zehcnas34.color').rgb

local M = {}

local accents = {
    yellow  = '#E2D511',
    orange  = '#FF5C40',
    brown   = '#B26800',
    red     = '#CC1514',
    magenta = '#E318FF',
    violet  = '#6C71C4',
    blue    = '#3D7599',
    cyan    = '#00FFDA',
    green   = '#A6E22E',
}

--- Build the palette exactly as `create-zonokai-theme` does.
--- Keys keep the emacs names: `blue+10`, `base03:dd`, ...
function M.palette(complement)
    -- (if-complement color fn): complement, then optionally adjust
    local function base(hex, fn)
        local c = rgb(hex)
        if not complement then return c end
        c = c:complement()
        return fn and fn(c) or c
    end
    local function lighten(c, n) return c:shift(n) end
    local function darken(c, n) return c:shift(-n) end

    local c = {
        base03 = base('#011827'),
        base02 = base('#023658'),
        base01 = base('#c6c6c6'),
        base00 = base('#eee'),
    }
    for _, b in ipairs({ 'base03', 'base02', 'base01', 'base00' }) do
        c[b .. ':d'] = darken(c[b], 3)
        c[b .. ':dd'] = darken(c[b .. ':d'], 6)
    end

    for name, hex in pairs(accents) do
        local fn = name == 'red' and function (x) return darken(x, 30) end or nil
        c[name] = base(hex, fn)
        -- the emacs source names these +10/-10 but shifts by 20
        c[name .. '+10'] = lighten(c[name], 20)
        c[name .. '-10'] = darken(c[name], 20)
    end
    c['dark-gray'] = base('#444444')
    c['lite-gray'] = base('#eeeeee')

    -- helpers (GUI branch; termguicolors is always on here)
    -- region: emacs used base03:dd, which clamps to black; a plum tint keeps
    -- syntax readable and stays distinct from the cursor line
    c.region    = c.base03:mix(c.magenta, 0.25)
    c.builtin   = c.orange
    c.comments  = complement and c['blue-10'] or c['blue+10']
    c.strings   = complement and c['green-10'] or c.magenta
    c['mode-line'] = c['base03:dd']
    c.linum     = complement and c['base02:dd'] or c['base01:dd']
    c.highlight = darken(c.base03, 5)
    c['item-highlight'] = darken(c.base03, 2)
    c.ignored   = darken(c.base00, 60)
    c.tab       = lighten(c.base03, 2)
    c.trailing  = darken(c.magenta, 20)

    -- diff backgrounds: tints of the background so syntax stays readable
    -- (magit's green-10 / red-10 backgrounds are kept for Neogit's inline diffs)
    c['diff-add']    = c.base03:mix(c.green, 0.18)
    c['diff-delete'] = c.base03:mix(c.red, 0.22)
    c['diff-change'] = c.base03:mix(c.blue, 0.25)
    c['diff-text']   = c.base03:mix(c.cyan, 0.20)

    local hex = {}
    for k, v in pairs(c) do hex[k] = tostring(v) end
    return setmetatable(hex, {
        __call = function (self, name)
            return assert(rawget(self, name), 'zonokai: unknown color ' .. name)
        end,
    })
end

local function groups(p)
    local fringe_bg = vim.g.zonokai_distinct_fringe == false and p'base03' or p'base03:d'
    local string_italic = vim.g.zonokai_string_italic == true

    return {
        -- {{{ editor: default, fringe, linum, region, hl-line, mode-line, ...
        Normal       = { fg = p'base00', bg = p'base03' },                  -- default
        NormalNC     = { link = 'Normal' },
        Cursor       = { fg = p'base03', bg = p'green' },                   -- cursor
        lCursor      = { link = 'Cursor' },
        TermCursor   = { link = 'Cursor' },
        SignColumn   = { fg = p'base00', bg = fringe_bg },                  -- fringe
        FoldColumn   = { fg = p'comments', bg = fringe_bg },
        LineNr       = { fg = p'linum', bg = fringe_bg },                   -- linum
        LineNrAbove  = { link = 'LineNr' },
        LineNrBelow  = { link = 'LineNr' },
        CursorLineNr = { fg = p'base00', bg = fringe_bg, bold = true },
        CursorLine   = { bg = p'base02' },                                  -- hl-line
        CursorColumn = { bg = p'base02' },
        ColorColumn  = { bg = fringe_bg },                                  -- column-enforce
        Visual       = { bg = p'region' },                                  -- region
        VisualNOS    = { link = 'Visual' },
        QuickFixLine = { bg = p'highlight', bold = true },                  -- highlight
        Folded       = { fg = p'comments', bg = fringe_bg },
        EndOfBuffer  = { fg = p'base03' },
        NonText      = { fg = p'blue-10' },                                 -- shadow
        Conceal      = { fg = p'blue-10' },
        SpecialKey   = { fg = p'red' },                                     -- escape-glyph
        Whitespace   = { fg = p'base02' },                                  -- whitespace-*
        Directory    = { fg = p'cyan' },                                    -- dired-directory
        Title        = { fg = p'yellow', bold = true },
        WinSeparator = { fg = p'base02', bg = p'base03' },

        StatusLine   = { fg = p'base00', bg = p'mode-line' },               -- mode-line
        StatusLineNC = { fg = p'base01', bg = p'base03:d' },                -- mode-line-inactive
        TabLine      = { fg = p'base01', bg = p'base03:d' },
        TabLineFill  = { bg = p'mode-line' },
        TabLineSel   = { fg = p'green', bg = p'base02', bold = true },      -- mode-line-buffer-id
        WinBar       = { fg = p'base00', bg = p'base02' },                  -- header-line
        WinBarNC     = { fg = p'base01', bg = p'base03:d' },

        MatchParen   = { bg = p'base02', bold = true },                     -- match / sp-show-pair
        Search       = { bg = p'base02', fg = p'base00' },                  -- match
        IncSearch    = { fg = p'base03', bg = p'green', bold = true },      -- isearch
        CurSearch    = { link = 'IncSearch' },
        Substitute   = { fg = p'base03', bg = p'red', bold = true },        -- isearch-fail

        Pmenu        = { fg = p'base01:d', bg = p'base03:d' },              -- company-tooltip
        PmenuSel     = { fg = p'base02', bg = p'base01' },                  -- company-tooltip-selection
        PmenuMatch   = { fg = p'cyan-10' },                                 -- company-tooltip-common
        PmenuMatchSel = { fg = p'magenta', bold = true, underline = true }, -- ...-common-selection
        PmenuSbar    = { bg = p'blue-10' },                                 -- company-scrollbar-bg
        PmenuThumb   = { bg = p'blue+10' },                                 -- company-scrollbar-fg
        PmenuKind    = { fg = p'cyan' },
        PmenuExtra   = { fg = p'comments' },
        WildMenu     = { fg = p'base02:d', bg = p'green' },                 -- helm-selection
        NormalFloat  = { fg = p'base00', bg = p'base03:d' },
        FloatBorder  = { fg = p'blue', bg = p'base03:d' },
        FloatTitle   = { fg = p'green', bg = p'base03:d', bold = true },

        MsgArea      = { fg = p'base00' },
        ModeMsg      = { fg = p'green', bold = true },
        MoreMsg      = { fg = p'green' },                                   -- minibuffer-prompt
        Question     = { fg = p'green' },
        ErrorMsg     = { fg = p'red+10', bold = true },
        WarningMsg   = { fg = p'yellow', bold = true },                     -- font-lock-warning

        SpellBad     = { undercurl = true, sp = p'red' },                   -- flyspell-incorrect
        SpellCap     = { undercurl = true, sp = p'yellow' },
        SpellLocal   = { undercurl = true, sp = p'cyan' },
        SpellRare    = { undercurl = true, sp = p'violet' },
        -- }}}

        -- {{{ syntax: font-lock
        Comment      = { fg = p'comments' },                                -- font-lock-comment
        SpecialComment = { link = 'Comment' },
        String       = { fg = p'strings', italic = string_italic },         -- font-lock-string
        Character    = { link = 'String' },
        Constant     = { fg = p'yellow' },                                  -- font-lock-constant
        Number       = { link = 'Constant' },
        Boolean      = { link = 'Constant' },
        Float        = { link = 'Constant' },
        Identifier   = { fg = p'green' },                                   -- font-lock-variable-name
        Function     = { fg = p'cyan', bold = true },                       -- font-lock-function-name
        Statement    = { fg = p'blue', bold = true },                       -- font-lock-keyword
        Conditional  = { link = 'Statement' },
        Repeat       = { link = 'Statement' },
        Label        = { link = 'Statement' },
        Keyword      = { link = 'Statement' },
        Exception    = { link = 'Statement' },
        StorageClass = { link = 'Statement' },
        Structure    = { link = 'Statement' },
        Operator     = { fg = p'yellow', bold = true },                     -- font-lock-negation-char
        PreProc      = { fg = p'blue-10' },                                 -- font-lock-preprocessor
        Include      = { link = 'PreProc' },
        Define       = { link = 'PreProc' },
        Macro        = { link = 'PreProc' },
        PreCondit    = { link = 'PreProc' },
        Type         = { fg = p'cyan' },                                    -- font-lock-type
        Typedef      = { link = 'Type' },
        Special      = { fg = p'builtin', bold = true },                    -- font-lock-builtin
        SpecialChar  = { fg = p'green', bold = true },                      -- regexp-grouping-backslash
        Tag          = { fg = p'yellow', bold = true, underline = true },   -- web-mode-html-tag
        Delimiter    = { fg = p'base01' },
        Debug        = { fg = p'orange' },
        Underlined   = { fg = p'cyan', underline = true },                  -- link
        Ignore       = { fg = p'ignored' },                                 -- dired-ignored
        Error        = { fg = p'red+10', bold = true },
        Todo         = { fg = p'yellow', bold = true },
        Added        = { fg = p'green' },                                   -- git-gutter+-added
        Changed      = { fg = p'base01' },                                  -- git-gutter+-modified
        Removed      = { fg = p'red' },                                     -- git-gutter+-deleted
        -- }}}

        -- {{{ treesitter (emacs 29 treesit faces inherit the font-lock ones)
        ['@variable']           = { link = 'Identifier' },                  -- variable-use
        ['@variable.builtin']   = { link = 'Special' },
        ['@variable.parameter'] = { link = 'Identifier' },
        ['@variable.member']    = { link = 'Identifier' },                  -- property-name
        ['@property']           = { link = 'Identifier' },
        ['@constant.builtin']   = { link = 'Constant' },
        ['@constant.macro']     = { link = 'PreProc' },
        ['@module']             = { link = 'Type' },
        ['@module.builtin']     = { link = 'Special' },
        ['@string.documentation'] = { link = 'String' },                    -- font-lock-doc
        ['@string.escape']      = { link = 'SpecialChar' },
        ['@string.regexp']      = { fg = p'yellow', bold = true },          -- regexp-grouping-construct
        ['@string.special.symbol'] = { link = 'Constant' },                 -- clojure :keywords
        ['@string.special.url'] = { link = 'Underlined' },
        ['@character.special']  = { link = 'SpecialChar' },
        ['@type.builtin']       = { link = 'Type' },
        ['@function.builtin']   = { link = 'Special' },
        ['@function.call']      = { fg = p'cyan' },                         -- js2-function-call
        ['@function.method.call'] = { link = '@function.call' },
        ['@function.macro']     = { link = 'PreProc' },                     -- rust-mode macros
        ['@constructor']        = { link = 'Type' },
        ['@keyword.operator']   = { link = 'Operator' },
        ['@punctuation.bracket'] = { link = 'Delimiter' },
        ['@punctuation.delimiter'] = { link = 'Delimiter' },
        ['@punctuation.special'] = { fg = p'orange', bold = true },         -- enh-ruby-string-delimiter
        ['@comment.documentation'] = { link = 'Comment' },
        ['@comment.error']      = { fg = p'base03', bg = p'red', bold = true },
        ['@comment.warning']    = { fg = p'base03', bg = p'yellow', bold = true },
        ['@comment.todo']       = { fg = p'base03', bg = p'yellow', bold = true },
        ['@comment.note']       = { fg = p'base03', bg = p'cyan', bold = true },
        ['@tag']                = { link = 'Tag' },
        ['@tag.builtin']        = { link = 'Tag' },
        ['@tag.attribute']      = { link = 'Identifier' },
        ['@tag.delimiter']      = { link = 'Delimiter' },
        ['@markup.heading']     = { link = 'Title' },
        ['@markup.link']        = { fg = p'cyan' },                         -- link
        ['@markup.link.url']    = { link = 'Underlined' },
        ['@markup.link.label']  = { fg = p'green' },                        -- link-visited
        ['@markup.raw']         = { link = 'String' },
        ['@markup.strong']      = { bold = true },
        ['@markup.italic']      = { italic = true },
        ['@markup.list']        = { fg = p'orange' },
        ['@markup.quote']       = { link = 'Comment' },
        ['@diff.plus']          = { link = 'Added' },
        ['@diff.minus']         = { link = 'Removed' },
        ['@diff.delta']         = { link = 'Changed' },
        -- }}}

        -- {{{ lsp & diagnostics
        LspReferenceText  = { fg = p'cyan', bg = p'blue' },                 -- idle-highlight
        LspReferenceRead  = { link = 'LspReferenceText' },
        LspReferenceWrite = { link = 'LspReferenceText' },
        LspReferenceTarget = { link = 'LspReferenceText' },
        LspInlayHint      = { fg = p'comments', bg = p'base03:d' },
        LspCodeLens       = { fg = p'comments' },
        LspSignatureActiveParameter = { fg = p'yellow', bold = true, underline = true },
        ['@lsp.type.namespace'] = { link = '@module' },
        ['@lsp.type.parameter'] = { link = '@variable.parameter' },
        ['@lsp.type.property']  = { link = '@property' },
        ['@lsp.type.macro']     = { link = '@function.macro' },

        DiagnosticError = { fg = p'red+10' },
        DiagnosticWarn  = { fg = p'yellow' },
        DiagnosticInfo  = { fg = p'cyan' },
        DiagnosticHint  = { fg = p'green' },
        DiagnosticOk    = { fg = p'green' },                                -- success
        DiagnosticUnderlineError = { undercurl = true, sp = p'red+10' },
        DiagnosticUnderlineWarn  = { undercurl = true, sp = p'yellow' },
        DiagnosticUnderlineInfo  = { undercurl = true, sp = p'cyan' },
        DiagnosticUnderlineHint  = { undercurl = true, sp = p'green' },
        DiagnosticUnnecessary    = { fg = p'ignored' },
        -- }}}

        -- {{{ diff: magit
        DiffAdd    = { bg = p'diff-add' },
        DiffDelete = { fg = p'red-10', bg = p'diff-delete' },               -- filler lines stay dim
        DiffChange = { bg = p'diff-change' },
        DiffText   = { bg = p'diff-text', bold = true },

        NeogitDiffAdd            = { fg = p'green+10', bg = p'diff-add' },  -- magit-diff-add
        NeogitDiffAddHighlight   = { fg = p'green+10', bg = p'green-10' },
        NeogitDiffDelete         = { fg = p'red+10', bg = p'diff-delete' }, -- magit-diff-del
        NeogitDiffDeleteHighlight = { fg = p'red+10', bg = p'red-10' },
        NeogitDiffContextHighlight = { bg = p'item-highlight' },            -- magit-item-highlight
        NeogitHunkHeader         = { fg = p'base00', bg = p'base02' },
        NeogitHunkHeaderHighlight = { fg = p'cyan', bg = p'base02', bold = true },
        NeogitSectionHeader      = { fg = p'green', bold = true },          -- magit-section-title
        NeogitBranch             = { fg = p'magenta' },                     -- magit-branch
        NeogitBranchHead         = { fg = p'magenta', bold = true, underline = true },
        NeogitRemote             = { fg = p'green' },
        NeogitTagName            = { fg = p'base03', bg = p'green' },       -- magit-tag
        NeogitObjectId           = { fg = p'cyan' },                        -- magit-log-sha1
        NeogitCommitViewHeader   = { fg = p'cyan', bold = true },           -- git-commit-branch
        NeogitPopupActionKey     = { fg = p'yellow' },                      -- magit-key-mode-button
        NeogitPopupSwitchKey     = { fg = p'yellow' },
        NeogitPopupOptionKey     = { fg = p'yellow' },
        NeogitPopupSectionTitle  = { fg = p'green' },                       -- magit-key-mode-header

        GitSignsAdd    = { fg = p'green', bg = fringe_bg, bold = true },    -- git-gutter+
        GitSignsChange = { fg = p'base01', bg = fringe_bg, bold = true },
        GitSignsDelete = { fg = p'red', bg = fringe_bg, bold = true },

        DiffviewFilePanelTitle   = { fg = p'green', bold = true },
        DiffviewFileStatusAdded  = { link = 'Added' },
        DiffviewFileStatusModified = { link = 'Changed' },
        DiffviewFileStatusDeleted  = { link = 'Removed' },
        -- }}}

        -- {{{ files: dired / eshell-ls
        OilDir          = { link = 'Directory' },
        OilLink         = { fg = p'cyan+10', bold = true },                 -- dired-symlink
        OilLinkTarget   = { fg = p'cyan+10' },
        OilCreate       = { fg = p'green', bold = true },
        OilDelete       = { fg = p'red-10', bold = true },                  -- dired-flagged
        OilMove         = { fg = p'orange', bold = true },                  -- dired-mark
        OilCopy         = { fg = p'orange+10', bold = true },               -- dired-marked
        OilChange       = { fg = p'yellow', bold = true },
        NvimTreeRootFolder     = { fg = p'magenta' },                       -- dired-header
        NvimTreeFolderName     = { link = 'Directory' },
        NvimTreeOpenedFolderName = { fg = p'cyan', bold = true },
        NvimTreeEmptyFolderName  = { fg = p'comments' },
        NvimTreeFolderIcon     = { fg = p'cyan' },
        NvimTreeSymlink        = { fg = p'cyan+10', bold = true },
        NvimTreeExecFile       = { fg = p'red', bold = true },              -- eshell-ls-executable
        NvimTreeSpecialFile    = { fg = p'yellow', bold = true },           -- eshell-ls-special
        NvimTreeImageFile      = { fg = p'magenta' },
        NvimTreeGitDirty       = { link = 'Changed' },
        NvimTreeGitNew         = { link = 'Added' },
        NvimTreeGitDeleted     = { link = 'Removed' },
        NvimTreeIndentMarker   = { fg = p'base02' },
        -- }}}

        -- {{{ pickers & completion: helm / ido / company
        FzfLuaTitle        = { fg = p'base03', bg = p'blue+10' },           -- helm-source-header
        FzfLuaHeaderText   = { fg = p'base00' },
        FzfLuaHeaderBind   = { fg = p'yellow', underline = true },          -- helm-M-x-key
        FzfLuaCursorLine   = { fg = p'base02:d', bg = p'green' },           -- helm-selection
        FzfLuaSearch       = { fg = p'yellow', bold = true },               -- ido-first-match
        FzfLuaBufFlagCur   = { fg = p'cyan', bold = true },

        BlinkCmpMenu          = { link = 'Pmenu' },
        BlinkCmpMenuBorder    = { fg = p'blue', bg = p'base03:d' },
        BlinkCmpMenuSelection = { link = 'PmenuSel' },
        BlinkCmpLabelMatch    = { link = 'PmenuMatch' },
        BlinkCmpLabelDetail   = { fg = p'comments' },
        BlinkCmpLabelDescription = { fg = p'comments' },
        BlinkCmpKind          = { link = 'PmenuKind' },
        BlinkCmpDoc           = { link = 'NormalFloat' },
        BlinkCmpDocBorder     = { link = 'FloatBorder' },
        BlinkCmpScrollBarThumb = { link = 'PmenuThumb' },
        BlinkCmpScrollBarGutter = { link = 'PmenuSbar' },
        BlinkCmpGhostText     = { fg = p'comments', italic = true },        -- company-preview
        BlinkCmpSignatureHelpActiveParameter = { link = 'LspSignatureActiveParameter' },
        -- }}}

        -- {{{ mini.nvim
        MiniStatuslineModeNormal  = { fg = p'base03', bg = p'blue+10', bold = true },
        MiniStatuslineModeInsert  = { fg = p'base03', bg = p'green', bold = true },
        MiniStatuslineModeVisual  = { fg = p'base03', bg = p'magenta', bold = true },
        MiniStatuslineModeReplace = { fg = p'base03', bg = p'red+10', bold = true },
        MiniStatuslineModeCommand = { fg = p'base03', bg = p'yellow', bold = true },
        MiniStatuslineModeOther   = { fg = p'base03', bg = p'cyan-10', bold = true },
        MiniStatuslineFilename    = { fg = p'green', bg = p'mode-line', bold = true }, -- mode-line-buffer-id
        MiniStatuslineDevinfo     = { fg = p'base00', bg = p'base02' },
        MiniStatuslineFileinfo    = { fg = p'base00', bg = p'base02' },
        MiniStatuslineInactive    = { link = 'StatusLineNC' },

        MiniHipatternsFixme = { fg = p'base03', bg = p'red+10', bold = true },
        MiniHipatternsHack  = { fg = p'base03', bg = p'orange', bold = true },
        MiniHipatternsTodo  = { fg = p'base03', bg = p'yellow', bold = true },
        MiniHipatternsNote  = { fg = p'base03', bg = p'cyan', bold = true },

        MiniIndentscopeSymbol = { fg = p'blue-10' },                        -- highlight-indentation
        MiniTrailspace        = { bg = p'trailing' },                       -- whitespace-trailing
        MiniJump              = { fg = p'cyan', bg = p'base03', bold = true }, -- ace-jump-face-foreground
        MiniJump2dSpot        = { link = 'MiniJump' },
        MiniJump2dDim         = { fg = p'dark-gray' },                      -- ace-jump-face-background
        MiniCursorword        = { link = 'LspReferenceText' },              -- idle-highlight

        MiniClueTitle       = { link = 'FloatTitle' },
        MiniClueBorder      = { link = 'FloatBorder' },
        MiniClueDescGroup   = { fg = p'blue+10', bold = true },             -- custom-group-tag
        MiniClueDescSingle  = { fg = p'base00' },
        MiniClueNextKey     = { fg = p'yellow', bold = true },              -- helm-M-x-key
        MiniClueNextKeyWithPostkeys = { fg = p'orange', bold = true },
        MiniClueSeparator   = { fg = p'comments' },

        MiniNotifyNormal = { link = 'NormalFloat' },
        MiniNotifyBorder = { link = 'FloatBorder' },
        MiniNotifyTitle  = { link = 'FloatTitle' },
        -- }}}
    }
end

local function terminal_colors(p)
    local colors = {
        p'base03', p'red', p'green', p'yellow', p'blue', p'magenta', p'cyan', p'base01',
        p'base02', p'red+10', p'green+10', p'yellow+10', p'blue+10', p'magenta+10', p'cyan+10', p'base00',
    }
    for i, c in ipairs(colors) do vim.g['terminal_color_' .. (i - 1)] = c end
end

--- Load a variant: 'blue' (default) or 'red'.
function M.load(variant)
    local complement = variant == 'red'
    local name = complement and 'zonokai-red' or 'zonokai'

    vim.cmd('hi clear')
    if vim.fn.exists('syntax_on') == 1 then vim.cmd('syntax reset') end
    vim.o.background = complement and 'light' or 'dark'
    vim.g.colors_name = name

    local p = M.palette(complement)
    for group, spec in pairs(groups(p)) do
        vim.api.nvim_set_hl(0, group, spec)
    end
    terminal_colors(p)
    M.colors = p
end

return M
