return {
    {
        "folke/tokyonight.nvim",
        name = "tokyonight",
        lazy = false,
        priority = 1000,

        opts = {
            style = "night",
            transparent = true,
            terminal_colors = true,

            styles = {
                comments = { italic = false },
                keywords = { italic = false },
                functions = { italic = false },
                variables = { italic = false },
            },

            on_highlights = function(hl, c)
                local statusline_bg = c.bg_dark

                -- Statusline
                hl.StatusLine = { bg = statusline_bg, fg = c.fg }
                hl.StatusLineMode = { bg = statusline_bg, fg = c.green, bold = true }
                hl.StatusLinePath = { bg = statusline_bg, fg = c.fg }
                hl.StatusLineBranch = { bg = statusline_bg, fg = c.green }
                hl.StatusLineError = { bg = statusline_bg, fg = c.red }
                hl.StatusLineWarn = { bg = statusline_bg, fg = c.yellow }
                hl.StatusLineHint = { bg = statusline_bg, fg = c.blue }
                hl.StatusLineLines = { bg = statusline_bg, fg = c.comment }
                hl.StatusLineFileSize = { bg = statusline_bg, fg = c.comment }
                hl.StatusLineCur = { bg = statusline_bg, fg = c.green, bold = true }

                -- Transparency
                hl.Normal = { bg = "none" }
                hl.NormalNC = { bg = "none" }
                hl.SignColumn = { bg = "none" }
                hl.FoldColumn = { bg = "none" }
                hl.LineNr = { bg = "none" }
                hl.EndOfBuffer = { bg = "none" }
                hl.ColorColumn = { bg = statusline_bg }
                hl.CursorLine = { bg = "none" }
                hl.CursorColumn = { bg = "none" }

                -- Comments: italic only
                hl.Comment = { fg = c.comment, italic = false }
                hl["@comment"] = { fg = c.comment, italic = false }
                hl["@comment.documentation"] = { fg = c.comment, italic = false }

                -- Diagnostics
                hl.DiagnosticUnderlineError = { underline = true, undercurl = false, sp = c.error }
                hl.DiagnosticUnderlineWarn = { underline = true, undercurl = false, sp = c.warning }
                hl.DiagnosticUnderlineInfo = { underline = true, undercurl = false, sp = c.info }
                hl.DiagnosticUnderlineHint = { underline = true, undercurl = false, sp = c.hint }

                -- Disable italics globally
                for _, group in pairs(hl) do
                    if type(group) == "table" then
                        group.italic = false
                    end
                end

                -- Re-enable italics only for comments
                hl.Comment.italic = false
                hl["@comment"].italic = false
                hl["@comment.documentation"].italic = false
            end,
        },

        config = function(_, opts)
            vim.o.background = "dark"
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme("tokyonight-night")
        end,
    },
}
