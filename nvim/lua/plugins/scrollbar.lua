vim.pack.add({
    { src = "https://github.com/petertriho/nvim-scrollbar" },
    { src = "https://github.com/kevinhwang91/nvim-hlslens" }
})

-- event = { "BufRead", "BufNewFile" },
-- スクロールバー有効化
require("scrollbar").setup({
    set_highlights = true, -- Shared by the scrollbar and the minimap
    exclude = {            -- buffers that get no scrollbar or minimap
        buftypes = {
            "terminal",
            "nofile",
            "acwrite",
            "prompt"
        }
    },
    providers = { -- data sources, their options, and their renderers
        gitsigns = true,
    },
    marks = { -- mark types and their presentation
        Cursor = {
            text = require("assets.icons").bar[9],
        },
    },
    -- Renderer blocks
    scrollbar = {},
    minimap = {}, -- disabled by default, see the minimap documentation

    -- Floats of label mode and hover, and the glance pickers
    peek = {},
    glance = {},
})
