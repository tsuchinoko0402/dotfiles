#!/bin/bash
# mise bootstrap の最後に実行される冪等スクリプト（何度実行しても同じ結果になるように保つ）
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"

# Homebrew share 配下に group write 権限があると zsh compinit が警告を出すため調整する
for dir in /opt/homebrew/share /opt/homebrew/share/zsh /opt/homebrew/share/zsh/site-functions; do
  if [[ -d "$dir" ]]; then
    chmod go-w "$dir" 2>/dev/null || true
  fi
done

# rustup が .zshenv を勝手に書き換えないよう --no-modify-path 付きで初期化する
if command -v rustup-init >/dev/null 2>&1 && [[ ! -x "$HOME/.cargo/bin/rustc" ]]; then
  rustup-init -y --no-modify-path
fi
