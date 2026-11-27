local terminal_buf = nil

local function toggle_terminal()
    -- Terminal already exists
    if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
        local win = vim.fn.bufwinid(terminal_buf)

        -- Visible: hide it
        if win ~= -1 then
            vim.api.nvim_win_close(win, false)
            return
        end

        -- Hidden: show it again
        vim.cmd("botright 60vsplit")
        vim.api.nvim_win_set_buf(0, terminal_buf)
        vim.cmd("startinsert")
        return
    end

    -- Create terminal for the first time
    vim.cmd("botright 60vsplit")
    vim.cmd("terminal")

    terminal_buf = vim.api.nvim_get_current_buf()

    -- Keep terminal alive when its window is closed
    vim.bo[terminal_buf].bufhidden = "hide"

    vim.cmd("startinsert")
end

vim.keymap.set("n", "<leader>t", toggle_terminal, {
    desc = "Toggle terminal",
})

vim.keymap.set("t", "<leader>t", function()
    vim.cmd("stopinsert")

    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_close(win, false)
end, {
    desc = "Hide terminal",
})
