-- Register language filetypes before configuring LSP servers.
vim.filetype.add({
    extension = {
        ino = "cpp",
        goose = "goose",
    },
})

return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "nvimtools/none-ls.nvim",
            "jay-babu/mason-null-ls.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            local mason = require("mason")
            local mason_lspconfig = require("mason-lspconfig")
            local mason_null_ls = require("mason-null-ls")
            local cmp_nvim_lsp = require("cmp_nvim_lsp")
            local null_ls = require("null-ls")
            local builtins = null_ls.builtins

            local servers = {
                "pyright",
                "clangd",
                "gopls",
                "rust_analyzer",
                "bashls",
                "ols",
                "lua_ls",
                "docker_compose_language_service",
                "docker_language_server",
                "dockerls",
                "matlab_ls",
                "tinymist",
                "html",
                "cssls",
                "ts_ls",
                "jdtls",
                "lemminx",
                "intelephense",
            }

            local formatters_and_linters = {
                "black",
                "clang-format",
                "goimports",
                "golangci-lint",
                "shfmt",
                "odinfmt",
                "stylua",
                "prettier",
                "google_java_format",
            }

            mason.setup({
                ui = { border = "rounded" },
            })

            local capabilities = cmp_nvim_lsp.default_capabilities()
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
                callback = function(args)
                    local opts = {
                        noremap = true,
                        silent = true,
                        buffer = args.buf,
                    }

                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                    vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, opts)
                end,
            })

            -- Register the Goose compiler as a custom LSP server.
            -- Goose must be installed and available on PATH.
            vim.lsp.config("goose", {
                cmd = { "goose", "lsp" },
                filetypes = { "goose" },
                root_dir = function(bufnr, on_dir)
                    local fname = vim.api.nvim_buf_get_name(bufnr)
                    on_dir(vim.fs.root(fname, { ".git" }) or vim.fs.dirname(fname))
                end,
            })
            if vim.fn.executable("goose") == 1 then
                vim.lsp.enable("goose")
            end

            local home = vim.fn.expand("~")
            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=never",
                    "--completion-style=detailed",
                    "--header-insertion-decorators",
                    "--all-scopes-completion",
                    "--query-driver=" .. home .. "/.arduino15/packages/arduino/tools/avr-gcc/*/bin/avr-g++",
                },
                root_markers = { "compile_commands.json", ".clangd", ".git" },
            })

            vim.lsp.config("gopls", {
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                            shadow = true,
                            nilness = true,
                            unusedwrite = true,
                        },
                        staticcheck = true,
                        hints = {
                            assignVariableTypes = true,
                            compositeLiteralFields = true,
                            parameterNames = true,
                        },
                    },
                },
            })

            vim.lsp.config("ols", {
                settings = {
                    enable_format = true,
                },
            })

            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = {
                            version = "LuaJIT",
                        },
                        diagnostics = {
                            globals = { "vim" },
                        },
                        workspace = {
                            library = vim.api.nvim_get_runtime_file("", true),
                            checkThirdParty = false,
                        },
                        telemetry = {
                            enable = false,
                        },
                    },
                },
            })

            vim.lsp.config("jdtls", {
                settings = {
                    java = {
                        signatureHelp = {
                            enabled = true,
                        },
                        contentProvider = {
                            preferred = "fernflower",
                        },
                        completion = {
                            favoriteStaticMembers = {},
                            importOrder = {
                                "java",
                                "javax",
                                "org",
                                "com",
                            },
                        },
                        sources = {
                            organizeImports = {
                                starThreshold = 9999,
                                staticStarThreshold = 9999,
                            },
                        },
                        format = {
                            enabled = true,
                        },
                        saveActions = {
                            organizeImports = false,
                        },
                    },
                },
            })

            mason_lspconfig.setup({
                ensure_installed = servers,
                automatic_enable = servers,
            })

            vim.lsp.enable("tinymist")

            -- Typst formatter.
            local typstyle = builtins.formatting.stylua.with({
                name = "typstyle",
                command = "/usr/local/bin/typstyle",
                filetypes = { "typst" },
                args = {
                    "--line-width",
                    "120",
                    "--indent-width",
                    "4",
                },
            })

            -- Odin formatter.
            local odinfmt = builtins.formatting.stylua.with({
                name = "odinfmt",
                command = "odinfmt",
                filetypes = { "odin" },
                args = {
                    "-stdin",
                },
            })

            mason_null_ls.setup({
                ensure_installed = formatters_and_linters,
                automatic_installation = true,
            })

            local cached_global_php_plugin
            local function resolve_prettier_php_plugin(bufname)
                local local_mod = vim.fs.find("node_modules/@prettier/plugin-php", {
                    path = vim.fs.dirname(bufname),
                    upward = true,
                })[1]
                if local_mod then
                    local entry = local_mod .. "/src/index.mjs"
                    return (vim.uv or vim.loop).fs_stat(entry) and entry or local_mod
                end

                if cached_global_php_plugin == nil then
                    local ok, res = pcall(function()
                        return vim.system({ "npm", "root", "-g" }, { text = true }):wait()
                    end)
                    if ok and res.code == 0 and res.stdout then
                        local candidate = vim.trim(res.stdout) .. "/@prettier/plugin-php/src/index.mjs"
                        if (vim.uv or vim.loop).fs_stat(candidate) then
                            cached_global_php_plugin = candidate
                        end
                    end
                    if cached_global_php_plugin == nil then
                        local fnm_matches = vim.fn.glob(
                            vim.fn.expand(
                                "~/.local/share/fnm/node-versions/*/installation/lib/node_modules/@prettier/plugin-php/src/index.mjs"
                            ),
                            false,
                            true
                        )
                        cached_global_php_plugin = (#fnm_matches > 0 and fnm_matches[#fnm_matches]) or false
                    end
                end

                return cached_global_php_plugin or nil
            end

            null_ls.setup({
                sources = {
                    builtins.formatting.black,
                    builtins.formatting.clang_format,
                    builtins.formatting.goimports,
                    builtins.formatting.stylua,
                    builtins.formatting.shfmt,
                    builtins.diagnostics.golangci_lint,

                    -- Prettier, including PHP through @prettier/plugin-php.
                    builtins.formatting.prettier.with({
                        command = "prettier",
                        extra_args = function(params)
                            if params.ft == "php" then
                                local plugin = resolve_prettier_php_plugin(params.bufname)
                                if plugin then
                                    return { "--plugin", plugin }
                                end
                            end
                            return {}
                        end,
                        filetypes = {
                            "javascript",
                            "javascriptreact",
                            "typescript",
                            "typescriptreact",
                            "css",
                            "scss",
                            "less",
                            "html",
                            "json",
                            "jsonc",
                            "yaml",
                            "markdown",
                            "markdown.mdx",
                            "graphql",
                            "handlebars",
                            "xml",
                            "php",
                        },
                    }),

                    builtins.formatting.google_java_format,
                    typstyle,
                    odinfmt,
                },
            })

            vim.api.nvim_create_user_command("MasonInstallAll", function()
                local all = vim.list_extend(vim.deepcopy(servers), formatters_and_linters)

                vim.cmd("MasonInstall " .. table.concat(all, " "))
            end, {})

            vim.diagnostic.config({
                update_in_insert = false,
                virtual_text = false,
                signs = true,
                underline = true,
                severity_sort = true,
                float = {
                    border = "rounded",
                    source = "if_many",
                },
                jump = {
                    float = true,
                },
            })

            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename)

            -- Format the current buffer using its attached formatter.
            vim.keymap.set("n", "<leader>fm", function()
                vim.lsp.buf.format({
                    bufnr = vim.api.nvim_get_current_buf(),
                    async = false,
                })
            end, {
                noremap = true,
                silent = true,
            })

            -- Format Goose buffers on save using the Goose LSP.
            vim.api.nvim_create_autocmd("BufWritePre", {
                pattern = "*.goose",
                callback = function(args)
                    vim.lsp.buf.format({
                        bufnr = args.buf,
                        async = false,
                        filter = function(client)
                            return client.name == "goose"
                        end,
                    })
                end,
            })

            vim.keymap.set("n", "<leader>a", function()
                vim.diagnostic.setloclist()
                vim.cmd("lopen")
            end, { noremap = true, silent = true })
            vim.keymap.set("n", "[d", function()
                vim.diagnostic.jump({ count = -1, float = true })
            end, { desc = "Previous diagnostic" })
            vim.keymap.set("n", "]d", function()
                vim.diagnostic.jump({ count = 1, float = true })
            end, { desc = "Next diagnostic" })
            vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { noremap = true, silent = true })
        end,
    },
}
