# my-migemo — 設計指針

## 概要

`cmigemo` バイナリを Neovim から非同期常駐プロセスとして呼び出し、
**Vim 正規表現（`/` 検索用）** と **PCRE 正規表現（`rg -P` 用）** の
2 系統のパターンを返す薄い Lua ライブラリプラグイン。

## 要件

| 用途 | 出力形式 | 消費先 |
|------|----------|--------|
| `/` 検索 | Vim 正規表現 | modesearch.nvim |
| live_grep | PCRE | snacks.nvim → `rg -P` |
| テスト | child Neovim | mini.test |

## 設計方針

- Vim 用と PCRE 用で **cmigemo プロセスを分離**する
- Vim regex 変換は Lua で行わず、**cmigemo の `-v`** に任せる
- プラグインは **文字列を返すことに専念**し、副作用を持たせない
- snacks 連携は `integrations/snacks.lua` に分離する
- テストは mini.test の `new_child_neovim()` で分離実行する[web:216][web:222]
