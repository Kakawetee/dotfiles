return {
    {
        "nvim-mini/mini.nvim",
        dependencies = { "lewis6991/gitsigns.nvim" },
        config = function()
            require("mini.icons").setup()

            local statusline = require("mini.statusline")
            statusline.setup({ use_icons = true })

            -- posición como "99:1", igual que en la captura
            statusline.section_location = function()
                return "%2l:%-2v"
            end
        end,
    },
    {
        "lewis6991/gitsigns.nvim", -- rama, "~2" y marcas del margen
        opts = {
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "_" },
            },
        },
    },
}
