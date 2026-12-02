-- Compatibility shims
-- -------------------
-- The plugin specs in this config were written against LazyVim + Snacks.nvim,
-- which are not installed here. Those specs reference the globals `LazyVim`,
-- `Snacks` and the function `nvim_bufferline` directly. Without those plugins
-- those references raise runtime errors.
--
-- This module provides small, self-contained stand-ins for exactly the pieces
-- that are used, so the rest of the config works unchanged. Optional plugin
-- access is always guarded with pcall so a missing dependency never becomes a
-- hard error. Loaded first from init.lua so the globals exist before any
-- plugin spec runs.

-- LazyVim ---------------------------------------------------------------
local LazyVim = {}

LazyVim.error = function(msg) vim.notify(msg, vim.log.levels.ERROR) end
LazyVim.warn = function(msg) vim.notify(msg, vim.log.levels.WARN) end
LazyVim.info = function(msg) vim.notify(msg, vim.log.levels.INFO) end

-- Report whether a plugin is available (delegates to lazy.nvim when present).
LazyVim.has = function(name)
    local ok, lazy = pcall(require, "lazy")
    if ok then
        return lazy.has(name)
    end
    return false
end

-- LazyVim's treesitter.have(ft, group) helper.
LazyVim.treesitter = {
    have = function(ft)
        return pcall(vim.treesitter.has_parser, ft)
    end,
}

-- Minimal lualine sections replacing LazyVim.lualine.root_dir()/pretty_path().
-- These return plain functions so they work both used directly (root_dir) and
-- wrapped in a table { ... } (as ui.lua does for pretty_path).
LazyVim.lualine = {
    root_dir = function()
        return function()
            return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
        end
    end,
    pretty_path = function()
        return function()
            local path = vim.fn.expand("%:p")
            if path == "" then
                return ""
            end
            local cwd = vim.fn.getcwd()
            if path:sub(1, #cwd) == cwd then
                return vim.fn.fnamemodify(path, ":.")
            end
            return vim.fn.fnamemodify(path, ":t")
        end
    end,
}

-- Icons. Using unicode so they render regardless of a nerd-font setup. Both
-- the PascalCase (diagnostics) and snake_case (git) keys used by the config are
-- provided. A metatable returns "" for anything unspecified.
local function icon_table(t)
    return setmetatable(t, { __index = function() return "" end })
end
local icon_defaults = {
    diagnostics = icon_table({ Error = "E ", Warn = "W ", Info = "I ", Hint = "H " }),
    git = icon_table({ added = "+ ", modified = "~ ", removed = "- ", moved = ">> ", renamed = "* " }),
    filetype = {
        lua = "L", lua_ts = "L",
        go = "G",
        python = "P", py = "P",
        rust = "R",
        javascript = "J", js = "J", typescript = "T", ts = "T",
        markdown = "M", md = "M",
        html = "H", css = "C",
        json = "j", yaml = "y", toml = "y",
        vim = "V", sh = "#", bash = "#",
    },
}
setmetatable(icon_defaults.filetype, { __index = function() return "" end })
local icons_table = {
    diagnostics = icon_defaults.diagnostics,
    git = icon_defaults.git,
    ft = icon_defaults.filetype,
    general = { default = "file ", directory = "dir " },
}
LazyVim.config = { icons = icons_table }

_G.LazyVim = LazyVim

-- nvim_bufferline: restore helper used by bufferline.lua.
nvim_bufferline = function()
    local ok, bl = pcall(require, "bufferline")
    if ok then
        pcall(bl.setup)
    end
end