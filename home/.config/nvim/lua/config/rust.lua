vim.pack.add({
    {
        src = "https://github.com/saghen/blink.cmp",
        version = vim.version.range("1.*"),
    },

    {
        src = "https://github.com/mrcjkb/rustaceanvim",
        version = vim.version.range("^9"),
    },

    {
        src = "https://github.com/nvim-treesitter/nvim-treesitter",
    },
})

require("blink.cmp").setup({
    keymap = {
        preset = "super-tab",
    },

    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 250,
        },

        -- Browsing suggestions must not modify the buffer. Confirm with Tab.
        list = {
            selection = {
                preselect = true,
                auto_insert = false,
            },
        },
    },

    -- Rust LSP completion is the only completion source we need here.
    sources = {
        default = { "lsp" },
    },

    fuzzy = {
        implementation = "prefer_rust_with_warning",
    },
})

vim.g.rustaceanvim = function()
    return {
        server = {
            capabilities = require("blink.cmp").get_lsp_capabilities(),
            default_settings = {
                ["rust-analyzer"] = {
                    inlayHints = {
                        bindingModeHints = {
                            enable = true,
                        },
                    },
                },
            },
        },
    }
end

local treesitter = require("nvim-treesitter")

-- Install only the Rust parser when the required Tree-sitter CLI is available.
if vim.fn.executable("tree-sitter") == 1
    and not vim.list_contains(treesitter.get_installed(), "rust")
then
    treesitter.install({ "rust" })
end

local rust_group = vim.api.nvim_create_augroup("rust_config", {
    clear = true,
})

vim.api.nvim_create_autocmd("FileType", {
    group = rust_group,
    pattern = "rust",
    callback = function(event)
        local ok = pcall(vim.treesitter.start, event.buf, "rust")

        if not ok then
            vim.notify_once(
                "Rust Tree-sitter parser is not installed; install tree-sitter-cli and run :TSInstall rust.",
                vim.log.levels.WARN
            )
        end
    end,
})
