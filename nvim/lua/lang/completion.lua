-- blink.cmp更新時にビルドする。
-- ビルドされない場合、以下実行して手動でビルドする。
-- cd ~/.local/share/nvim/site/pack/core/opt/blink.cmp && cargo build --release
vim.api.nvim_create_autocmd('PackChanged', { -- pack.addより前じゃないと動かない？
    callback = function(ev)
        if ev.data.spec.name == 'blink.cmp' and (ev.data.kind == 'install' or ev.data.kind == 'update') then
            vim.notify('blink.cmpのビルドを開始します...', vim.log.levels.INFO)
            require('blink.cmp').build():pwait()
            vim.notify('blink.cmpのビルドが完了しました!', vim.log.levels.INFO)
        end
    end,
})

vim.pack.add({
    { src = "https://github.com/rafamadriz/friendly-snippets" },
    {
        src = "https://github.com/L3MON4D3/LuaSnip",
        version = vim.version.range('v2.*'),
        lld = "make install_jsregexp"
    },
    { src = "https://github.com/saghen/blink.lib" },
    { src = "https://github.com/saghen/blink.compat" },
    { src = "https://github.com/saghen/blink.cmp" },
})

-- friendly-snippets読み込み
require("luasnip.loaders.from_vscode").lazy_load()

---@type blink.cmp.Config
local opts = {
    keymap = {
        preset = "none", --補完キーマッププリセット
        -- ['<key>'] = { 'action', 'fallback' } の形式で書く
        ["<CR>"] = { "accept", "fallback" },
        ['<C-n>'] = {
            function(cmp)
                if cmp.is_active() then
                    cmp.select_next()
                end
                cmp.show()
            end,
        },
        ['<C-p>'] = {
            function(cmp)
                if cmp.is_active() then
                    cmp.select_prev()
                end
                cmp.show()
            end,
        },
        ["<Tab>"] = {
            function(cmp)
                if (cmp.snippet_active()) then
                    cmp.snippet_forward()
                end
            end,
            "fallback"
        },
        ["<S-Tab>"] = {
            function(cmp)
                if (cmp.snippet_active()) then
                    cmp.snippet_backward()
                end
            end,
            "fallback"
        }
        -- ['<A-Right>'] = { 'snippet_forward', 'fallback' },
        -- ['<A-Left>'] = { 'snippet_backward', 'fallback' },
        -- ["<C-k>"] = { "scroll_documentation_up", "fallback" },
        -- ["<C-j>"] = { "scroll_documentation_down", "fallback" },
    },
    cmdline = {
        enabled = true,
        completion = {
            menu = { auto_show = true },
            list = { selection = { preselect = false, auto_insert = true } },
        },
        keymap = {
            preset = "super-tab",
            ["<CR>"] = { "accept", "fallback" },
        },
    },
    appearance = {
        nerd_font_variant = "mono",
    },
    completion = {
        documentation = {
            auto_show = true, -- ドキュメントを勝手に開くかどうか
            window = { border = "rounded" },
        },
        ghost_text = { enabled = false },
        menu = { border = "rounded" },
        list = { selection = { preselect = false, auto_insert = true } },
        -- accept = {
        --     auto_brackets = {
        --         enabled = true,
        --     },
        -- },
    },
    signature = { window = { border = "rounded" } },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },

    snippets = { preset = "luasnip" },
    fuzzy = {
        -- versionを指定してないとバイナリが特定できずLuaにfallbackするwarningが表示される
        implementation = "prefer_rust_with_warning",
    },
}
-- local opts_extend = { "sources.default" }


-- 初期化
local cmp = require('blink.cmp')
cmp.setup(opts)
