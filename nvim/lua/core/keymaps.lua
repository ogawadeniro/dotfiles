-- ==============================================================================
-- leaderkey
-- ==============================================================================
vim.g.mapleader = " "


-- ==============================================================================
-- 便利系
-- ==============================================================================
-- ファイル保存
vim.keymap.set("n", "<C-s>", "<CMD>w<CR>", { noremap = true })

-- ブラウザを開く
-- URLに使えるASCII文字（RFC 3986）。日本語などの非ASCIIは対象外
local URL_CHARS = {}
for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~:/?#[]@!$&'()*+,;=%"):gmatch(".") do
    URL_CHARS[c] = true
end

-- 1行からURL候補をすべて抽出する
local function scan_urls(text)
    local urls = {}
    local lower = text:lower()
    local init = 1
    while true do
        local s, e = lower:find("https?://", init)
        if not s then break end

        -- 括弧の対応を数えながらURLの終端を探す
        local depth_paren, depth_bracket = 0, 0
        local i = e + 1
        local stop = e
        while i <= #text do
            local c = text:sub(i, i)
            if c == "(" then
                depth_paren = depth_paren + 1
            elseif c == ")" then
                -- 対応する開き括弧がない閉じ括弧はURLの外
                if depth_paren == 0 then break end
                depth_paren = depth_paren - 1
            elseif c == "[" then
                depth_bracket = depth_bracket + 1
            elseif c == "]" then
                if depth_bracket == 0 then break end
                depth_bracket = depth_bracket - 1
            elseif not URL_CHARS[c] then
                break -- URLに使えない文字で終端
            end
            stop = i
            i = i + 1
        end

        -- 末尾の句読点とMarkdown装飾を落とす
        local url = text:sub(s, stop):gsub("[%.,;:!%?'\"%*~]+$", "")
        -- スキームの後にホストがあるものだけ採用
        if url:match("^%a+://[^/?#]+") then
            urls[#urls + 1] = url
        end

        -- 停止位置の次から次のURLを探す（入れ子リンクの2個目も拾える）
        init = math.max(i, s + 1)
    end
    return urls
end

-- 重複したURLを除去する
local function dedupe(urls)
    local seen, result = {}, {}
    for _, url in ipairs(urls) do
        if not seen[url] then
            seen[url] = true
            result[#result + 1] = url
        end
    end
    return result
end

-- 既定ブラウザでURLを開く
local function open_url(url)
    -- OSごとの起動方法は vim.ui.open が解決してくれる
    -- (Linux: xdg-open / macOS: open / WSL: wslview)
    local obj, err = vim.ui.open(url)
    -- 起動コマンドが見つからない環境では obj が nil、err に理由が入る
    if not obj then
        vim.notify("ブラウザで開けなかったよ: " .. (err or "起動コマンドが見つからないよ"), vim.log.levels.ERROR)
        return
    end
    vim.notify("既定のブラウザで" .. url .. "を開いたよ")
end

-- カーソル行のURLを開く。複数あれば選ばせる
local function open_browser()
    local urls = dedupe(scan_urls(vim.api.nvim_get_current_line()))
    if #urls == 0 then
        vim.notify("urlが見つからなかったよ", vim.log.levels.WARN)
        return
    end
    if #urls == 1 then
        open_url(urls[1])
        return
    end
    vim.ui.select(urls, {
        prompt = "開くURLを選んでね",
        format_item = function(url) return url end,
    }, function(choice)
        if choice then open_url(choice) end
    end)
end
vim.keymap.set("n", "<leader>B", open_browser, { desc = "ブラウザでカーソル行のリンクを開く" })

-- ==============================================================================
-- ウィンドウ操作系
-- ==============================================================================
-- C-w + 矢印キーでリサイズモードに入る。連打で繰り返しリサイズ可能
vim.g._resize_mode = false
local resize_timer = nil

local function enter_resize_mode()
    vim.g._resize_mode = true
    if resize_timer then pcall(resize_timer.close, resize_timer) end
    resize_timer = vim.defer_fn(function() vim.g._resize_mode = false end, 1500)
end

vim.keymap.set("n", "<C-w><Right>", function()
    enter_resize_mode()
    vim.cmd("vertical resize +1")
end, { desc = "ウィンドウ幅を広げる（連打可）" })
vim.keymap.set("n", "<C-w><Left>", function()
    enter_resize_mode()
    vim.cmd("vertical resize -1")
end, { desc = "ウィンドウ幅を狭める（連打可）" })
vim.keymap.set("n", "<C-w><Up>", function()
    enter_resize_mode()
    vim.cmd("resize +1")
end, { desc = "ウィンドウ高さを広げる（連打可）" })
vim.keymap.set("n", "<C-w><Down>", function()
    enter_resize_mode()
    vim.cmd("resize -1")
end, { desc = "ウィンドウ高さを狭める（連打可）" })

-- リサイズモード中は矢印キー単体でリサイズを繰り返す
local key_move = {
    Right = { resize = "vertical resize +1", desc = "幅を広げる" },
    Left  = { resize = "vertical resize -1", desc = "幅を狭める" },
    Up    = { resize = "resize +1", desc = "高さを広げる" },
    Down  = { resize = "resize -1", desc = "高さを狭める" },
}
for name, opt in pairs(key_move) do
    local feedkey = vim.api.nvim_replace_termcodes("<" .. name .. ">", true, false, true)
    vim.keymap.set("n", "<" .. name .. ">", function()
        if vim.g._resize_mode then
            enter_resize_mode()
            vim.cmd(opt.resize)
        else
            vim.api.nvim_feedkeys(feedkey, "n", false)
        end
    end, { desc = "カーソル移動 / リサイズモード時は" .. opt.desc })
end

-- Esc でリサイズモード解除
vim.keymap.set("n", "<Esc>", function()
    if vim.g._resize_mode then
        vim.g._resize_mode = false
        if resize_timer then pcall(resize_timer.close, resize_timer) end
    end
    vim.cmd("nohl")
end, { desc = "検索ハイライト解除 / リサイズモード解除" })

-- ==============================================================================
-- モード系
-- ==============================================================================
--  ターミナルでジョブモードを抜ける
vim.keymap.set("t", "<C-[>", "<C-\\><C-N>", { noremap = true, desc = "ターミナルのジョブモードを抜ける" })

-- ==============================================================================
-- 編集系
-- ==============================================================================

-- コメントキーマップ
-- ------------------------------------------------------------------------------
vim.keymap.set("n", "<leader>/", "gcc", { remap = true, desc = "コメントアウト" })
vim.keymap.set("v", "<leader>/", "gc", { remap = true, desc = "コメントアウト" })

-- ------------------------------------------------------------------------------
-- 囲む系文字の内側に移動
-- ------------------------------------------------------------------------------
local surround_chars = {
    { '"', '"' },
    { "'", "'" },
    { "(", ")" },
    { "[", "]" },
    { "{", "}" },
    { "<", ">" },
    { "%", "%" },
}
for i = 1, #surround_chars do
    local pair = surround_chars[i][1] .. surround_chars[i][2]
    vim.keymap.set({ "i", "c" }, pair, pair .. '<Left>', { noremap = true })
end

-- ------------------------------------------------------------------------------
-- 行末文字列挿入・行末文字列削除
-- ------------------------------------------------------------------------------
-- ファイルタイプ設定
local ft_eol_str_index = {
    rust = ";",
    markdown = "  ",
    css = ";",
    json = ",",
    jsonc = ",",
}
-- バッファごとの行末文字列（FileTypeごとに設定する）
-- NOTE: グローバル変数だとバッファ切り替え時に前のファイルタイプの値が残るため buffer-local にする
vim.b.eol_str = ft_eol_str_index[vim.bo.filetype] or ""

-- 行末文字列挿入を有効にするファイルタイプだった場合は、バッファ変数に行末文字列をもたせる
-- それ以外のファイルタイプでは空文字列にリセットする
vim.api.nvim_create_autocmd('FileType', {
    callback = function(e)
        vim.b.eol_str = ft_eol_str_index[e.match] or ""
    end
})
-- 行末に文字列を挿入する関数
local function insert_str_at_eol()
    local eol_str = vim.b.eol_str
    if not eol_str or eol_str == "" then return end
    local pos_prev = vim.fn.getpos(".")
    vim.cmd('noautocmd normal! $a' .. eol_str .. '')
    vim.fn.setpos(".", pos_prev)
    vim.cmd('noautocmd normal! a')
end
-- 行末の文字列を削除する関数
local function delete_str_at_eol()
    local eol_str = vim.b.eol_str
    if not eol_str or eol_str == "" then return end
    -- == カーソル行の行末文字列を削除(空白文字列に置換)
    local line_nr = vim.api.nvim_win_get_cursor(0)[1]
    local regex_before = eol_str .. "$"
    --patter not found エラーを無視
    local _, _ = pcall(vim.api.nvim_exec2, line_nr .. 's/' .. regex_before .. '//', { output = false })
    --置換後に検索ハイライトが出るので消す
    vim.cmd("nohl")
end

-- 行末文字列トグルキーマップ
vim.keymap.set("n", "<leader>;", "", {
    noremap = true,
    callback = function()
        local eol_str = vim.b.eol_str
        if not eol_str or eol_str == "" then return end
        local line = vim.api.nvim_get_current_line()
        local match = string.match(line, ".*" .. eol_str .. "$")
        if match then
            delete_str_at_eol()
        else
            insert_str_at_eol()
        end
    end,
    desc = "ファイルタイプごとに決まった文字列を行末に挿入"
})
-- -- 行末文字列削除キーマップ
-- vim.keymap.set("n", "<leader>g;", "", {
--     noremap = true,
--     callback = delete_str_at_eol,
--     desc = "ファイルタイプごとに決まった文字列を行末から削除"
-- })

-- ==============================================================================
-- 移動系
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- かな移動
-- ------------------------------------------------------------------------------
local move_prefix = { f = "gf", F = "gF" }
local char_maps = {
    { ".", "。" }, { ",", "、" },
    { "a", "あ" }, { "i", "い" }, { "u", "う" }, { "e", "え" }, { "o", "お" },
    { "ka", "か" }, { "ki", "き" }, { "ku", "く" }, { "ke", "け" }, { "ko", "こ" },
    { "ga", "が" }, { "gi", "ぎ" }, { "gu", "ぐ" }, { "ge", "げ" }, { "go", "ご" },
    { "sa", "さ" }, { "si", "し" }, { "su", "す" }, { "se", "せ" }, { "so", "そ" },
    { "za", "ざ" }, { "ji", "し" }, { "zu", "ず" }, { "ze", "ぜ" }, { "zo", "ぞ" },
    { "ta", "た" }, { "ti", "ち" }, { "tu", "つ" }, { "te", "て" }, { "to", "と" },
    { "da", "だ" }, { "di", "ぢ" }, { "du", "づ" }, { "de", "で" }, { "do", "ど" },
    { "na", "な" }, { "ni", "に" }, { "nu", "ぬ" }, { "ne", "ね" }, { "no", "の" },
    { "ha", "は" }, { "hi", "ひ" }, { "hu", "ふ" }, { "he", "へ" }, { "ho", "ほ" },
    { "ba", "ば" }, { "bi", "び" }, { "bu", "ぶ" }, { "be", "べ" }, { "bo", "ぼ" },
    { "pa", "ぱ" }, { "pi", "ぴ" }, { "pu", "ぷ" }, { "pe", "ぺ" }, { "po", "ぽ" },
    { "ma", "ま" }, { "mi", "み" }, { "mu", "む" }, { "me", "め" }, { "mo", "も" },
    { "ya", "や" }, { "yu", "ゆ" }, { "yo", "よ" },
    { "ra", "ら" }, { "ri", "り" }, { "ru", "る" }, { "re", "れ" }, { "ro", "ろ" },
    { "wa", "わ" }, { "wo", "を" },
}
for prefix, map_prefix in pairs(move_prefix) do
    for _, char_map in ipairs(char_maps) do
        vim.keymap.set("n", map_prefix .. char_map[1], prefix .. char_map[2], { noremap = true })
        vim.keymap.set("v", map_prefix .. char_map[1], prefix .. char_map[2], { noremap = true })
    end
end

-- ==============================================================================
-- クイックフィックス操作
-- ==============================================================================
-- qflist移動
-- qflist移動を循環するようにする関数
local function cycle_qf(cmd)
    local ok, err = pcall(vim.cmd, cmd)
    if not ok and err and string.find(err, "E553") then
        if cmd == "cnext" then
            vim.cmd("cfirst")
            -- vim.notify("初めのクイックフィックスに戻ったよ", vim.log.levels.INFO, { title = "cycle_qf" })
        elseif cmd == "cprev" then
            vim.cmd("clast")
            -- vim.notify("最後のクイックフィックスに戻ったよ", vim.log.levels.INFO, { title = "cycle_qf" })
        end
    end
end
-- qf移動キーマップ
vim.keymap.set("n", "<M-j>", function() cycle_qf("cnext") end, { noremap = true, desc = "Go to next ctag" })
vim.keymap.set("n", "<M-k>", function() cycle_qf("cprev") end, { noremap = true, desc = "Go to previous ctag" })
vim.keymap.set("n", "<M-h>", "<Cmd>cfirst<CR>", { noremap = true, desc = "Go to first ctag" })
vim.keymap.set("n", "<M-l>", "<Cmd>clast<CR>", { noremap = true, desc = "Go to last ctag" })

-- コード診断をqflistに追加
vim.keymap.set("n", "<M-d>", vim.diagnostic.setqflist, { noremap = true, desc = "quick fix diagnostics" })

-- ==============================================================================
-- バッファ操作
-- ==============================================================================
-- 全バッファ再読込
vim.keymap.set("n", "<leader>r", function()
    vim.cmd("bufdo e!")
    vim.notify("全バッファを再読込したよ")
end, { noremap = true, desc = "全バッファ再読込" })

-- バッファ切り替え
local switchBuff = function(switching_key)
    -- define buffer switching cmds
    local buf_switching_cmds = {
        next = "bnext",
        prev = "bprev"
    }
    -- validate switching key
    local is_valid = false
    for key, _ in pairs(buf_switching_cmds) do
        if key == switching_key then
            is_valid = true
            break
        end
    end
    if is_valid == false then
        vim.notify("invalid argument. switching key must be next or prev", vim.log.levels.ERROR, { title = "switchBuff" })
        return
    end

    -- リストされていないバッファとターミナルは切り替えをブロックする
    local listed = vim.opt.buflisted:get()
    local terminal = vim.opt.buftype:get() == "terminal"
    if (not listed) or terminal then
        vim.notify("バッファ切り替えがブロックされたよ", vim.log.levels.WARN, { title = "switchBuff" }) -- warning
        return
    end

    -- switch buffer
    local buf_switching_cmd = buf_switching_cmds[switching_key]
    while true do
        vim.cmd(buf_switching_cmd)
        -- skip "nolisted" or "terminal"
        if (vim.opt.buflisted:get() ~= 0) and (vim.opt.buftype:get() ~= "terminal") then
            break
        end
    end
end

vim.keymap.set("n", "<Leader>l", "", {
    noremap = true,
    callback = function()
        switchBuff("next")
    end,
    desc = "次のバッファへ",
})
vim.keymap.set("n", "<Leader>h", "", {
    noremap = true,
    callback = function()
        switchBuff("prev")
    end,
    desc = "前のバッファへ"
})

-- バッファ削除
vim.keymap.set("n", "<Leader>q", "<CMD>bdelete<CR>")
