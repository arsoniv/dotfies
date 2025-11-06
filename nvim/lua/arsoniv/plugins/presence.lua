return {
	"andweeb/presence.nvim",
	event = "VeryLazy",
	config = function()
		require("presence").setup({
			auto_update = true,
			debounce_timeout = 10,
			enable_line_number = false,
			buttons = true,

			neovim_image_text = "yes I use neovim to edit",
			main_image = "neovim",
			log_level = nil,

			editing_text = "Editing %s",
			file_explorer_text = "Browsing %s",
			git_commit_text = "Committing changes",
			plugin_manager_text = "Managing plugins",
			reading_text = "Reading %s",
			workspace_text = "Working on %s",
			line_number_text = "Line %s",
		})
	end,
}
