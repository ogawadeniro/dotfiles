-- packに関する設定
vim.api.nvim_create_user_command("PackUpdate", "lua vim.pack.update()", {})
vim.api.nvim_create_user_command('PackClean', function()
    -- インストール済みプラグイン一覧から active == false のものを抽出
    local unused = vim.iter(vim.pack.get())
        :filter(function(x) return not x.active end)
        :map(function(x) return x.spec.name end)
        :totable()

    if #unused == 0 then
        vim.notify('未使用のプラグインはありません', vim.log.levels.INFO)
        return
    end

    -- 誤削除を防ぐため確認プロンプトを表示
    local msg = '以下のプラグインを削除しますか？\n- ' .. table.concat(unused, '\n- ')
    if vim.fn.confirm(msg, '&Yes\n&No', 2) == 1 then
        vim.pack.del(unused)
    end
end, { desc = '未使用（非アクティブ）のプラグインを一括削除する' })


-- カレントディレクトリをランタイムパスに追加する。(プラグイン開発時などに使う)
vim.api.nvim_create_user_command("AddCwdRtp", function()
    local cwd = vim.fn.getcwd()
    vim.opt.runtimepath:append(cwd)
    print(cwd .. "をランタイムパスに追加したよ")
end, {})
