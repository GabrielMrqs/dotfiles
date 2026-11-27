vim.diagnostic.config({
    severity_sort = true,
    update_in_insert = false,
    virtual_text = {
        spacing = 2,
        source = "if_many",
    },
    float = {
        border = "rounded",
        source = "if_many",
    },
})

local lsp_group = vim.api.nvim_create_augroup("lsp_config", {
    clear = true,
})

local format_group = vim.api.nvim_create_augroup("rust_format", {
    clear = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = lsp_group,
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)

        if not client or vim.bo[event.buf].filetype ~= "rust" then
            return
        end

        if client:supports_method("textDocument/inlayHint", event.buf) then
            vim.lsp.inlay_hint.enable(true, {
                bufnr = event.buf,
            })
        end

        local opts = {
            buffer = event.buf,
            silent = true,
        }

        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)

        local hover = vim.lsp.buf.hover
        local code_action = vim.lsp.buf.code_action

        if client.name == "rust-analyzer" then
            hover = function()
                vim.cmd.RustLsp({ "hover", "actions" })
            end

            code_action = function()
                vim.cmd.RustLsp("codeAction")
            end

            vim.keymap.set("n", "<leader>rr", function()
                vim.cmd.RustLsp("runnables")
            end, opts)

            vim.keymap.set("n", "<leader>rt", function()
                vim.cmd.RustLsp("testables")
            end, opts)

            vim.keymap.set("n", "<leader>rm", function()
                vim.cmd.RustLsp("expandMacro")
            end, opts)

            vim.keymap.set("n", "<leader>re", function()
                vim.cmd.RustLsp("explainError")
            end, opts)

            vim.keymap.set("n", "<leader>rc", function()
                vim.cmd.RustLsp("openCargo")
            end, opts)
        end

        vim.keymap.set("n", "K", hover, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "<leader>ca", code_action, opts)

        if client:supports_method("textDocument/formatting", event.buf) then
            vim.keymap.set("n", "<leader>f", function()
                vim.lsp.buf.format({
                    bufnr = event.buf,
                    id = client.id,
                    async = true,
                })
            end, opts)

            if not client:supports_method(
                "textDocument/willSaveWaitUntil",
                event.buf
            ) then
                vim.api.nvim_clear_autocmds({
                    group = format_group,
                    buffer = event.buf,
                })

                vim.api.nvim_create_autocmd("BufWritePre", {
                    group = format_group,
                    buffer = event.buf,
                    callback = function()
                        vim.lsp.buf.format({
                            bufnr = event.buf,
                            id = client.id,
                            timeout_ms = 1000,
                        })
                    end,
                })
            end
        end

    end,
})

vim.api.nvim_create_autocmd("LspDetach", {
    group = lsp_group,
    callback = function(event)
        vim.api.nvim_clear_autocmds({
            group = format_group,
            buffer = event.buf,
        })
    end,
})
