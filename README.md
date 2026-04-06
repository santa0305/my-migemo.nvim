# my-migemo.nvim

[cmigemo](https://github.com/koron/cmigemo) を Neovim から使うための薄い Lua ラッパープラグインです。

- `/` 検索用に **Vim 正規表現**（`cmigemo -v` 出力）を返す API
- `rg -P` 用に **PCRE 正規表現**（cmigemo 通常出力）を返す API
- [snacks.nvim](https://github.com/folke/snacks.nvim) の `live_grep` との連携
- [mini.test](https://github.com/echasnovski/mini.nvim/blob/main/TESTING.md) ベースのテスト雛形を同梱[web:216][web:219]

## 動作要件

- Neovim >= 0.9
- cmigemo バイナリ (`cmigemo` コマンドが PATH 上にあること)
- UTF-8 版 migemo 辞書 (`migemo-dict`)
- テスト時は `stdpath("data")/lazy/mini.nvim` に mini.nvim がある前提です。[web:216][web:226]

## インストール

### lazy.nvim

```lua
{
  "your-github-name/my-migemo.nvim",
  event = "VeryLazy",
  opts = {
    cmigemo_cmd = "cmigemo",
    dict_path = nil,
    query_timeout = 200,
  },
}
```

## 設定

```lua
require("my_migemo").setup({
  cmigemo_cmd = "cmigemo",
  dict_path = "/usr/share/cmigemo/utf-8/migemo-dict",
  query_timeout = 200,
})
```

## テスト

mini.test の公式例に沿いつつ、mini.nvim は `stdpath("data")/lazy/mini.nvim` から読み込む構成にしています。[web:216][web:226]

```bash
make test
```

## ヘルスチェック

```vim
:checkhealth my_migemo
```
