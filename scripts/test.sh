#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

MINI_DIR="$(nvim --headless --clean +'lua io.write(vim.fn.stdpath("data") .. "/lazy/mini.nvim")' +qa 2>/dev/null)"
if [[ ! -d "$MINI_DIR" ]]; then
  echo "mini.nvim が見つかりません: $MINI_DIR" >&2
  echo "lazy.nvim で mini.nvim をインストールしてください" >&2
  exit 1
fi

make test
