# == ezaでlsをいいかんじにする
alias ls="eza --icons"
alias ll="eza -l --icons --git"
alias la="eza -la --icons --git"
alias tree="eza --tree --icons"
alias list="/usr/bin/ls -lh --color=auto"

# ==コマンド名短縮
# fd
if command -v fdfind >/dev/null 2>&1; then
    alias fd='fdfind'
fi
# bat
if command -v batcat >/dev/null 2>&1; then
    alias bat='batcat'
fi

# == rmをラップして、削除したファイルをゴミ箱に入れるようにする
rm_wrap() {
    local trash_dir="${HOME}/.local/share/Trash/files"
    local end_opts=0
    local arg item suffix i dst
    local -a targets
    mkdir -p "$trash_dir"

    # -r / -f / -- などのオプションを解釈し、実体パスだけを対象にする
    for arg in "$@"; do
        if ((!end_opts)) && [[ $arg == -- ]]; then
            end_opts=1
        elif ((!end_opts)) && [[ $arg == -?* ]]; then
            continue
        else
            targets+=("$arg")
        fi
    done

    for item in "${targets[@]}"; do
        if [ -e "$item" ]; then
            # 捨て先に同名のファイルがなくなるまでサフィックスをインクリメントする。
            suffix=""
            for i in $(seq 1 100); do
                # 捨てる先のパスに同じ名前のファイルがあるかどうか判定
                dst="${trash_dir}/$(basename -- "$item")${suffix}"
                if [ ! -e "${dst}" ]; then
                    # 捨てる
                    mv -- "$item" "$dst"
                    if [ $? -eq 0 ]; then
                        echo "Moved to ${trash_dir}: ${item}"
                    else
                        printf '\033[31mFailed to trash: %s\033[0m\n' "$item" >&2
                    fi
                    break
                fi
                # 同名のファイルがあったらサフィックスをインクリメント
                suffix="_${i}"
            done
        else
            printf '\033[31mrm_wrap: cannot remove %s: No such file or directory\033[0m\n' "$item" >&2
        fi
    done
}
alias rm=rm_wrap
alias rmv=/usr/bin/rm

# git
# add
alias ga="git add"
# commit
alias gc="git commit"
# status
alias gssb="git status --short --branch"
# branch
alias gbn="git branch --no-merged"
# log
alias glgo="git log --graph --oneline --decorate --all"

# 他
alias vim="nvim"
# grep は GNU grep のまま色付けだけ有効化（rg への alias は grep -r 等のオプションを壊すため）
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias df='df -h'
alias dot="cd ${HOME}/.dotfiles && nvim"
