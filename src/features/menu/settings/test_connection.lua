local Notification = require('shared/widgets/notification')
local _ = require('gettext')

-- **Test Connection Settings** - Handles connection testing to the Miniflux
-- server.
local TestConnection = {}

---Get the menu item for connection testing
---@param entries Entries Entries domain instance for connection testing
---@return table Menu item configuration
function TestConnection.getMenuItem(entries)
    return {
        text = _('Test connection'),
        keep_menu_open = true,
        callback = function()
            local result, err = entries:testConnection({
                dialogs = {
                    loading = {
                        text = _('Testing connection to Miniflux server...'),
                    },
                },
            })

            -- Show result based on API response
            if err then
                Notification:error(err.message) -- Error message from API
            else
                ---@cast result -nil
                Notification:success(_('Connection successful! Logged in as: ') .. result.username)
            end
        end,
    }
end

---Test connection with explicit server credentials
---@param server_address string Server address
---@param api_token string API token
function TestConnection.testWithCredentials(server_address, api_token)
    local MinifluxAPI = require('api/miniflux_api')
    local api = MinifluxAPI:new({
        server_address = server_address,
        api_token = api_token,
    })
    local result, err = api:getMe({
        dialogs = {
            loading = {
                text = _('Testing connection to Miniflux server...'),
            },
        },
    })
    if err then
        Notification:error(err.message)
    else
        Notification:success(_('Connection successful! Logged in as: ') .. result.username)
    end
end

return TestConnection
