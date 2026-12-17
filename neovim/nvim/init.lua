require 'vim._core.ui2'.enable()

-- NB: `vim.o` and `vim.opt` are NOT the same thing
local o = vim.o

-- numbers on the left
o.number = true

-- show N lines above/below the cursor
o.scrolloff = 5

-- long lines will be wrapped onto the next line
o.linebreak = true

-- search
o.showmatch = true

-- add russian layout. use <C-6> to switch between layouts
o.keymap = 'russian-jcukenwin'

-- set default layout to english
-- NB: when `keymap` is set, `iminsert` and `imsearch` are fucked up, so we need to apply them afer the `keymap`
o.iminsert = 0
o.imsearch = 0

-- do not fold file by default
o.foldenable = false

-- show trailing whitespaces and tab characters
o.list = true

-- show `:%s` substitution results in all buffer
o.inccommand = 'split'

-- enable project-specific configs. these are safe, see `:h trust`
o.exrc = true

-- unloads the buffer when its last window is closed
--
-- pros:
-- * detaches lsp servers from the buffer (but not from the neovim)
-- * frees memory occupied by the buffer
--
-- cons:
-- * undo history is lost
--
-- mixed:
-- * does not allow to go to a definition in the last window whose buffer is modified
o.hidden = false

-- fuzzy search is awesome. menuone allows to see the docs for the only option available
vim.opt.completeopt:append('menuone,fuzzy')

-- angle brackets matching behaviour
vim.opt.matchpairs:append('<:>')

-- fuzzy finder (use with `:find`)
vim.opt.path:append('**')


-- schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function()
    o.clipboard = 'unnamedplus'
end)

-- for some reason 'en_US' is not present on all systems (e.g. on raspberry pi), don't error out on that
pcall(vim.cmd.language, 'en_US')

-- clear search results
vim.api.nvim_create_user_command('CS', 'let @/ = ""', {})

-- external tools
vim.api.nvim_create_user_command(
    'JqReformatCurBuf',
    function()
        assert(vim.fn.executable 'jq' == 1)
        vim.cmd('%!jq .')
    end,
    {}
)

-- netrw config
--[[
TODO: uncomment whenever https://github.com/neovim/neovim/issues/23650 is fixed
vim.g.netrw_banner = 0                   -- hide help banner on the top (can be shown with `I`)
vim.g.netrw_list_hide = [[^\./$,^\../$]] -- hide `.` from directory list
--]]
vim.g.netrw_sort_sequence = '[\\/]$'     -- dirs are shown on the top

-- leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
