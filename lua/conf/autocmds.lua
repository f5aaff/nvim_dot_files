local augroup = vim.api.nvim_create_augroup
local TheStolenGoodsGroup = augroup('TheStolenGoods', {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})

function R(name)
    require("plenary.reload").reload_module(name)
end

autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({
            higroup = 'IncSearch',
            timeout = 40,
        })
    end,
})

autocmd({"BufWritePre"}, {
    group = TheStolenGoodsGroup,
    pattern = "*",
    command = [[%s/\s\+$//e]],
})

-- Markdown → PDF rebuild
autocmd("BufWritePost", {
    group = TheStolenGoodsGroup,
    pattern = "*.md",
    callback = function()
        local input = vim.fn.expand("%:p")
        if input == "" then return end

        local output = vim.fn.expand("%:p:r") .. ".pdf"

        vim.fn.jobstart({
            "pandoc",
            input,
            "--standalone",
            "--lua-filter=$HOME/.config/nvim/extra/obsidian-callouts.lua",
            "-css=$HOME/.config/nvim/extra/callouts.css",
            "-t html",
            "| weasyprint - ",
            output,
        })
    end,
})

-- ltex "check on save / exit mode" for markdown/TeX/text.
-- ltex checks on every keystroke at the server level, so instead of disabling it we
-- hide its diagnostics while typing (kills the "checking document ltex" popup) and
-- reveal them when leaving insert mode or saving, via vim.diagnostic.show().
-- ltex stays attached so its results stay fresh.
autocmd("FileType", {
    group = TheStolenGoodsGroup,
    pattern = { "markdown", "tex", "text" },
    callback = function(args)
        pcall(vim.diagnostic.hide, args.buf)
    end,
})
autocmd("ModeChanged", {
    group = TheStolenGoodsGroup,
    pattern = { "n:i", "n:v", "n:o" },
    callback = function(args)
        pcall(vim.diagnostic.hide, args.buf)
    end,
})
autocmd("ModeChanged", {
    group = TheStolenGoodsGroup,
    pattern = { "i:normal", "v:normal", "o:normal" },
    callback = function(args)
        pcall(vim.diagnostic.show, args.buf)
    end,
})
autocmd("BufWritePre", {
    group = TheStolenGoodsGroup,
    pattern = { "markdown", "tex", "text" },
    callback = function(args)
        pcall(vim.diagnostic.show, args.buf)
    end,
})

-- Tree sitter gubbins
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local ok = pcall(vim.treesitter.start, args.buf)
    if not ok then
      -- silently ignore unsupported filetypes
    end
    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
