vim.cmd.colorscheme("habamax")

local function transparent_background()
    local groups = {
        "Normal",
        "NormalNC",
        "SignColumn",
        "EndOfBuffer",
    }

    for _, group in ipairs(groups) do
        vim.api.nvim_set_hl(0, group, {
            bg = "NONE",
        })
    end
end

transparent_background()

vim.api.nvim_create_autocmd("ColorScheme", {
    callback = transparent_background,
})
