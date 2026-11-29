-- vim: foldmethod=marker
local M = {}
-- {{{ prelude
local aspect = require('zehcnas34.aspect')
local s = require('zehcnas34.spec')

local function gh(x) return 'https://github.com/' .. x end
local map = vim.keymap.set
-- }}}
-- {{{ config
aspect.describe {
    'config',
    prep = function ()
        -- netrw is replaced by oil / nvim-tree
        vim.g.loaded_netrw = 1
        vim.g.loaded_netrwPlugin = 1
        vim.g.mapleader = ';'
        vim.g.maplocalleader = ','
        vim.opt.showtabline = 2
        vim.opt.expandtab = true
        vim.opt.shiftwidth = 4
        vim.opt.tabstop = 4
        vim.opt.signcolumn = 'yes:1'
        vim.opt.number = true
        vim.opt.title = true
        vim.filetype.add({ extension = { edn = 'edn', mdx = 'markdown.mdx' } })
    end,
    init = function ()
        map('n', '<leader>wh', '<C-w>h', { desc = 'Window left' })
        map('n', '<leader>wj', '<C-w>j', { desc = 'Window down' })
        map('n', '<leader>wk', '<C-w>k', { desc = 'Window up' })
        map('n', '<leader>wl', '<C-w>l', { desc = 'Window right' })
        map('n', '<leader>ws', '<C-w>s', { desc = 'Split horizontal' })
        map('n', '<leader>wv', '<C-w>v', { desc = 'Split vertical' })
    end,
}
-- }}}
-- {{{ themes
s.def('themes/opts', s.keys {
    req = { colorscheme = s.string },
    closed = true,
})

aspect.describe {
    'themes',
    spec = 'themes/opts',
    packages = {
        gh('miikanissi/modus-themes.nvim'),
        gh('morhetz/gruvbox'),
    },
    init = function (opts)
        vim.cmd.colorscheme(opts.colorscheme)
        return opts.colorscheme
    end,
}
-- }}}
-- {{{ ui
aspect.describe {
    'ui',
    packages = {
        gh('nvim-mini/mini.nvim'),
        gh('nvim-tree/nvim-web-devicons'),
        gh('brenoprata10/nvim-highlight-colors'),
        { src = gh('oribarilan/lensline.nvim'), version = 'release/2.x' },
    },
    init = function ()
        require('vim._core.ui2').enable { enable = true }

        require('nvim-highlight-colors').setup({})
        require('lensline').setup()

        require('mini.statusline').setup()
        require('mini.notify').setup()
        require('mini.indentscope').setup()
        require('mini.hipatterns').setup({
            highlighters = {
                fixme = { pattern = 'FIXME', group = 'MiniHipatternsFixme' },
                hack  = { pattern = 'HACK',  group = 'MiniHipatternsHack'  },
                todo  = { pattern = 'TODO',  group = 'MiniHipatternsTodo'  },
                note  = { pattern = 'NOTE',  group = 'MiniHipatternsNote'  },
            }
        })

        local clue = require('mini.clue')
        clue.setup({
            triggers = {
                { mode = 'n', keys = '<Leader>' },
                { mode = 'x', keys = '<Leader>' },
                { mode = 'n', keys = '<LocalLeader>' },
                { mode = 'x', keys = '<LocalLeader>' },
                { mode = 'n', keys = 'g' },
                { mode = 'x', keys = 'g' },
                { mode = 'n', keys = "'" },
                { mode = 'n', keys = '`' },
                { mode = 'n', keys = '"' },
                { mode = 'x', keys = '"' },
                { mode = 'i', keys = '<C-r>' },
                { mode = 'c', keys = '<C-r>' },
                { mode = 'n', keys = '<C-w>' },
                { mode = 'n', keys = 'z' },
                { mode = 'x', keys = 'z' },
            },
            clues = {
                { mode = 'n', keys = '<Leader>g', desc = '+git' },
                { mode = 'n', keys = '<Leader>j', desc = '+jump' },
                { mode = 'n', keys = '<Leader>v', desc = '+vcs/visits' },
                { mode = 'n', keys = '<Leader>vl', desc = '+visit labels' },
                { mode = 'n', keys = '<Leader>w', desc = '+window' },
                clue.gen_clues.builtin_completion(),
                clue.gen_clues.g(),
                clue.gen_clues.marks(),
                clue.gen_clues.registers(),
                clue.gen_clues.windows(),
                clue.gen_clues.z(),
            },
        })
    end,
}
-- }}}
-- {{{ editing
aspect.describe {
    'editing',
    packages = {
        gh('nvim-mini/mini.nvim'),
        gh('tpope/vim-sleuth'),
    },
    init = function ()
        require('mini.pairs').setup()
        require('mini.cmdline').setup()
        require('mini.sessions').setup()
        require('mini.bufremove').setup()
        require('mini.visits').setup()

        vim.api.nvim_create_user_command('ZkDelBuf', function () MiniBufremove.delete() end, {})
        map('n', '<leader>wq', '<cmd>ZkDelBuf<cr>', { desc = 'Delete buffer' })
        map('n', '<leader>vla', function () MiniVisits.add_label() end, { desc = 'Add visit label' })
        map('n', '<leader>vlr', function () MiniVisits.remove_label() end, { desc = 'Remove visit label' })
        map('n', '<leader>vls', function () MiniVisits.select_label() end, { desc = 'Select visit label' })
    end,
}
-- }}}
-- {{{ navigation
aspect.describe {
    'navigation',
    packages = {
        gh('ibhagwan/fzf-lua'),
    },
    init = function ()
        local fzf = require('fzf-lua')
        fzf.setup({
            winopts = {
                split = 'tabnew',
                preview = {
                    layout = 'vertical',
                    vertical = 'up:60%',
                }
            }
        })
        map('n', '<Leader>;', '<cmd>FzfLua resume<cr>', { desc = 'Pick resume' })
        map('n', '<Leader>b', '<cmd>FzfLua buffers<cr>', { desc = 'Pick buffers' })
        map('n', '<Leader>f', '<cmd>FzfLua files<cr>', { desc = 'Pick files' })
        map('n', '<Leader>/', '<cmd>FzfLua grep<cr>', { desc = 'Grep' })
        map('n', '<Leader>G', '<cmd>FzfLua live_grep<cr>', { desc = 'Grep live' })
        map('n', '<Leader>r', '<cmd>FzfLua lsp_references<cr>', { desc = 'LSP references' })
        map('n', '<Leader>a', '<cmd>FzfLua lsp_code_actions<cr>', { desc = 'LSP code actions' })
        return fzf
    end,
}
-- }}}
-- {{{ files
aspect.describe {
    'files',
    packages = {
        gh('stevearc/oil.nvim'),
        gh('nvim-tree/nvim-tree.lua'),
        gh('nvim-tree/nvim-web-devicons'),
    },
    init = function ()
        require('oil').setup()
        require('nvim-tree').setup()
        map('n', '-', '<cmd>Oil<cr>', { desc = 'Open parent directory' })
    end,
}
-- }}}
-- {{{ git
aspect.describe {
    'git',
    packages = {
        gh('nvim-lua/plenary.nvim'),
        gh('lewis6991/gitsigns.nvim'),
        gh('neogitorg/neogit'),
        gh('sindrets/diffview.nvim'),
    },
    init = function ()
        require('gitsigns').setup()
        map('n', '<leader>gb', '<cmd>Gitsigns blame<cr>', { desc = 'Git blame' })
        map('n', '<leader>vs', '<cmd>Neogit<cr>', { desc = 'Git status' })
    end,
}
-- }}}
-- {{{ completion
aspect.describe {
    'completion',
    packages = {
        gh('saghen/blink.lib'),
        gh('saghen/blink.cmp'),
        gh('rafamadriz/friendly-snippets'),
    },
    init = function ()
        local cmp = require('blink.cmp')
        cmp.build():pwait()
        cmp.setup()
        return cmp
    end,
}
-- }}}
-- {{{ treesitter
s.def('treesitter/language', s.and_(s.string, s.pred('parser name', function (v) return v:match('^[%w_]+$') end)))
s.def('treesitter/opts', s.keys {
    req = { languages = s.coll_of('treesitter/language', { min = 1 }) },
    closed = true,
})

aspect.describe {
    'treesitter',
    spec = 'treesitter/opts',
    packages = {
        { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
    },
    init = function (opts)
        local ts = require('nvim-treesitter')
        ts.setup { install_dir = vim.fn.stdpath('data') .. '/site' }
        ts.install(opts.languages)

        -- the `main` branch does not enable highlighting on its own
        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('zehcnas34.treesitter', { clear = true }),
            callback = function (ev) pcall(vim.treesitter.start, ev.buf) end,
        })
    end,
}
-- }}}
-- {{{ lsp
s.def('lsp/server', s.string)
s.def('lsp/opts', s.keys {
    req = { servers = s.coll_of('lsp/server') },
    opt = {
        excluded = s.map_of('lsp/server', s.boolean),
        settings = s.map_of('lsp/server', s.table), -- passed to vim.lsp.config
    },
    closed = true,
})

aspect.describe {
    'lsp',
    spec = 'lsp/opts',
    packages = {
        gh('neovim/nvim-lspconfig'),
    },
    init = function (opts)
        local excluded = opts.excluded or {}
        local servers = vim.tbl_filter(function (name) return not excluded[name] end, opts.servers)
        for name, config in pairs(opts.settings or {}) do
            vim.lsp.config(name, config)
        end
        vim.lsp.enable(servers)
        return servers
    end,
}
-- }}}
-- {{{ clojure
aspect.describe {
    'clojure',
    packages = {
        gh('Olical/conjure'),
    },
    prep = function ()
        vim.g['conjure#filetypes'] = { 'clojure' }
    end,
}
-- }}}
-- {{{ work
-- asak is not installed through vim.pack; it is expected on the runtimepath
-- of the work machine.
aspect.describe {
    'work',
    init = function ()
        local asak = require('asak')
        asak.setup()
        map('n', '<Leader>ml', '<cmd>AsakMockLink<cr>', { desc = 'Create mock link' })
        map('n', '<Leader>jw', '<cmd>AsakWorktrees<cr>', { desc = 'Jump to worktree' })
        return asak
    end,
}
-- }}}
-- {{{ load_system
function M.load_system()
    local profile = vim.env.NVIM_PROFILE or 'personal'
    local work = profile == 'work'

    return aspect.system {
        config = {},
        themes = { colorscheme = 'zonokai' },
        ui = { theme = aspect.ref 'themes' },
        editing = {},
        navigation = {},
        files = {},
        git = {},
        completion = {},
        treesitter = {
            languages = { 'rust', 'clojure', 'lua', 'javascript', 'typescript', 'zig', 'html' },
        },
        lsp = {
            servers = {
                'lua_ls', 'rust_analyzer', 'ts_ls', 'html', 'marksman',
                'nil_ls', 'clojure_lsp',
            },
            settings = {
                -- nil and nixfmt both come from ~/Workspaces/system
                nil_ls = {
                    settings = { ['nil'] = { formatting = { command = { 'nixfmt' } } } },
                },
            },
            -- servers that don't apply on the work machine
            excluded = work and { nil_ls = true } or {},
        },
        clojure = {},
        work = work and {} or false,
    }
end
-- }}}
return M
