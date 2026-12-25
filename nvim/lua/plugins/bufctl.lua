vim.pack.add({
    { src = "https://github.com/ogawadeniro/nvim-bufctl" }
})

require("bufctl").setup({
    notifications = false,
    window = {
        position = "bottom-left"
    }
})
