return {
  "cocopon/iceberg.vim",
  lazy = false,
  priority = 1000,
  config = function()
    -- 1. カラースキーマを適用
    vim.cmd.colorscheme("iceberg")

    -- 2. 背景を透明にするためのハイライト上書き
    local highlights = {
      "Normal",
      "NormalFloat",
      "SignColumn",
      "EndOfBuffer",
      "MsgArea",
    }

    for _, group in ipairs(highlights) do
      -- 背景色(bg)を 'NONE' に設定することで透明化
      vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
    end
  end,
}
