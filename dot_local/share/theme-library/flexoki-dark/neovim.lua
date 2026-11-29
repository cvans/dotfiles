return {
    {
        'kepano/flexoki-neovim',
        name = 'flexoki',
        opts = {
            -- flexoki has no transparency option; clear the Normal background instead
            highlight_groups = {
                Normal = { fg = '#CECDC3', bg = 'NONE' },
            },
        },
        config = function(_, opts)
            require('flexoki').setup(opts)
        end,
    },
    {
        "LazyVim/LazyVim",
        opts = {
            colorscheme = "flexoki-dark",
        },
    },
}
