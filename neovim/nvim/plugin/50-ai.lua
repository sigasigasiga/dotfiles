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

            -- `:terminal` honors modifiers itself (`:tab Ai`, `:vert Ai`, `:botright Ai`, ...).
            -- Without one it reuses the current window, like plain `:terminal`.
            -- `g:ai_args` is a list of default arguments, those given to the command come after them
            --
            -- NOTE: `:terminal` expands `%`, `#`, etc. in both (see `:h cmdline-special`),
            -- use `\%` and `\#` for the literal characters
            local args = vim.list_extend({ cli_cmd }, vim.g.ai_args or {})
            vim.cmd.terminal { args = vim.list_extend(args, opts.fargs), mods = opts.smods }
            vim.keymap.set('t', '<Esc>', vim.cmd.stopinsert, { buffer = true })

            -- Claude Code draws on the alternate screen, so the buffer has no scrollback
            -- Let terminal mode forward the wheel to Claude Code
            for _, key in ipairs { '<ScrollWheelUp>', '<ScrollWheelDown>' } do
                vim.keymap.set('n', key, 'i' .. key, { buffer = true })
            end

            vim.cmd.startinsert()
        end,
        { nargs = '*', desc = 'Run `g:ai_cmd` (default: Claude Code) in a terminal window' }
    )
end
