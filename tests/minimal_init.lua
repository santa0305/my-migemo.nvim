vim.cmd([[let &rtp.=','.getcwd()]])

if #vim.api.nvim_list_uis() == 0 then
	local mini_path = vim.fn.stdpath("data") .. "/lazy/mini.nvim"

	vim.opt.rtp:append(mini_path)

	require("mini.test").setup()
end
