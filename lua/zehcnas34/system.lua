local M = {}

local aspect = require('zehcnas34.aspect')

local github = 'https://github.com/'

aspect.describe {
    'config',
    prep = function ()
        -- zehcnas34
        vim.g.loaded_netrw = 1
        vim.g.loaded_netrwPlugin = 1
        vim.g.mapleader = ';'
        vim.g.maplocalleader = ','
        vim.opt.showtabline = 2
        -- conjure overrides
        vim.g['conjure#filetypes'] = {'clojure'}
        vim.opt.expandtab = true
        vim.opt.shiftwidth = 4
        vim.opt.signcolumn = 'yes:1'
        vim.opt.tabstop = 4
        vim.opt.termguicolors = true -- replaced by plugin
        vim.opt.rnu = false
        vim.opt.nu = true
        vim.opt.title = true
    end,
    init = function()
    end

}

aspect.describe {
    'themes',
    packages = {
        github..'miikanissi/modus-themes.nvim'
    },
    init = function ()
        -- vim.cmd[[color modus]]
    end,
}


aspect.describe {
    'navigation',
    packages = {
        github.."ibhagwan/fzf-lua",
        github.."folke/snacks.nvim",
    },
    init = function()
        local fzf = require('fzf-lua').setup({
            winopts = {
                split = 'tabnew',
                preview = {
                    layout = 'vertical',
                    vertical  = "up:60%",
                }
            }
        })
        vim.keymap.set(
            {'n'},
            '<Leader>;', '<cmd>FzfLua resume<cr>', {desc = "Pick resume"})
        vim.keymap.set({'n'}, '<Leader>b', '<cmd>FzfLua buffers<cr>', {desc = "Pick buffers"})
        vim.keymap.set({'n'}, '<Leader>f', '<cmd>FzfLua files<cr>', {desc = "Pick files"})
        vim.keymap.set({'n'}, '<Leader>/', '<cmd>FzfLua grep<cr>', {desc = "Grep"})
        vim.keymap.set({'n'}, '<Leader>G', '<cmd>FzfLua live_grep<cr>', {desc = "Grep Live"})
        vim.keymap.set({'n'}, '<Leader>r', '<cmd>FzfLua lsp_references<cr>', {desc = "Grep Live"})
        vim.keymap.set({'n'}, '<Leader>a', '<cmd>FzfLua lsp_code_actions<cr>', {desc = "Grep Live"})

        local snacks = require('snacks').setup()

        return {
            fzf = fzf,
            snacks = snacks,
        }
    end
}


function M.load_system()
    aspect.system {
        themes = {},
        config = {
            theme = aspect.ref "themes"
        },
        navigation = {},
    }
end

return M
