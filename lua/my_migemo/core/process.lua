local M = {}

---@class MigemoProcess
---@field cmd string
---@field args string[]
---@field job_id number|nil
---@field _buf string
---@field _result string|nil
local Process = {}
Process.__index = Process

function Process.new(cmd, args)
  return setmetatable({
    cmd = cmd,
    args = args,
    job_id = nil,
    _buf = "",
    _result = nil,
  }, Process)
end

function Process:_on_stdout(data)
  for i, chunk in ipairs(data) do
    if i == 1 then
      self._buf = self._buf .. chunk
    else
      if self._buf ~= "" then
        self._result = self._buf
      end
      self._buf = chunk
    end
  end
end

function Process:start()
  if self.job_id and vim.fn.jobwait({ self.job_id }, 0)[1] == -1 then
    return true
  end

  self._result = nil
  self._buf = ""

  local cmd_args = { self.cmd }
  vim.list_extend(cmd_args, self.args)

  local job_id = vim.fn.jobstart(cmd_args, {
    on_stdout = function(_, data, _)
      self:_on_stdout(data)
    end,
    on_exit = function(_, _, _)
      self.job_id = nil
    end,
    stdin = "pipe",
    stdout_buffered = false,
  })

  if job_id <= 0 then
    vim.notify("[my-migemo] cmigemo プロセスの起動に失敗しました", vim.log.levels.WARN)
    self.job_id = nil
    return false
  end

  self.job_id = job_id
  return true
end

function Process:query(word, timeout)
  if not self.job_id then
    if not self:start() then
      return nil
    end
  end

  self._result = nil
  self._buf = ""

  local ok = pcall(vim.fn.chansend, self.job_id, word .. "\n")
  if not ok then
    self.job_id = nil
    return nil
  end

  local got = vim.wait(timeout, function()
    return self._result ~= nil
  end, 5)

  if not got then
    return nil
  end

  local result = self._result
  self._result = nil
  return result
end

function Process:is_running()
  if not self.job_id then return false end
  return vim.fn.jobwait({ self.job_id }, 0)[1] == -1
end

function Process:stop()
  if self.job_id then
    pcall(vim.fn.jobstop, self.job_id)
    self.job_id = nil
  end
  self._result = nil
  self._buf = ""
end

M.Process = Process
return M
