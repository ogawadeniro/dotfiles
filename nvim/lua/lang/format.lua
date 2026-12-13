vim.pack.add({
    { src = "https://github.com/stevearc/conform.nvim", },
    { src = 'https://github.com/mason-org/mason.nvim' },
    { src = 'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim' },
})

-- ファイルタイプごとにフォーマッタを指定
local formatters_by_ft = {
    -- yaml = { "prettier" },
    -- json = { "prettier" },
    markdown = { "prettier" },
    make = { "mbake" },
    python = { "black", lsp_format = "never" },
    c = { "clang-format" },
    rust = { "rustfmt" },
    bash = { "shfmt" },
    zsh = { "shfmt" },
    sh = { "shfmt" },
    toml = { "taplo" },
}
local exclude_auto_install = { "rustfmt" }

-- インストールするフォーマッタを抽出
-- formatters_by_ft の値は { "black", lsp_format = "never" } のように
-- フォーマッタ以外のオプションを含むことがあるため、配列部分の文字列だけを拾う
local install_formatters = {}
for _, spec in pairs(formatters_by_ft) do
    if type(spec) == "table" then
        for _, formatter in ipairs(spec) do
            if type(formatter) == "string" then
                table.insert(install_formatters, formatter)
            end
        end
    elseif type(spec) == "string" then
        table.insert(install_formatters, spec)
    end
end

install_formatters = vim.list.unique(install_formatters)
-- 自動インストール除外対象のフォーマッタを除外
install_formatters = vim.tbl_filter(function(formatter)
    return not vim.tbl_contains(exclude_auto_install, formatter)
end, install_formatters)

-- フォーマッタ自動インストール設定
require('mason-tool-installer').setup {
    ensure_installed = install_formatters,
    auto_update = false,
    run_on_start = true,
}


-- conform設定
local conform = require("conform")

conform.setup({
    -- ------------------------------------------------------------------------------
    -- ファイルタイプごとにどのフォーマッタを使うかを設定(each lang)
    -- ------------------------------------------------------------------------------
    formatters_by_ft = formatters_by_ft,

    -- ------------------------------------------------------------------------------
    -- フォーマッタの個別設定(each lang)
    -- ------------------------------------------------------------------------------
    formatters = {
        prettier = {},
        mbake = {
            command = "mbake",
            args = { "format", "--stdin" },
        },
        black = {
            prepend_args = { "--line-length", "90" },
        },
        isort = {
            prepend_args = {
                "--profile",
                "black",
            },
        },
    },

    -- ------------------------------------------------------------------------------
    -- 他設定
    -- ------------------------------------------------------------------------------
    -- conform.format() のデフォルト値を変更する場合はここを設定
    -- format_on_save / format_after_save のデフォルト値にも影響する
    default_format_opts = {
        lsp_format = "fallback",
    },
    -- 保存時にフォーマットするかどうか
    format_on_save = {
        lsp_format = "fallback",
        async = false,
        timeout_ms = 1000,
    },
    -- フォーマッタがエラーを吐いた時に通知する
    notify_on_error = true,
    -- 有効なフォーマッタがない時に通知する
    notify_no_formatters = false,
})
