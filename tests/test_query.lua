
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



T['query_pcre()'] = new_set()

T['query_vim()'] = new_set()



T['query_pcre()']['returns nil for empty input'] = function()

  eq(child.lua_get([[M.query.query_pcre('')]]), vim.NIL)

end



T['query_vim()']['returns nil for empty input'] = function()

  eq(child.lua_get([[M.query.query_vim('')]]), vim.NIL)

end



T['query_pcre()']['returns string or nil for simple input'] = function()

  local res = child.lua_get([[(function()

    local x = M.query.query_pcre('ka')

    return x == nil and vim.NIL or x

  end)()]])



  eq(type(res) == 'string' or res == vim.NIL, true)

end



T['query_vim()']['returns string or nil for simple input'] = function()

  local res = child.lua_get([[(function()

    local x = M.query.query_vim('ka')

    return x == nil and vim.NIL or x

  end)()]])



  eq(type(res) == 'string' or res == vim.NIL, true)

end



return T

