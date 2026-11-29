return {
	{
		"neanias/everforest-nvim",
		opts = {
			transparent_background_level = 1,
		},
		config = function(_, opts)
			require("everforest").setup(opts)
		end,
	},
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "everforest",
			background = "soft",
		},
	},
}
