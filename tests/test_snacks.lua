local new_set = MiniTest.new_set
local eq = MiniTest.expect.equality
local child = MiniTest.new_child_neovim()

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

T["snacks.rg_cmd()"] = new_set()
T["snacks.picker_source()"] = new_set()

T["snacks.rg_cmd()"]["returns nil for empty input"] = function()
	eq(child.lua_get([[M.snacks.rg_cmd('')]]), vim.NIL)
end

T["snacks.picker_source()"]["returns table"] = function()
	eq(child.lua_get([[type(M.snacks.picker_source())]]), "table")
end

T["snacks.picker_source()"]["has cmd function"] = function()
	eq(child.lua_get([[type(M.snacks.picker_source().cmd)]]), "function")
end

T["snacks.rg_cmd()"]["builds rg command"] = function()
	child.lua([[
    local old = M.snacks.query.query_pcre

    M.snacks.query.query_pcre = function()
      return "(test-pattern)"
    end

    _G.__cmd = M.snacks.rg_cmd("ka")

    M.snacks.query.query_pcre = old
  ]])

	local cmd = child.lua_get("_G.__cmd")

	eq(cmd, {
		"rg",
		"--no-heading",
		"--with-filename",
		"--line-number",
		"--column",
		"--smart-case",
		"--color=never",
		"-P",
		"(test-pattern)",
	})
end

T["snacks.picker_source()"]["cmd returns rg command"] = function()
	child.lua([[
    local old = M.snacks.query.query_pcre

    M.snacks.query.query_pcre = function()
      return "(test-pattern)"
    end

    local src = M.snacks.picker_source()

    _G.__cmd = src.cmd({
      filter = {
        search = "ka"
      }
    })

    M.snacks.query.query_pcre = old
  ]])

	local cmd = child.lua_get("_G.__cmd")

	eq(cmd, {
		"rg",
		"--no-heading",
		"--with-filename",
		"--line-number",
		"--column",
		"--smart-case",
		"--color=never",
		"-P",
		"(test-pattern)",
	})
end

return T
