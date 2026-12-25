-- Run `cmd` (a list) in a new terminal buffer.
--
-- Don't use `vim.cmd.terminal` for this: it joins its arguments with spaces and runs the result
-- through 'shell', so an argument like `be terse; no emojis` gets split into words and even into
-- separate shell commands. It also replaces `%` and `#` with file names.
-- `jobstart()` with a list passes every argument to the program as is.
--
-- `mods` are the command modifiers (`opts.smods`): `:tab`, `:vert`, `:botright`, etc. open a new
-- window. Without one the current window is reused, like plain `:terminal` does
local function open_terminal(cmd, mods)
    local new_window = mods.tab >= 0 or mods.split ~= '' or mods.vertical or mods.horizontal
    vim.cmd[new_window and 'new' or 'enew'] { mods = mods }
    vim.fn.jobstart(cmd, { term = true })
end

-- the  command ----------------------------------------------------------------
for _, name in ipairs { 'Ai', 'AI' } do
    vim.api.nvim_create_user_command(
        name,
        function(opts)
            -- Read on every call, so `:let g:ai_cmd = '...'` applies right away
            -- `executable()` does not expand `~` and `$VAR`, so do it here
            local cli_cmd = vim.fs.normalize(vim.g.ai_cmd or 'claude')

            if vim.fn.executable(cli_cmd) == 0 then
                vim.notify(('`%s` is not executable'):format(cli_cmd), vim.log.levels.ERROR)
                return
            end

            -- `g:ai_args` is a list of default arguments, those given to the command come after them
            --
            -- NOTE: `%`, `#`, etc. are expanded only in the latter (see `:h cmdline-special`),
            -- use `\%` and `\#` there for the literal characters
            local cmd = vim.list_extend({ cli_cmd }, vim.g.ai_args or {})
            open_terminal(vim.list_extend(cmd, opts.fargs), opts.smods)
            vim.keymap.set('t', '<Esc>', vim.cmd.stopinsert, { buffer = true })

            -- Claude Code draws on the alternate screen, so the buffer has no scrollback
            -- Let terminal mode forward the wheel to Claude Code
            for _, key in ipairs { '<ScrollWheelUp>', '<ScrollWheelDown>' } do
                vim.keymap.set('n', key, 'i' .. key, { buffer = true })
            end

            vim.cmd.startinsert()
        end,
        {
            nargs = '*',
            complete = 'file', -- also makes nvim expand `%`, `#`, etc. in the arguments
            desc = 'Run `g:ai_cmd` (default: Claude Code) in a terminal window',
        }
    )
end
