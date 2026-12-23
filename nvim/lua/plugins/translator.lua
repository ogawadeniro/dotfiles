vim.pack.add({
    { src = "https://github.com/ogawadeniro/nvim-translator" }
})

local deepl_env_path = vim.fn.expand("$HOME/work/scripts/deepl_env.sh")
local out = vim.fn.system({
    "bash", "-c",
    ". " .. vim.fn.shellescape(deepl_env_path) .. ' >/dev/null 2>&1 && printf "%s" "$DEEPL_API_KEY"',
})
local api_key = vim.trim(out)
local ok = vim.v.shell_error == 0
if ok and api_key ~= "" then
    vim.env.DEEPL_API_KEY = api_key
end

require('nvim-translator').setup({
    keymap = {
        { src = "en", dst = "ja", key = "<Leader>?", },
        { src = "ja", dst = "en", key = "<Leader>g?", },
    },
    client = {
        provider = "deepl",
        url = "https://api-free.deepl.com/v2/translate",
        -- api_key = api_key,
        api_key = { env = "DEEPL_API_KEY" },
    }
})
