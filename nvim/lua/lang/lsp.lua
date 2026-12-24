vim.pack.add({
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim" }, -- npm required
    { src = "https://github.com/b0o/SchemaStore.nvim" },              --json scheme
})
-- ------------------------------------------------------------------------------
-- LSP自動インストール設定
-- ------------------------------------------------------------------------------
-- MasonではLSPの自動インストールだけを行うようにする。
-- lspをMasonでインストールせず、システム側などでインストールする場合は不要。
require("mason").setup({ ui = { border = "rounded" } })
require("mason-lspconfig").setup({
    --インストールするサーバリスト
    ensure_installed = {
        "lua_ls",        -- lua
        "pylsp",         -- python
        "clangd",        -- c, cpp
        "jdtls",         -- java
        "rust_analyzer", -- rustaceanivmで必須。nvim-lsp-configでは設定しない
        "gopls",         -- go
        "html",          -- html
        "cssls",         -- css
        "bashls",        -- bash, sh, zsh...
        "openscad_lsp",  -- openscad
        -- データ記述系
        "jsonls",        -- json, jsonc
        "lemminx",       -- xml
        "marksman",      -- markdown
        "yamlls",        -- yaml
        "tombi",         -- toml
        -- tool系
        "neocmake",      -- cmake (neocmakelsp)
        "autotools_ls",  -- makefile
        "dockerls",      -- dockerfile
        "ansiblels",     -- ansisble
        "terraformls",   -- terafform
        "sqls",
    },
    automatic_enable = false,
    automatic_installation = true,
})

-- ------------------------------------------------------------------------------
-- サーバごとの設定を定義
-- ------------------------------------------------------------------------------
local server_opts = {
    -- lua
    lua_ls = {
        settings = {
            Lua = {
                runtime = {
                    version = "LuaJIT",
                },
                diagnostics = {
                    globals = { "vim", "use", "hl" },
                },
                workspace = {
                    -- 全プラグインの lua/ を library に入れると lua_ls の索引が重くなるため、
                    -- Neovim 組み込み runtime と Hypr stubs だけに絞る
                    library = {
                        vim.fn.expand("$VIMRUNTIME/lua"),
                        -- よく使うプラグインAPIの補完用
                        vim.fn.stdpath("data") .. "/site/pack/core/opt/plenary.nvim/lua",
                        "/usr/share/hypr/stubs",
                    },
                    checkThirdParty = false,
                    maxPreload = 200,
                    preloadFileSize = 200,
                },
                completion = {
                    callSnippet = "Replace",
                },
                doc = {
                    privateName = { "^_" },
                },
                hint = {
                    enable = true,
                    setType = false,
                    paramType = true,
                    paramName = "Disable",
                    semicolon = "Disable",
                    arrayIndex = "Disable",
                },
            },
        },
    },
    -- python
    pylsp = {
        settings = {
            pylsp = {
                plugins = {
                    -- フォーマットは conform + black に統一する
                    autopep8 = { enabled = false },
                    yapf = { enabled = false },
                },
            },
        },
    },
    -- clangd
    clangd = {},
    -- cmake
    neocmake = {},
    -- makefile
    autotools_ls = {},
    -- java
    jdtls = {},
    -- go
    gopls = {
        settings = {
            gopls = {
                gofumpt = true,
                completeUnimported = true, -- 未importのパッケージも補完候補に出す(デフォルトtrue)
            }
        },
        -- gopls は textDocument/willSaveWaitUntil 非対応なので、
        -- 保存時の import 整理は Neovim 側から source.organizeImports を叩く
        on_attach = function(client, bufnr)
            local group = vim.api.nvim_create_augroup("gopls_organize_imports", { clear = false })
            -- LSP 再起動などで on_attach が再実行されても二重登録しないようにする
            vim.api.nvim_clear_autocmds({ group = group, buf = bufnr })
            vim.api.nvim_create_autocmd("BufWritePre", {
                group = group,
                buf = bufnr,
                callback = function()
                    local params = {
                        textDocument = vim.lsp.util.make_text_document_params(bufnr),
                        -- organizeImports は range を使わないので空 range で十分
                        range = {
                            start = { line = 0, character = 0 },
                            ["end"] = { line = 0, character = 0 },
                        },
                        context = { only = { "source.organizeImports" } },
                    }
                    local res, err = client:request_sync("textDocument/codeAction", params, 2000, bufnr)
                    if not res or res.err then
                        vim.notify_once(
                            "gopls organizeImports failed: " .. tostring(err or (res and res.err)),
                            vim.log.levels.WARN
                        )
                        return
                    end
                    for _, action in ipairs(res.result or {}) do
                        if action.edit then
                            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                        end
                    end
                end,
            })
        end,
    },
    -- html
    html = {},
    -- css
    cssls = {
        settings = {
            css = {
                lint = { unknownAtRules = "ignore" }
            },
        }
    },
    -- javascript
    -- lwc_ls = {},
    -- bash
    bashls = {
        filetypes = { "sh", "bash", "zsh" }, -- 必要に応じて "zsh" などを追加
    },
    -- openscad
    openscad_lsp = {},
    -- データ記述系
    -- json
    jsonls = {
        settings = {
            json = {
                schemes = require("schemastore").json.schemas(),
                validate = { enable = true },
            }
        }
    },
    -- xml
    lemminx = {},
    -- markdown
    marksman = {},
    -- yaml
    yamlls = {},
    -- toml
    tombi = {},
    -- ツール系
    -- docker
    dockerls = {},
    -- terraform
    terraformls = {},
    -- ansible
    ansiblels = {},
    -- sql
    sqls = {},
}

