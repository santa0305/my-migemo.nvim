if vim.g.loaded_my_migemo then
  return
end
vim.g.loaded_my_migemo = true

vim.api.nvim_create_user_command("MigemoQuery", function(args)
  local word = args.args
  if word == "" then
    vim.notify("[my-migemo] 検索語を指定してください", vim.log.levels.WARN)
    return
  end

  local q = require("my_migemo.core.query")
  local vim_pat = q.query_vim(word)
  local pcre_pat = q.query_pcre(word)

  print("Vim  : " .. (vim_pat or "(nil)"))
  print("PCRE : " .. (pcre_pat or "(nil)"))
end, {
  nargs = 1,
  desc = "cmigemo パターンを表示する (デバッグ用)",
})
