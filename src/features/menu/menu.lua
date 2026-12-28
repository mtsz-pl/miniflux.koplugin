local _ = require('gettext')

local Menu = {}

---Build the main menu entry for the Miniflux plugin
---@param plugin Miniflux The main plugin instance
---@return table menu_item KOReader menu item
function Menu.build(plugin)
    return {
        text = _('Miniflux'),
        callback = function()
            plugin.browser:open()
        end,
    }
end

return Menu
