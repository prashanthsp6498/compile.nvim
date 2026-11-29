local function completion(arglead, cmdline, cursorpos)
    local before = cmdline:sub(1, cursorpos)
    local parts = vim.split(before, "%s+")
    local argn = #parts - 1

    if argn == 1 then
        local history = require("compile").get_history()
        if #history > 0 then
            if arglead == "" then
                return history
            else
                local matched_history = vim.fn.matchfuzzy(history, arglead)
                if #matched_history > 0 then
                    return matched_history
                else
                    return vim.fn.getcompletion(arglead, "shellcmd")
                end
            end
        else
            return vim.fn.getcompletion(arglead, "shellcmd")
        end
    else
        return vim.fn.getcompletion(arglead, "file")
    end
end

local function get_compile()
    return require("compile")
end

vim.api.nvim_create_user_command("Compile", function(opts)
    get_compile().run(opts.args)
end, {
    force = true,
    nargs = "*",
    complete = completion,
    desc = "Run a shell command and show the output in a compile window",
})

vim.api.nvim_create_user_command("CompileReload", function()
    get_compile().reload()
end, {
    force = true,
    desc = "Reload compile.nvim and reset its runtime state",
})

vim.api.nvim_create_autocmd({ 'CmdlineChanged', 'CmdlineLeave' }, {
    pattern = ":",
    callback = function(ev)
        local line = vim.fn.getcmdline()

        if ev.event == 'CmdlineChanged' and vim.startswith(line, "Compile ") then
            local history = require("compile").get_history()
            if #history ~= 0 then
                vim.opt.wildmode = 'noselect:lastused,full'
                vim.fn.wildtrigger()
            end
        end

        if ev.event == 'CmdlineLeave' then
            vim.o.wildmode = 'full'
        end
    end,
})

vim.keymap.set("n", "<M-x>", ":Compile ")
vim.keymap.set("n", "g>", function() get_compile().openLast() end)
