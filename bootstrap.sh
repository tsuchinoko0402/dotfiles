#!/bin/bash
# 初回セットアップスクリプト（Homebrew・mise・最小限のツールを導入し mise bootstrap の準備を行う）
# 使い方: ./bootstrap.sh personal|work
set -euo pipefail

profile="${1:-}"
if [[ "$profile" != "personal" && "$profile" != "work" ]]; then
  echo "usage: $0 personal|work" >&2
  exit 1
fi

repo_dir="$(cd "$(dirname "$0")" && pwd)"

# 更新は意図的なタイミングで行うため、インストール済みパッケージの自動アップグレードを抑止する
export HOMEBREW_NO_INSTALL_UPGRADE=1

if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# mise bootstrap を動かす本体と、作業基盤となる最小セットを先に導入する
brew install mise herdr
# --adopt は手動で入れていた既存アプリを brew 管理下に取り込むため
brew install --cask --adopt ghostty font-hackgen-nerd

# mise のグローバル設定を配置（以降のパッケージ・dotfiles 管理は mise bootstrap に委ねる）
mkdir -p "$HOME/.config/mise"
ln -sfn "$repo_dir/mise/config.toml" "$HOME/.config/mise/config.toml"
ln -sfn "$repo_dir/mise/config.personal.toml" "$HOME/.config/mise/config.personal.toml"

if [[ "$profile" == "work" ]] && [[ -f "$repo_dir/mise/config.work.toml" ]]; then
  ln -sfn "$repo_dir/mise/config.work.toml" "$HOME/.config/mise/config.work.toml"
fi

if [[ ! -e "$HOME/.config/mise/miserc.local.toml" ]]; then
  echo "env = [\"$profile\"]" > "$HOME/.config/mise/miserc.local.toml"
fi

# 初回実行時に確認プロンプトで止まらないよう設定ファイルを事前 trust する
for cfg in \
  "$HOME/.config/mise/config.toml" \
  "$HOME/.config/mise/config.personal.toml" \
  "$HOME/.config/mise/config.work.toml" \
  "$repo_dir/mise/config.toml" \
  "$repo_dir/mise/config.personal.toml" \
  "$repo_dir/mise/config.work.toml"
do
  [[ -e "$cfg" ]] && mise trust "$cfg" >/dev/null
done

echo "準備が完了しました。続いて以下を実行してください:"
echo "  mise bootstrap"
