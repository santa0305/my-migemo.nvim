local M = {}

function M.setup(opts)
  require("my_migemo.config").setup(opts)

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("my_migemo_cleanup", { clear = true }),
    callback = function()
      require("my_migemo.core.query").stop()
    end,
  })
end

M.query = require("my_migemo.core.query")
M.snacks = require("my_migemo.integrations.snacks")

return M
