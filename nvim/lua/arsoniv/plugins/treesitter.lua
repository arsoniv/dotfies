return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	main = "nvim-treesitter.configs",
	opts = function(_, opts)
		---@type table<string, any>
		local parser_config = require("nvim-treesitter.parsers").get_parser_configs()
		parser_config.axenlang = {
			install_info = {
				url = "https://github.com/arsoniv/axen-treesitter.git",
				files = { "src/parser.c" },
				branch = "master",
			},
			filetype = "ax",
		}

		-- Initialize ensure_installed if it's nil
		opts.ensure_installed = opts.ensure_installed
			or {
				"bash",
				"c",
				"diff",
				"html",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"query",
				"vim",
				"vimdoc",
			}

		-- Keep other settings
		opts.auto_install = true
		opts.highlight = opts.highlight or {}
		opts.highlight.enable = true
		opts.highlight.additional_vim_regex_highlighting = { "ruby" }
		opts.indent = opts.indent or {}
		opts.indent.enable = true
		opts.indent.disable = { "ruby" }

		return opts
	end,
}
