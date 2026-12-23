vim.pack.add({
    { src = "https://github.com/ogawadeniro/nvim-translator" }
})

require('nvim-translator').setup({
    keymap = {
        { src = "en", dst = "ja", key = "<Leader>?", },
        { src = "ja", dst = "en", key = "<Leader>g?", },
    },
    client = {
        provider = "deepl",
        url = "https://api-free.deepl.com/v2/translate",
        api_key = { env = "DEEPL_API_KEY" },
    }
})
