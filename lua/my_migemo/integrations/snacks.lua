local M = {}

M.query = require("my_migemo.core.query")

function M.rg_cmd(input, extra_args)
	if not input or input == "" then
		return nil
	end

	local pat = M.query.query_pcre(input)

	if not pat or pat == "" then
		return nil
	end

	local cmd = {
		"rg",
		"--no-heading",
		"--with-filename",
		"--line-number",
		"--column",
		"--smart-case",
		"--color=never",
		"-P",
		pat,
	}

	if extra_args then
		vim.list_extend(cmd, extra_args)
	end

	return cmd
end

function M.picker_source()
	return {
		finder = "grep",
		format = "grep",
		live = true,
		supports_live = true,
		cmd = function(ctx)
			local input = ctx.filter and ctx.filter.search or ""
			if input == "" then
				return { "rg", "--no-heading", "--with-filename", "--line-number", "--column", "--color=never", "" }
			end
			return M.rg_cmd(input)
				or {
					"rg",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--smart-case",
					"--color=never",
					input,
				}
		end,
	}
end

function M.grep()
	local Snacks = require("snacks")

	Snacks.picker.pick(M.picker_source())
end

return M
