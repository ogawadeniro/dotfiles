# AGENTS.md — rogawa/.dotfiles

## git ブランチの注意

`~/.config/*` の多くは `~/.dotfiles/*` への symlink（構成は `.opencode/notes/spec/project/overview.md`）なので、ブランチ切り替えは**ライブ設定の切り替え**になる。未マージの機能を残して別作業をするときは worktree を使う。

設定ファイルは `~/.dotfiles/` 以下を編集する。**`~/.config/` は触らない。**
