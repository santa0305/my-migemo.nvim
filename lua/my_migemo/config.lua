local M = {}

---@class MigemoConfig
---@field cmigemo_cmd string
---@field dict_path string|nil
---@field query_timeout number

---@type MigemoConfig
local defaults = {
  cmigemo_cmd = "cmigemo",
  dict_path = nil,
  query_timeout = 200,
}

---@type MigemoConfig
local current = vim.deepcopy(defaults)

local search_paths = {
  "/usr/share/cmigemo/utf-8/migemo-dict",
  "/usr/local/share/cmigemo/utf-8/migemo-dict",
  vim.fn.expand("~/.local/share/cmigemo/utf-8/migemo-dict"),
  "/mingw64/share/cmigemo/utf-8/migemo-dict",
}

local function resolve_dict()
  if current.dict_path and vim.fn.filereadable(current.dict_path) == 1 then
    return current.dict_path
  end

  local env = vim.env.CMIGEMO_DICT
  if env and env ~= "" and vim.fn.filereadable(env) == 1 then
    return env
  end

  for _, path in ipairs(search_paths) do
    if vim.fn.filereadable(path) == 1 then
      return path
    end
  end

  return nil
end

function M.setup(opts)
  current = vim.tbl_deep_extend("force", defaults, opts or {})
end

function M.get()
  return current
end

function M.dict_path()
  return resolve_dict()
end

return M
