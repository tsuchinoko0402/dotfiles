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

# スキルディレクトリをリンクするヘルパー（既存の実ディレクトリは破壊せずスキップ）
link_skill_dir() {
  local src_root="$1"
  local dst_root="$2"
  [[ -d "$src_root" ]] || return 0
  mkdir -p "$dst_root"

  local item name dst
  for item in "$src_root"/*; do
    [[ -d "$item" ]] || continue
    name="$(basename "$item")"
    dst="$dst_root/$name"
    if [[ -L "$dst" ]] || [[ ! -e "$dst" ]]; then
      ln -sfn "$item" "$dst"
    fi
  done
}

# personal プロファイル有効時のみ個人用 AI スキル群をリンクする
is_personal=false
if [[ ",${MISE_ENV:-}," == *",personal,"* ]]; then
  is_personal=true
elif [[ -f "$HOME/.config/mise/miserc.local.toml" ]] && grep -q '"personal"' "$HOME/.config/mise/miserc.local.toml"; then
  is_personal=true
fi

if [[ "$is_personal" == "true" ]]; then
  link_skill_dir "$repo_dir/ai/agents/skills" "$HOME/.agents/skills"
  link_skill_dir "$repo_dir/ai/gemini/skills" "$HOME/.gemini/skills"
  link_skill_dir "$repo_dir/ai/gemini/config/skills" "$HOME/.gemini/config/skills"
fi
