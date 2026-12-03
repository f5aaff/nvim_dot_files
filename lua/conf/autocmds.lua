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

-- Detach ltex ("checking document ltex" popup) from markdown/TeX/text buffers.
-- ltex runs heavy LanguageTool analysis on every keystroke and shows a
-- "checking document ltex" notification. Keep marksman for hover/definition.
autocmd("LspAttach", {
    group = TheStolenGoodsGroup,
    callback = function(args)
        local ft = vim.bo[args.buf].filetype
        if ft == "markdown" or ft == "tex" or ft == "text" then
            for _, c in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
                if c.name ~= "marksman" then
                    pcall(vim.lsp.stop_client, c.id, true)
                end
            end
        end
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