-- ------------------------------------------------------------------------------
-- 共通設定定義
-- ------------------------------------------------------------------------------
local icons = require("assets.icons")
local opts = {
    -- capability共通設定
    capabilities = {
        textDocument = {
            completion = {
                completionItem = {
                    snippetSupport = true,
                },
            },
            foldingRange = {
                dynamicRegistration = false,
                lineFoldingOnly = true,
            },
            formatting = {
                dynamicRegistration = true, -- lsp側でフォーマッタを自動で設定するかどうか
            },
        },
        -- TODO これなんだっけ
        workspace = {
            fileOperations = {
                didRename = true,
                willRename = true,
            },
        },
    },
    -- コード診断設定
    diagnostics = {
        underline = true,
        update_in_insert = false,
        virtual_text = false,
        -- virtual_text = {
        -- spacing = 4,
        -- source = "if_many",
        -- virt_text_pos = 'right_align'
        -- -- prefix = "●",
        -- },
        severity_sort = true,
        signs = {
            text = {
                [vim.diagnostic.severity.ERROR] = icons.status.error.icon,
                [vim.diagnostic.severity.WARN] = icons.status.warn.icon,
                [vim.diagnostic.severity.HINT] = icons.operation.hint.icon,
                [vim.diagnostic.severity.INFO] = icons.status.info.icon,
            },
        },
        float = { border = "rounded" },
    },
    -- ヒント設定
    -- Neovim >= 0.10.0 の組み込み inlay hints を有効化
    -- LSP サーバ側でも適切に設定する必要がある
    inlay_hints = {
        enabled = true,
        exclude = {}, -- filetypes for which you don't want to enable inlay hints
    },
    -- コードレンズ設定
    -- Neovim >= 0.10.0 の組み込み code lenses を有効化
    -- LSP サーバ側でも適切に設定する必要がある
    codelens = {
        --enabled = true,
        enabled = false,
    },
}

-- ------------------------------------------------------------------------------
-- キーマップ設定(LSPAttachイベント発火時)
-- ------------------------------------------------------------------------------
local function map(buf, mode, lhs, cmd, desc)
    -- コマンド文字列は<cmd>luaで実行し、関数はそのままマップする
    local rhs = type(cmd) == "function" and cmd or ("<cmd>lua " .. cmd .. "<CR>")
    local opt = {
        buf = buf,
        silent = true,
        desc = desc or (type(cmd) == "function" and "<function>" or cmd), --descを指定しなかった場合はマップ対象のコマンドにする
    }
    vim.keymap.set(mode, lhs, rhs, opt)
end

-- 診断へ移動し、移動先の診断をフローティング表示する(goto_next/goto_prev相当)
local function jump_diagnostic(count)
    vim.diagnostic.jump({
        count = count,
        on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
        end,
    })
