# dotfiles

macOS 用の個人設定ファイル管理リポジトリ。
[mise bootstrap](https://mise.jdx.dev/) を使って、Homebrew パッケージ・Mac App Store アプリ・言語ランタイム・dotfiles のシンボリックリンクを一元管理する。

会社固有の設定・認証情報・社内ホスト名はこのリポジトリに含めない。
マシン固有・環境固有の設定は、追跡しない `*.local` ファイルおよび `mise/config.work.toml` に分離する。

## 構成

| パス | 内容 |
| --- | --- |
| `bootstrap.sh` | 初回セットアップ（Homebrew / `mise` / Ghostty 導入、プロファイル設定） |
| `mise/config.toml` | 共通定義（`[tools]`, `[bootstrap.packages]`, `[dotfiles]`, `[tasks.bootstrap]`） |
| `mise/config.personal.toml` | 個人用 Mac（メイン Mac / MacBook Air）専用パッケージ・AI 設定 |
| `scripts/mise-bootstrap-task.sh` | `mise bootstrap` 末尾に実行される冪等スクリプト |
| `.zshenv` `.zshrc` `.zlogin` | zsh 設定（`mise` 連携、zplug、compinit キャッシュ、starship、herdr フック） |
| `.gitconfig` | Git エイリアス、`delta`、`gh` credential helper、`~/.gitconfig.local` 読み込み |
| `.tmux.conf` `.pythonstartup` | tmux / Python REPL |
| `ghostty/` | Ghostty 設定 |
| `herdr/` | herdr 設定および `hunk-split.sh` |
| `nvim/` | Neovim（0.11+ native LSP, Lazy.nvim, Telescope, Neo-tree, Iceberg） |
| `starship/` | Starship プロンプト設定 |
| `hammerspoon/` | Hammerspoon（Ctrl 2 回押しで Ghostty トグル） |
| `vscode/` | VS Code `settings.json` / `keybindings.json` |
| `ai/` | 個人用 Antigravity / Gemini 設定と公開 Agent Skills（`ai/skills/` に集約し、`skills.json` 経由で Private リポジトリとあわせて読み込み） |

## 導入方法（新しい Mac のセットアップ）

```shell
# 1. Xcode Command Line Tools（未導入の場合）
xcode-select --install

# 2. リポジトリの clone
mkdir -p ~/develop
git clone https://github.com/tsuchinoko0402/dotfiles.git ~/develop/dotfiles
cd ~/develop/dotfiles

# 3. 初期ブートストラップ（個人用は personal、仕事用は work）
./bootstrap.sh personal

# 4. パッケージ・dotfiles・言語ランタイムの一括適用
mise bootstrap
mise install
```

## 日々の同期

```shell
cd ~/develop/dotfiles
git pull
mise bootstrap
mise install
```

差分確認のみ行いたい場合：

```shell
mise bootstrap --dry-run
mise dot status
```

## マシン固有の設定（Git 管理外）

以下のファイルが存在すれば自動で読み込まれる（いずれもリポジトリでは追跡しない）。

| ファイル | 読み込み元 | 用途 |
| --- | --- | --- |
| `~/.config/mise/miserc.local.toml` | `mise` | `env = ["personal"]` または `env = ["work"]` の切り替え |
| `mise/config.work.toml` | `bootstrap.sh work` | 仕事用 Mac の追加パッケージ・設定 |
| `~/.zshenv.local` | `.zshenv` 末尾 | マシン固有の環境変数 |
| `~/.zshrc.local` | `.zshrc` 末尾 | マシン固有のエイリアス・関数・一時 PATH |
| `~/.gitconfig.local` | `.gitconfig` の `[include]` | `user.name` / `user.email` など |

`~/.gitconfig.local` は最低限以下が必要：

```ini
[user]
	name = <名前>
	email = <メールアドレス>
```

## 前提

- Apple Silicon Mac（`/opt/homebrew` 前提）
- フォントは HackGen Console NF（`mise/config.toml` の `brew-cask:font-hackgen-nerd` で導入）
