-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Visual
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.scrolloff = 5

-- Rustfmt's default style
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.path:append("**")

-- Behavior
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.undofile = true
vim.opt.clipboard = "unnamedplus"
-- Native LSP completion and built-in snippet expansion
vim.opt.completeopt = {
    "menuone",
    "noselect",
    "popup",
}
