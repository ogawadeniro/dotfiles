# ------------------------------------------------------------------------------
# あいまい検索
# ------------------------------------------------------------------------------

# == キーバインド読み込み
# NOTE: Arch では examples 配下に無いため、fzf 本体のシェル統合を使う（0.48+）
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi

# ファイル検索コマンド設定(隠しファイル表示)
export FZF_DEFAULT_COMMAND="${CMD_FD} --type f --hidden --strip-cwd-prefix --exclude .git"

# UIをコンパクトにする
export FZF_DEFAULT_OPTS="
    --height 40%
    --layout=reverse
    --border
    --color=fg:#cdd6f4,bg:#1e1e2e,hl:#f38ba8,fg+:#cdd6f4,bg+:#313244,hl+:#f38ba8,info:#cba6f7,prompt:#cba6f7,pointer:#f5e0dc,marker:#b4befe,spinner:#f5e0dc,header:#f38ba8,border:#585b70,label:#cba6f7,preview-bg:#181825,preview-border:#585b70
"

# Ctrl-T: ファイルを bat でプレビュー
export FZF_CTRL_T_OPTS="
    --preview '${CMD_BAT} --style=numbers --color=always -- {}'
    --preview-window 'right:60%'
"

# Alt-C: ディレクトリを eza でプレビュー
export FZF_ALT_C_OPTS="
    --preview 'eza --icons --group-directories-first --long --color=always -- {}'
    --preview-window 'right:60%'
"

# == キーバインド
# Ctrl-T ファイル検索
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# Ctrl+Rでコマンド履歴を検索（重複を除いて表示、プレビューなし）
function fzf-select-history() {
    BUFFER=$(
        history -n -r 1 |
            awk 'NF && !seen[$0]++' |
            fzf --query "$LBUFFER" --reverse --no-preview
    )
    CURSOR=$#BUFFER
    zle reset-prompt
}
zle -N fzf-select-history

# Ctrl+bで移動履歴を辿れる
function fzf-cdr() {
    local selected_dir
    # cdr -l は "番号  ~/path" 形式なので、番号を除去し ~ を $HOME に展開して絶対パスにする
    selected_dir=$(
        cdr -l |
            sed -E 's/^[0-9]+[[:space:]]+//' |
            while IFS= read -r dir; do
                print -r -- "${dir/#\~/$HOME}"
            done |
            fzf --reverse \
                --preview 'if [[ -d {} ]]; then eza --icons --group-directories-first --long --color=always -- {}; else print -- "(not a directory)"; fi' \
                --preview-window 'right:60%'
    )

    if [[ -n "$selected_dir" ]]; then
        # スペース入りパスでも壊れないようにクォートする
        BUFFER="cd ${(q)selected_dir}"
        zle accept-line
    fi
    zle clear-screen
}
zle -N fzf-cdr
