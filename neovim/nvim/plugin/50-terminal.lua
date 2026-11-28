-- opens current buffer as a terminal buffer
-- useful for log files that contain ANSI terminal sequences
-- see `:h nvim_open_term` for more info
vim.api.nvim_create_user_command(
    'TermHl',
    function() vim.api.nvim_open_term(0, {}) end,
    { desc = 'Highlights ANSI termcodes in curbuf' }
)

-- Go to the command mode and then return back to the terminal
vim.keymap.set('t', [[<C-\>:]], [[<C-\><C-o>:]])
vim.keymap.set('t', [[<C-\>;]], [[<C-\><C-o>:]])
