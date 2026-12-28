local _ = require('gettext')

-- Import settings components
local SettingsView = require('features/menu/settings/settings_view')

local Menu = {}

---Build the main menu structure for the Miniflux plugin
---@param plugin Miniflux The main plugin instance
---@return table menu_structure KOReader submenu structure
function Menu.build(plugin)
    return {
        text = _('Miniflux'),
        sub_item_table = {
            -- === BROWSER OPTIONS ===
            {
                text = _('Read entries'),
                help_text = _('Browse RSS entries'),
                callback = function()
                    plugin.browser:open()
                end,
            },
            {
                text = _('Sync status changes'),
                help_text = _('Sync pending changes (entries, feeds, categories)'),
                callback = function()
                    if plugin.sync_service then
                        -- Use KOReader's standard network handling (same as translate)
                        local NetworkMgr = require('ui/network/manager')
                        NetworkMgr:runWhenOnline(function()
                            -- Show sync dialog after ensuring online connectivity
                            plugin.sync_service:processAllQueues()
                        end)
                    end
                end,
            },

            {
                text = _('Settings'),
                keep_menu_open = true,
                callback = function()
                    SettingsView.show(plugin.settings, plugin)
                end,
            },

        },
    }
end

return Menu
