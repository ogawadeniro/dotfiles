-- [ rustaceanvim設定 ]
vim.pack.add({
    {
        src = "https://github.com/mrcjkb/rustaceanvim",
        version = vim.version.range('^9')
    },

})

vim.g.rustaceanvim = {
    server = {
        on_attach = function(client, bufnr)
            -- ここにLSPアタッチ時の共通処理（キーマップなど）を記述できます
        end,
        default_settings = {
            ['rust-analyzer'] = {
                completion = {
                    autoimport = { enable = true },
                },
                cargo = {
                    allFeatures = true,
                },
                procMacro = {
                    enable = true,
                },
            },
        },
    },
}

-- [ nvim-dap設定 ]
vim.pack.add({
    { src = "https://github.com/mfussenegger/nvim-dap" },
    { src = "https://github.com/rcarriga/nvim-dap-ui" }, -- nvim-dap, nvim-nioに依存
    { src = "https://github.com/nvim-neotest/nvim-nio" }
})

local dap = require("dap")
local dapui = require("dapui")
--dap開閉設定
dap.listeners.before.attach.dapui_config = function()
    dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
    dapui.open()
end

dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
end
--dapui有効化
dapui.setup()


-- [crate設定]
vim.pack.add({
    { src = "https://github.com/saecki/crates.nvim", version = "stable" }
})
local crates = require("crates")
crates.setup(
    {
        lsp = {
            enabled = true,
            actions = true,
            completion = true,
            hover = true,
        },
        completion = {
            cmp = {
                enabled = true,
            },
            crates = {
                enabled = true,  -- disabled by default
                max_results = 8, -- The maximum number of search results to display
                min_chars = 3    -- The minimum number of charaters to type before completions begin appearing
            }
        },
    }
)
--keymap
local augrp_crate = vim.api.nvim_create_augroup("UserOpenCargo", {})
vim.api.nvim_create_autocmd({ "BufRead" }, {
    pattern = { "Cargo.toml" },
    group = augrp_crate,
    callback = function(args)
        -- Cargo.toml のバッファにだけ設定して、他バッファへ漏れないようにする
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true, buffer = args.buf })
        end

        map("n", "<leader>ct", crates.toggle, "crates.toggle")
        map("n", "<leader>cr", crates.reload, "crates.reload")

        map("n", "<leader>cv", crates.show_versions_popup, "crates.show_versions_popup")
        map("n", "<leader>cf", crates.show_features_popup, "crates.show_features_popup")
        map("n", "<leader>cd", crates.show_dependencies_popup, "crates.show_dependencies_popup")

        map("n", "<leader>cu", crates.update_crate, "crates.update_crate")
        map("v", "<leader>cu", crates.update_crates, "crates.update_crates")
        map("n", "<leader>ca", crates.update_all_crates, "crates.update_all_crates")
        map("n", "<leader>cU", crates.upgrade_crate, "crates.upgrade_crate")
        map("v", "<leader>cU", crates.upgrade_crates, "crates.upgrade_crates")
        map("n", "<leader>cA", crates.upgrade_all_crates, "crates.upgrade_all_crates")

        map("n", "<leader>cx", crates.expand_plain_crate_to_inline_table,
            "crates.expand_plain_crate_to_inline_table")
        map("n", "<leader>cX", crates.extract_crate_into_table,
            "crates.extract_crate_into_table")

        map("n", "<leader>cH", crates.open_homepage, "crates.open_homepage")
        map("n", "<leader>cR", crates.open_repository, "crates.open_repository")
        map("n", "<leader>cD", crates.open_documentation, "crates.open_documentation")
        map("n", "<leader>cC", crates.open_crates_io, "crates.open_crates_io")
        map("n", "<leader>cL", crates.open_lib_rs, "crates.open_lib_rs")
    end
})
