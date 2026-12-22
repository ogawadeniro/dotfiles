vim.pack.add({
    { src = "https://github.com/ogawadeniro/nvim-typing" },
    { src = "https://github.com/ogawadeniro/rfc-browser" },
})

require("rfc-browser").setup({
    show_footer = false,
})
