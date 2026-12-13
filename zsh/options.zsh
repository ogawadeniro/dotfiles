# ==============================================================================
# シェルオプション設定
# ==============================================================================

# -- history --
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# -- 動作 --
setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT

# vi-mode の Esc 復帰を速くする（デフォルト 40 = 400ms）
KEYTIMEOUT=1

# cdでディレクトリスタックを自動更新（重複なし・表示なし）
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# -- completion --
setopt GLOB_DOTS
