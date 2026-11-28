-- zehcnas34

local system = require'zehcnas34.system'
system.load_system()

require('vim._core.ui2').enable {
    enable = true
}

-- plugin installation

do
    local function gh(x) return 'https://github.com/' .. x end

    vim.pack.add {
        gh("brenoprata10/nvim-highlight-colors"),
        gh("ibhagwan/fzf-lua"),
        gh("lewis6991/gitsigns.nvim"),
        gh("neogitorg/neogit"),
        gh("neovim/nvim-lspconfig"),
        gh("nvim-lua/plenary.nvim"),
        gh("nvim-telescope/telescope-fzf-native.nvim"),
        gh("nvim-mini/mini.nvim"),
        gh("nvim-tree/nvim-tree.lua"),
        gh("nvim-telescope/telescope.nvim"),
        gh("nvim-tree/nvim-web-devicons"),
        gh("rafamadriz/friendly-snippets"),
        gh("saghen/blink.lib"),
        gh("saghen/blink.cmp"),
        gh("sindrets/diffview.nvim"),
        gh("stevearc/oil.nvim"),
        gh("tpope/vim-sleuth"),
        gh("Olical/conjure"),
        -- gh("folke/snacks.nvim"),
        gh('morhetz/gruvbox'),
        gh('miikanissi/modus-themes.nvim'),
        {src=gh("oribarilan/lensline.nvim"),version="release/2.x"},
        {src=gh("nvim-treesitter/nvim-treesitter"),version="main"},
    }
end

local function setup(label, f)
    local success, result = pcall(f)
    if not success then
        print("could not setup " .. label)
        print(result)
    end
end

setup('asak', function ()
    local asak = require('asak')
    asak.setup()
    vim.keymap.set({'n'}, '<Leader>ml', '<cmd>AsakMockLink<cr>', {desc = "Create Mock Link"})
    vim.keymap.set({'n'}, '<Leader>wj', '<cmd>AsakWorktrees<cr>', {desc = "Jump To Worktree"})
end)



setup('blink', function()
    local cmp = require('blink.cmp')
    cmp.build():pwait()
    cmp.setup()
end)

setup('nvim-treesitter', function ()
    local tree_sitter = require('nvim-treesitter')
    tree_sitter.setup {
        install_dir = vim.fn.stdpath('data') .. '/site'
    }
    tree_sitter.install {
        'rust', 'clojure', 'lua', 'javascript', 'typescript', 'zig', 'html'
    }
end)

require('fzf-lua').setup({
    winopts = {
        split = 'tabnew',
        preview = {
            layout = 'vertical',
            vertical  = "up:60%",      -- up|down:size
            -- horizontal = 'right:20%',
        }
    }
})

require('mini.pick').setup()

require('mini.hipatterns').setup({
    highlighters = {
        fixme = { pattern = 'FIXME', group = 'MiniHipatternsFixme' },
        hack  = { pattern = 'HACK',  group = 'MiniHipatternsHack'  },
        todo  = { pattern = 'TODO',  group = 'MiniHipatternsTodo'  },
        note  = { pattern = 'NOTE',  group = 'MiniHipatternsNote'  },
    }
})

require('mini.cmdline').setup()

require('mini.pairs').setup()

require('mini.statusline').setup()

require('mini.sessions').setup()

require('oil').setup()

require("nvim-tree").setup()

require('gitsigns').setup()

-- require('lensline').setup()

require('mini.clue').setup()

require('mini.bufremove').setup()

require('mini.indentscope').setup()

require('mini.visits').setup()

require('mini.notify').setup()

-- keymaps
vim.keymap.set({'n'}, '<Leader>jw', '<cmd>AsakWorktrees<cr>', {desc = "Asak Worktrees"})
vim.keymap.set({'n'}, '<leader>gb', '<cmd>Gitsigns blame<cr>', {desc = "Git status"})
vim.keymap.set({'n'}, '<leader>vs', '<cmd>Neogit<cr>', {desc = "Git status"})
vim.keymap.set({'n'}, '-', '<cmd>Oil<cr>', {desc = "Grep Live"})
vim.keymap.set({'n'}, '<leader>wh', '<C-w>h')
vim.keymap.set({'n'}, '<leader>wj', '<C-w>j')
vim.keymap.set({'n'}, '<leader>wk', '<C-w>k')
vim.keymap.set({'n'}, '<leader>wl', '<C-w>l')
vim.keymap.set({'n'}, '<leader>ws', '<C-w>s')
vim.keymap.set({'n'}, '<leader>wv', '<C-w>v')

vim.keymap.set({'n'}, '<leader>wq', '<cmd>ZkDelBuf<cr>')
vim.keymap.set({'n'}, '<leader>vla', function ()
    MiniVisits.add_label()
end)
vim.keymap.set({'n'}, '<leader>vlr', function ()
    MiniVisits.remove_label()
end)
vim.keymap.set({'n'}, '<leader>vls', function ()
    MiniVisits.select_label()
end)

vim.keymap.set({'n'}, '<leader>lr', '<cmd>FzfLua lsp_references<cr>')

vim.api.nvim_create_user_command('ZkDelBuf', function ()
    MiniBufremove.delete()
end, {})

-- lsp
local profile = vim.env.NVIM_PROFILE or 'personal'

local servers = {
    'lua_ls',
    'rust_analyzer',
    'ts_ls',
    'html',
    'marksman',
    'nixd',
    'nil_ls',
    'clojure_lsp',
}

-- servers that don't apply on the work machine
local work_excluded = { nil_ls = true, nixd = true }

vim.lsp.enable(vim.tbl_filter(function(name)
    return profile ~= 'work' or not work_excluded[name]
end, servers))

vim.filetype.add({ extension = { edn = 'edn', mdx = 'markdown.mdx' } })

-- extensions

require('zehcnas34.pickers')

vim.cmd[[color modus]]
