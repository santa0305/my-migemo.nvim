local new_set = MiniTest.new_set
local eq = MiniTest.expect.equality

local Process = require("my_migemo.core.process").Process

local T = new_set()

T["on_stdout() stores complete line"] = function()
	local p = Process.new("dummy", {})

	p:_on_stdout({ "hello", "" })

	eq(p._result, "hello")
end

return T
