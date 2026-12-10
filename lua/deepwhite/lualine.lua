return function(name)
    local options = require('deepwhite.config').options_for(name)
    local colors = require('deepwhite.colors').get_colors(options)
    local theme = {}
    for _, mode in ipairs { 'visual', 'replace', 'inactive', 'normal', 'insert' } do
        theme[mode] = {
            a = { fg = colors.base7, bg = colors.base0, gui = 'bold' },
            b = { fg = colors.base0, bg = colors.base7 },
            c = { fg = colors.base0, bg = colors.base7 },
        }
    end
    return theme
end
