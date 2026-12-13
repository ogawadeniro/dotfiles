vim.pack.add({
    { src = "https://github.com/akinsho/toggleterm.nvim" },
})

-- toggle term
require("toggleterm").setup({
    -- size = function(term)
    --   if term.direction == "vertical" then
    --       return vim.o.columns * 0.4
    --   else
    --       return 15
    --   end
    -- end,
    -- ターミナルを開閉するキーマップ
    open_mapping = [[<c-\>]], -- or { [[<c-\>]], [[<c-¥>]] } if you also use a Japanese keyboard.
    -- ターミナルの開き方
    direction = "float",
    -- フローティングウィンドウのオプション
    -- 数値ではなく関数にしておくと、VimResized 時に toggleterm が再計算して追従する
    float_opts = {
        width = function() return math.floor(vim.o.columns / 2) end,
        col = function() return math.floor(vim.o.columns / 2) end,
        row = function() return 1 end,
        height = function() return vim.o.lines - 2 end,
        title_pos = 'center'
    },

    persist_size = false,
})

vim.api.nvim_create_autocmd({ "TermOpen" }, {
    pattern = { "term://*" },
    callback = function(e)
        local opts = { buffer = e.buf }
        vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
        -- TODO
        -- normalモードで<C-l>でターミナル画面を左に寄せるとかしたい
        -- require("toggleterm").toggle()でトグルできる
        -- exコマンドで開くときしかオプションを渡せないっぽいので、mapに渡すターミナルを開く関数は自作関数でラップする
    end
})

-- リサイズは toggleterm の VimResized ハンドラが float_opts の関数を再評価して追従する
