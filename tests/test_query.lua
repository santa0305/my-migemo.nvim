local new_set = MiniTest.new_set

local eq = MiniTest.expect.equality

local child = MiniTest.new_child_neovim()

local function query(fn_name, input)
	return child.lua_get(string.format(
		[[
    (function()
      local x = M.query.%s(%q)
      return x == nil and vim.NIL or x
    end)()
  ]],
		fn_name,
		input
	))
end
local T = new_set({

	hooks = {

		pre_case = function()
			child.restart({ "-u", "tests/minimal_init.lua" })

			child.lua([[M = require('my_migemo')]])

			child.lua([[M.setup({ query_timeout = 200 })]])
		end,

		post_once = child.stop,
	},
})

T["query_pcre()"] = new_set()

T["query_vim()"] = new_set()

T["query_pcre()"]["returns nil for empty input"] = function()
	eq(query("query_pcre", ""), vim.NIL)
end

T["query_vim()"]["returns nil for empty input"] = function()
	eq(query("query_vim", ""), vim.NIL)
end

T["query_pcre()"]["returns string or nil for simple input"] = function()
	local res = query("query_pcre", "ka")

	eq(type(res) == "string" or res == vim.NIL, true)
end

T["query_pcre()"]["can query repeatedly"] = function()
	local res1 = query("query_pcre", "ka")
	local res2 = query("query_pcre", "ki")

	eq(type(res1) == "string" or res1 == vim.NIL, true)
	eq(type(res2) == "string" or res2 == vim.NIL, true)
end

T["query_vim()"]["returns string or nil for simple input"] = function()
	local res = query("query_vim", "ka")

	eq(type(res) == "string" or res == vim.NIL, true)
end

T["query_vim()"]["can query repeatedly"] = function()
	local res1 = query("query_vim", "ka")
	local res2 = query("query_vim", "ki")

	eq(type(res1) == "string" or res1 == vim.NIL, true)
	eq(type(res2) == "string" or res2 == vim.NIL, true)
end

return T
