return {
	{
		"webhooked/kanso.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			transparent = true,
			colors = {
				theme = {
					all = {
						ui = {
							bg_gutter = "none",
						},
					},
				},
			},
		},
	},
	{
		"LazyVim/LazyVim",
		opts = {
			-- Pearl is a light theme; set background first so other plugins pick light colors too
			colorscheme = function()
				vim.o.background = "light"
				vim.cmd.colorscheme("kanso-pearl")
			end,
		},
	},
}
