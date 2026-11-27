-- Show diagnostic under cursor
vim.keymap.set("n", "gl", vim.diagnostic.open_float, {
    desc = "Show diagnostic",
})

-- Navigate between splits
vim.keymap.set("n", "<C-h>", "<C-w>h", {
    desc = "Move to left split",
})

vim.keymap.set("n", "<C-j>", "<C-w>j", {
    desc = "Move to lower split",
})

vim.keymap.set("n", "<C-k>", "<C-w>k", {
    desc = "Move to upper split",
})

vim.keymap.set("n", "<C-l>", "<C-w>l", {
    desc = "Move to right split",
})

-- Same navigation from terminal mode
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]], {
    desc = "Move to left split",
})

vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]], {
    desc = "Move to lower split",
})

vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]], {
    desc = "Move to upper split",
})

vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]], {
    desc = "Move to right split",
})

-- Navigate between buffers
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<CR>", {
    desc = "Next buffer",
})

vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<CR>", {
    desc = "Previous buffer",
})
