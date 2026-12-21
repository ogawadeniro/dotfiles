# ==============================================================================
# 補完
# ==============================================================================
# ------------------------------------------------------------------------------
# == zsh-completions（compinit より先に fpath へ通す）
# ------------------------------------------------------------------------------
# NOTE: compinit 実行後に fpath を足しても補完関数は登録されないため、必ず先に読み込む
_zplugin_load zsh-users zsh-completions

# カスタム補完関数を compinit より先に fpath へ追加
fpath=("${ZDOTDIR}/completions" $fpath)

# ------------------------------------------------------------------------------
# == ビルトイン補完設定
# ------------------------------------------------------------------------------
# 補完システムを自動ロード
autoload -Uz compinit

# ダンプ置き場を用意（ディレクトリが無いと毎回全走査になってしまう）
zcompdump="${XDG_CACHE_HOME}/zsh/zcompdump-${ZSH_VERSION}"
mkdir -p "${zcompdump:h}"

# 24時間以内のダンプがあればセキュリティチェックをスキップして起動を速くする
# NOTE: (#q...) の glob qualifier は EXTENDED_GLOB が必要なので関数内で一時的に有効化
_zcompdump_fresh() {
    setopt localoptions extendedglob
    [[ -n ${1}(#qN.mh-24) ]]
}
if _zcompdump_fresh "$zcompdump"; then
    compinit -C -d "$zcompdump"
else
    compinit -d "$zcompdump"
fi

# 補完で大文字小文字を無視
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# 近似補完を有効化
zstyle ':completion:*' completer _complete _approximate

# 隠しファイルも補完候補に含める
zstyle ':completion:*' file-patterns '%p(D) %p'
# 補完候補から除外するディレクトリ
zstyle ':completion:*' ignored-patterns '.git' 'node_modules'

# 補完候補をメニュー形式で選択する(fzf-tabがあるので無効)
# zstyle ':completion:*' menu select

# 補完候補の色変え(fzf-tab側でやる)
# zstyle ':completion:*' list-colors di=34 ln=36 ex=32

# ezaのls補完を再利用する
compdef eza=ls

# ------------------------------------------------------------------------------
# == zsh-autosuggestions
# 設定はプラグイン読み込み前に定義する
ZSH_AUTOSUGGEST_STRATEGY=(history completion)  # 履歴優先、無ければ補完から提案
# 非同期取得は zsh 5.0.8 以降デフォルト有効なので設定不要
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'   # Catppuccin の控えめな色
# 履歴から補完
_zplugin_load zsh-users zsh-autosuggestions
# ------------------------------------------------------------------------------
