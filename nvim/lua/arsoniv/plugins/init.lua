local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
		"--branch=stable",
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	{ import = "arsoniv.plugins.presence" },
	{ import = "arsoniv.plugins.guess-indent" },
	{ import = "arsoniv.plugins.gitsigns" },
	{ import = "arsoniv.plugins.telescope" },
	{ import = "arsoniv.plugins.lazydev" },
	{ import = "arsoniv.plugins.lsp" },
	{ import = "arsoniv.plugins.conform" },
	{ import = "arsoniv.plugins.blinkcmp" },
	{ import = "arsoniv.plugins.ui" },
	{ import = "arsoniv.plugins.lualine" },
	{ import = "arsoniv.plugins.todo-comments" },
	{ "arsoniv/axen-treesitter" },
	{ import = "arsoniv.plugins.treesitter" },
	{ "nvim-treesitter/playground", event = "BufReadPost" },
	{ import = "arsoniv.plugins.copilot" },
	{ import = "arsoniv.plugins.sidekick" },
}, {
	checker = { enabled = false },
	ui = {
		show = { startup = false },
	},
	change_detection = {
		notify = false,
	},
})
