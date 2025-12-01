return {
	"zbirenbaum/copilot.lua",
	requires = {
		"copilotlsp-nvim/copilot-lsp",
	},
	cmd = "Copilot",
	event = "InsertEnter",
	config = function()
		local copilot = require("copilot")
		copilot.setup({
			panel = {
				enabled = false,
			},
			suggestion = {
				enabled = true,
				auto_trigger = true,
				hide_during_completion = true,
				debounce = 75,
				trigger_on_accept = true,
				keymap = {
					accept = "<C-l>",
				},
			},
		})

		vim.keymap.set("i", "<C-l>", function()
			local suggestion = require("copilot.suggestion")
			if suggestion.is_visible() then
				suggestion.accept()
			else
				return ""
			end
		end, { expr = false, noremap = true, silent = true })
	end,
}
