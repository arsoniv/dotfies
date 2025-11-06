vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.filetype.add({
	extension = {
		ax = "ax",
	},
})

vim.g.have_nerd_font = true

vim.o.number = true
vim.o.relativenumber = false

vim.o.mouse = ""

vim.o.showmode = false

vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

vim.o.breakindent = true

vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = "yes"

vim.o.updatetime = 150

vim.o.timeoutlen = 200

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.list = true
vim.opt.listchars = { trail = "·", nbsp = "␣", tab = "  " }

vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2

vim.o.inccommand = "split"

vim.o.cursorline = false

vim.o.scrolloff = 8

vim.o.confirm = true
