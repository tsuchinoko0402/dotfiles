-- lazy.nvimのクローンと設定
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- リーダーキーは init.lua で設定済み（lazy.nvim セットアップより前である必要がある）

-- lazy.nvimのセットアップ
require("lazy").setup({
  spec = {
    { import = "plugins.iceberg" },
    { import = "plugins.neo-tree" },
    { import = "plugins.telescope" },
  },
  -- 更新チェックはバックグラウンドで行い、起動時の通知は出さない（:Lazy で確認）
  checker = { enabled = true, notify = false },
})
