local M = {}

local Process = require("my_migemo.core.process").Process
local config = require("my_migemo.config")

local processes = {}

local function ensure_process(key, args)
	local proc = processes[key]

	if proc and proc:is_running() then
		return proc
	end

	local cfg = config.get()

	proc = Process.new(cfg.cmigemo_cmd, args)

	if not proc:start() then
		return nil
	end

	processes[key] = proc

	return proc
end

local function get_process(use_vim_mode)
	local dict = config.dict_path()

	if not dict then
		vim.notify("[my-migemo] migemo 辞書が見つかりません", vim.log.levels.WARN)
		return nil
	end

	if use_vim_mode then
		return ensure_process("vim", { "-q", "-v", "-d", dict })
	end

	return ensure_process("pcre", { "-q", "-d", dict })
end
function M.query_vim(word)
	if not word or word == "" then
		return nil
	end

	local proc = get_process(true)
	if not proc then
		return nil
	end

	local cfg = config.get()
	local result = proc:query(word, cfg.query_timeout)
	if not result or result == "" then
		return nil
	end

	if not pcall(vim.regex, result) then
		vim.notify("[my-migemo] 無効な Vim regex: " .. result, vim.log.levels.WARN)
		return nil
	end

	return result
end

function M.query_pcre(word)
	if not word or word == "" then
		return nil
	end

	local proc = get_process(false)
	if not proc then
		return nil
	end

	local cfg = config.get()
	local result = proc:query(word, cfg.query_timeout)
	if not result or result == "" then
		return nil
	end

	return result
end

function M.stop()
	for key, proc in pairs(processes) do
		proc:stop()
		processes[key] = nil
	end
end

return M
