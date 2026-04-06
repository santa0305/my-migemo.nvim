local new_set = MiniTest.new_set
local eq = MiniTest.expect.equality
local child = MiniTest.new_child_neovim()

local T = new_set({
  hooks = {
    pre_case = function()
      child.restart({ '-u', 'tests/minimal_init.lua' })
      child.lua([[M = require('my_migemo')]])
      child.lua([[M.setup({ query_timeout = 200 })]])
    end,
    post_once = child.stop,
  },
})

T['snacks.rg_cmd()'] = new_set()
T['snacks.picker_source()'] = new_set()

T['snacks.rg_cmd()']['returns nil for empty input'] = function()
  eq(child.lua_get([[M.snacks.rg_cmd('')]]), vim.NIL)
end

T['snacks.picker_source()']['returns table'] = function()
  eq(child.lua_get([[type(M.snacks.picker_source())]]), 'table')
end

T['snacks.picker_source()']['has cmd function'] = function()
  eq(child.lua_get([[type(M.snacks.picker_source().cmd)]]), 'function')
end

return T
