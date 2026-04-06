local M = {}

local Process = require("my_migemo.core.process").Process
local config = require("my_migemo.config")

local vim_proc = nil
local pcre_proc = nil

local function get_process(use_vim_mode)
  local cfg = config.get()
  local dict = config.dict_path()

  if not dict then
    vim.notify("[my-migemo] migemo 辞書が見つかりません", vim.log.levels.WARN)
    return nil
  end

  if use_vim_mode then
    if not vim_proc or not vim_proc:is_running() then
      vim_proc = Process.new(cfg.cmigemo_cmd, { "-q", "-v", "-d", dict })
      if not vim_proc:start() then
        vim_proc = nil
        return nil
      end
    end
    return vim_proc
  else
    if not pcre_proc or not pcre_proc:is_running() then
      pcre_proc = Process.new(cfg.cmigemo_cmd, { "-q", "-d", dict })
      if not pcre_proc:start() then
        pcre_proc = nil
        return nil
      end
    end
    return pcre_proc
  end
end

function M.query_vim(word)
  if not word or word == "" then return nil end

  local proc = get_process(true)
  if not proc then return nil end

  local cfg = config.get()
  local result = proc:query(word, cfg.query_timeout)
  if not result or result == "" then return nil end

  if not pcall(vim.regex, result) then
    vim.notify("[my-migemo] 無効な Vim regex: " .. result, vim.log.levels.WARN)
    return nil
  end

  return result
end

function M.query_pcre(word)
  if not word or word == "" then return nil end

  local proc = get_process(false)
  if not proc then return nil end

  local cfg = config.get()
  local result = proc:query(word, cfg.query_timeout)
  if not result or result == "" then return nil end

  return result
end

function M.stop()
  if vim_proc then
    vim_proc:stop()
    vim_proc = nil
  end
  if pcre_proc then
    pcre_proc:stop()
    pcre_proc = nil
  end
end

return M