end

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(e)
        local prefix = "<leader>L"
        local desc_prefix_lsp = "LSP: "
        local desc_prefix_diagnostics = "DIAGNOSTICS: "
        -- ジャンプ系
        map(e.buf, "n", "K", "vim.lsp.buf.hover({border='rounded',max_width=100})", desc_prefix_lsp .. "シンボルの情報を表示")
        map(e.buf, "n", prefix .. "d", "vim.lsp.buf.definition()", desc_prefix_lsp .. "定義元へジャンプ")
        map(e.buf, "n", prefix .. "t", "vim.lsp.buf.type_definition()", desc_prefix_lsp .. "型定義へジャンプ")
        -- map(e.buf, "n", prefix .. "D", "vim.lsp.buf.declaration()", "宣言元へジャンプ()") desc_prefix .. --多くのLSPでは未定義なので基本definition()を使えばいい
        -- 一覧系
        map(e.buf, "n", prefix .. "r", "vim.lsp.buf.references()", desc_prefix_lsp .. "参照を一覧表示")
        map(e.buf, "n", prefix .. "i", "vim.lsp.buf.implementation()", desc_prefix_lsp .. "実装を一覧表示")
        -- アクション系
        map(e.buf, "n", prefix .. "n", "vim.lsp.buf.rename()", desc_prefix_lsp .. "リネーム")
        map(e.buf, "n", prefix .. "a", "vim.lsp.buf.code_action()", desc_prefix_lsp .. "コードアクションを実行")
        -- コード診断系 :h vim-diagnostic
        map(e.buf, "n", prefix .. "e", "vim.diagnostic.open_float()", desc_prefix_diagnostics .. "コード診断を開く")
        map(e.buf, "n", prefix .. "]", function() jump_diagnostic(1) end, desc_prefix_diagnostics .. "次のコード診断へジャンプ")
        map(e.buf, "n", prefix .. "[", function() jump_diagnostic(-1) end, desc_prefix_diagnostics .. "前のコード診断へジャンプ")
    end,
})

-- ------------------------------------------------------------------------------
-- inlayhint設定(LSPAttachイベント発火時)
-- ------------------------------------------------------------------------------
if opts.inlay_hints.enabled then
    vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(e)
            local buffer = e.buf ---@type number
            -- local client = vim.lsp.get_client_by_id(e.data.client_id)
            if
                vim.api.nvim_buf_is_valid(buffer)
                and vim.bo[buffer].buftype == ""
                and not vim.tbl_contains(opts.inlay_hints.exclude, vim.bo[buffer].filetype)
            then
                vim.lsp.inlay_hint.enable(true, { bufnr = buffer })
            end
        end,
    })
end

-- ------------------------------------------------------------------------------
-- inlayhint設定(LSPAttachイベント発火時)
-- ------------------------------------------------------------------------------
if opts.codelens.enabled then
    vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(e)
            local buffer = e.buf ---@type number
            vim.lsp.codelens.enable(true, { bufnr = buffer })
            --vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "InsertLeave" }, {
            vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave" }, {
                buf = buffer,
                callback = function()
                    vim.lsp.codelens.enable(true)
                end
            })
        end,
    })
end

-- ------------------------------------------------------------------------------
-- コード診断設定
-- ------------------------------------------------------------------------------
vim.diagnostic.config(vim.deepcopy(opts.diagnostics))

-- ------------------------------------------------------------------------------
-- サーバ個別設定を適用してLSP有効化
-- ------------------------------------------------------------------------------
for name, opt in pairs(server_opts) do
    local config = vim.deepcopy(opt)
    local capabilities = vim.tbl_deep_extend( --capability設定をマージ
        "force",
        vim.lsp.protocol.make_client_capabilities(),
        require("blink.cmp").get_lsp_capabilities() or {}, -- blink.cmpのキャパビリティ
        opts.capabilities,
        opt.capabilities or {}                             -- サーバ個別のcapability設定
    )
    config.capabilities = capabilities
    -- setup実行
    vim.lsp.config(name, config)
    vim.lsp.enable(name)
    -- vim.notify("lsp["..server_name.."]を有効化したよ")
end
