return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        lazy = false,
        dependencies = {
            "nvim-treesitter/nvim-treesitter-textobjects",
        },
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = {
                    "python",
                    "c",
                    "cpp",
                    "lua",
                    "markdown",
                    "markdown_inline",
                    "go",
                    "rust",
                    "bash",
                    "odin",
                    "dockerfile",
                    "yaml",
                    "matlab",
                    "typst",
                    "arduino",
                    "toml",
                    "json",
                },
                sync_install = true,
                highlight = { enable = true },
                indent = { enable = true },
            })

            require("nvim-treesitter-textobjects").setup({
                select = {
                    lookahead = true,
                },
                move = {
                    set_jumps = true,
                },
            })

            local ts_select = require("nvim-treesitter-textobjects.select")
            local select_maps = {
                af = "@function.outer",
                ["if"] = "@function.inner",
                ac = "@class.outer",
                ic = "@class.inner",
            }
            for lhs, query in pairs(select_maps) do
                vim.keymap.set({ "x", "o" }, lhs, function()
                    ts_select.select_textobject(query, "textobjects")
                end, { desc = "Select " .. query })
            end

            local ts_move = require("nvim-treesitter-textobjects.move")
            local move_next_maps = {
                ["]m"] = "@function.outer",
                ["]c"] = "@class.outer",
            }
            for lhs, query in pairs(move_next_maps) do
                vim.keymap.set({ "n", "x", "o" }, lhs, function()
                    ts_move.goto_next_start(query, "textobjects")
                end, { desc = "Next " .. query .. " start" })
            end

            local move_prev_maps = {
                ["[m"] = "@function.outer",
                ["[c"] = "@class.outer",
            }
            for lhs, query in pairs(move_prev_maps) do
                vim.keymap.set({ "n", "x", "o" }, lhs, function()
                    ts_move.goto_previous_start(query, "textobjects")
                end, { desc = "Previous " .. query .. " start" })
            end

            local group = vim.api.nvim_create_augroup("global_indent", { clear = true })
            vim.api.nvim_create_autocmd("FileType", {
                group = group,
                pattern = "*",
                callback = function(args)
                    if vim.bo[args.buf].filetype == "make" then
                        return
                    end
                    vim.opt_local.tabstop = 4
                    vim.opt_local.shiftwidth = 4
                    vim.opt_local.softtabstop = 4
                    vim.opt_local.expandtab = true
                end,
            })
        end,
    },
}
