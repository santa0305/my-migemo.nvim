local M = {}

function M.check()
  vim.health.start("my_migemo")

  if vim.fn.has("nvim-0.9") == 1 then
    vim.health.ok("Neovim >= 0.9")
  else
    vim.health.error("Neovim >= 0.9 が必要です")
  end

  local cfg = require("my_migemo.config").get()
  local cmd = cfg.cmigemo_cmd or "cmigemo"

  if vim.fn.executable(cmd) == 1 then
    local ver = vim.fn.system(cmd .. " --version 2>&1"):gsub("\n", "")
    vim.health.ok("cmigemo が見つかりました: " .. cmd .. " (" .. ver .. ")")
  else
    vim.health.error(
      "cmigemo バイナリが見つかりません: " .. cmd,
      { "cmigemo をインストールして PATH に追加してください", "または opts.cmigemo_cmd でパスを指定してください" }
    )
  end

  local dict = require("my_migemo.config").dict_path()
  if dict then
    vim.health.ok("migemo 辞書が見つかりました: " .. dict)
  else
    vim.health.error(
      "migemo 辞書が見つかりません",
      {
        "$CMIGEMO_DICT 環境変数を設定してください",
        "または opts.dict_path で辞書パスを指定してください",
        "例: /usr/share/cmigemo/utf-8/migemo-dict",
      }
    )
  end

  if dict and vim.fn.executable(cmd) == 1 then
    local ok, result = pcall(function()
      return require("my_migemo.core.query").query_vim("ka")
    end)
    if ok and result then
      vim.health.ok("query_vim('ka') 成功: " .. result:sub(1, 60) .. "...")
    else
      vim.health.warn("query_vim('ka') が nil を返しました (タイムアウトの可能性あり)")
    end
  end
end

return M
