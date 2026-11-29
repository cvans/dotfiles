return {
	{
		"loctvl842/monokai-pro.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			filter = "ristretto",
			transparent_background = true,
			-- transparent_background only clears the editor; also clear the sidebar
			-- and floats so the explorer and pickers don't show dark patches.
			override_scheme = function(scheme)
				scheme.sideBar.background = "NONE"
				scheme.sideBarSectionHeader.background = "NONE"
				return scheme
			end,
			override = function()
				return {
					NormalFloat = { bg = "NONE" },
					Directory = { bg = "NONE" }, -- folder names in the explorer
				}
			end,
		},
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = "monokai-pro" },
	},
}
