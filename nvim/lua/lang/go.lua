-- 保存時に organizeImports とフォーマットを実行
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.go",
    callback = function(args)
        local params = vim.lsp.util.make_range_params(0, "utf-8")
        params.context = { only = { "source.organizeImports" } }

        -- 同期的に organizeImports をリクエスト
        local result = vim.lsp.buf_request_sync(args.buf, "textDocument/codeAction", params, 1000)
        for cid, res in pairs(result or {}) do
            for _, r in pairs(res.result or {}) do
                if r.edit then
                    local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or "utf-16"
                    vim.lsp.util.apply_workspace_edit(r.edit, enc)
                end
            end
        end

        -- -- 続けて gofumpt によるフォーマットを実行
        -- vim.lsp.buf.format({ bufnr = args.buf, async = false })
    end,
})
