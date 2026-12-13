# ==============================================================================
# キーバインド設定
# ==============================================================================
# 現在のコマンドラインを nvim で編集できるようにする
autoload -Uz edit-command-line
zle -N edit-command-line

# zsh-vi-modeのバインド読み込み後にキーバインドを設定したいのでここに書く
function zvm_after_init() {
    bindkey -M viins '^r' fzf-select-history
    bindkey '^b' fzf-cdr
    # ↑↓ で履歴の前方一致検索（zsh-history-substring-search を有効化）
    bindkey -M viins '^[[A' history-substring-search-up
    bindkey -M viins '^[[B' history-substring-search-down
    # Ctrl-X Ctrl-E でコマンドを nvim 編集
    bindkey '^X^E' edit-command-line
    # ctrl-t: fzf ファイル検索
    # alt-c: fzf 選択したディレクトリに移動(zoxidezでいい)
}
