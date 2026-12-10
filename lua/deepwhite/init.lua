local config = require 'deepwhite.config'
local M = {}

function M.setup(opts) config.setup(opts) end

function M.load(name)
    if vim.version().minor < 7 then
        vim.notify_once 'deepwhite.nvim: you must use neovim 0.7 or higher'
        return
    end
    name = name or 'deepwhite'
    local options = config.options_for(name)
    local palette = require 'deepwhite.colors'
    local colors = palette.get_colors(options)
    local groups = require('deepwhite.scheme').get_groups(colors)
    local ok, err = xpcall(function() options.on_highlights(groups, colors) end, debug.traceback)
    if not ok then error('deepwhite.nvim: on_highlights failed: ' .. tostring(err), 0) end

    -- Neovim 0.7 rejects @ capture names (including link targets) with W18.
    if vim.fn.has 'nvim-0.8' == 0 then
        for name, def in pairs(groups) do
            if name:sub(1, 1) == '@' or (def.link and def.link:sub(1, 1) == '@') then groups[name] = nil end
        end
    end

    -- Prepare user overrides before clearing the active theme, so callback errors leave it intact.
    vim.cmd [[hi clear]]
    vim.g.colors_name = name
    vim.o.background = 'light'
    vim.o.termguicolors = true

    local non_linked_groups = {}
    local linked_groups = {}

    for gname, gdef in pairs(groups) do
        if gdef.link then
            table.insert(linked_groups, { name = gname, definition = gdef })
        else
            table.insert(non_linked_groups, { name = gname, definition = gdef })
        end
    end

    for _, group in ipairs(non_linked_groups) do
        vim.api.nvim_set_hl(0, group.name, group.definition)
    end

    for _, group in ipairs(linked_groups) do
        vim.api.nvim_set_hl(0, group.name, group.definition)
    end

    if options.terminal_colors then
        for index, color in ipairs(palette.get_terminal_colors(colors)) do
            vim.g['terminal_color_' .. (index - 1)] = color
        end
    end
end

return M
