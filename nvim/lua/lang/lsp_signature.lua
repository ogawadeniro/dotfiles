-- LSPのsignature helpをフローティング表示する
vim.pack.add({
    { src = "https://github.com/ray-x/lsp_signature.nvim" }
})

local opts = {
    bind = true,
    handler_opts = {
        border = "rounded",
    },
    hint_prefix = "🕊️ ",
}

require('lsp_signature').setup(opts)

-- Neovim 0.12 では vim.lsp.buf_request の関数 params が動作しないため、
-- signature の位置パラメータをテーブルで返すように上書きする
local helper = require("lsp_signature.helper")
helper.make_position_params = function(extra_params)
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    local encoding = clients[1] and clients[1].offset_encoding or "utf-16"
    local params = vim.lsp.util.make_position_params(0, encoding)
    if extra_params then
        params = vim.tbl_deep_extend("force", params, extra_params)
    end
    return params
end

-- LSPがアタッチされたバッファでsignature helpを有効化する
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        -- 複数クライアントで同じバッファに二重にアタッチしないようにする
        if vim.b[args.buf].lsp_signature_attached then return end
        vim.b[args.buf].lsp_signature_attached = true
        require('lsp_signature').on_attach(opts, args.buf)
    end,
})
