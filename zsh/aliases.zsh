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

# trash-cli
alias rm="trash-put"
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
