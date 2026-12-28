local KeyValuePage = require('ui/widget/keyvaluepage')
local CheckUpdates = require('features/menu/settings/check_updates')
local CopyCss = require('features/menu/settings/copy_css')
local ExportLogs = require('features/menu/settings/export_logs')
local RadioButtonWidget = require('ui/widget/radiobuttonwidget')
local ProxyImageDownloader = require('features/menu/settings/proxy_image_downloader')
local ServerConfig = require('features/menu/settings/server_config')
local SpinWidget = require('ui/widget/spinwidget')
local UIManager = require('ui/uimanager')
local _ = require('gettext')

local SettingsView = {}

local function pick(title, options, current, on_select, on_close)
    local radio_buttons = {}
    for i, option in ipairs(options) do
        table.insert(radio_buttons, {
            {
                text = option[2],
                provider = option[1],
                checked = current == option[1],
            },
        })
    end
    UIManager:show(RadioButtonWidget:new({
        title_text = title,
        width_factor = 0.9,
        radio_buttons = radio_buttons,
        callback = function(radio)
            on_select(radio.provider)
        end,
        close_callback = on_close,
    }))
end

function SettingsView.show(settings, plugin)
    local order_names = {
        id = _('ID'),
        status = _('Status'),
        published_at = _('Published date'),
        category_title = _('Category title'),
        category_id = _('Category ID'),
    }
    local direction_names = { asc = _('Ascending'), desc = _('Descending') }
    local frequency_names = {
        manual = _('Manual only'),
        daily = _('Daily'),
        weekly = _('Weekly'),
        monthly = _('Monthly'),
    }
    local order_options = {
        { 'id', order_names.id },
        { 'status', order_names.status },
        { 'published_at', order_names.published_at },
        { 'category_title', order_names.category_title },
        { 'category_id', order_names.category_id },
    }
    local direction_options = {
        { 'asc', direction_names.asc },
        { 'desc', direction_names.desc },
    }
    local frequency_options = {
        { 'manual', frequency_names.manual },
        { 'daily', frequency_names.daily },
        { 'weekly', frequency_names.weekly },
        { 'monthly', frequency_names.monthly },
    }
    local function onoff(value)
        return value and _('ON') or _('OFF')
    end
    local function section(text)
        return { text, '', separator = true, key_bold = true }
    end

    local kv
    local showMain

    local function refreshMain()
        UIManager:close(kv)
        showMain()
    end

    showMain = function()
        local kv_pairs = {
                section(_('Connection')),
                {
                    _('Server settings'),
                    settings.server_address or '',
                    callback = function()
                        ServerConfig.showDialog(settings)
                    end,
                },
                {
                    _('Proxy Image Downloader'),
                    '',
                    callback = function()
                        ProxyImageDownloader.showDialog(settings)
                    end,
                },
                section(_('Sorting')),
                {
                    _('Sort order'),
                    order_names[settings.order] or '',
                    callback = function()
                        pick(
                            _('Sort order'),
                            order_options,
                            settings.order,
                            function(value)
                                settings.order = value
                            end,
                            refreshMain
                        )
                    end,
                },
                {
                    _('Sort direction'),
                    direction_names[settings.direction] or '',
                    callback = function()
                        pick(
                            _('Sort direction'),
                            direction_options,
                            settings.direction,
                            function(value)
                                settings.direction = value
                            end,
                            refreshMain
                        )
                    end,
                },
                {
                    _('Entries limit'),
                    tostring(settings.limit),
                    callback = function()
                        UIManager:show(SpinWidget:new({
                            title_text = _('Entries limit'),
                            value = settings.limit,
                            value_min = 1,
                            value_max = 1000,
                            value_step = 1,
                            value_hold_step = 10,
                            callback = function(spin)
                                settings.limit = spin.value
                            end,
                            close_callback = refreshMain,
                        }))
                    end,
                },
                section(_('Articles')),
                {
                    _('Include images'),
                    onoff(settings.include_images),
                    callback = function()
                        settings.include_images = not settings.include_images
                        refreshMain()
                    end,
                },
                {
                    _('Mark as read on open'),
                    onoff(settings.mark_as_read_on_open),
                    callback = function()
                        settings.mark_as_read_on_open = not settings.mark_as_read_on_open
                        refreshMain()
                    end,
                },
                section(_('Updates')),
                {
                    _('Check for Updates'),
                    '',
                    callback = function()
                        if plugin then
                            CheckUpdates.getMenuItem(plugin).callback()
                        end
                    end,
                },
                {
                    _('Enable Auto-Update'),
                    onoff(settings.auto_update_enabled),
                    callback = function()
                        settings.auto_update_enabled = not settings.auto_update_enabled
                        refreshMain()
                    end,
                },
                {
                    _('Update Frequency'),
                    frequency_names[settings.auto_update_check_frequency] or '',
                    callback = function()
                        pick(
                            _('Update Frequency'),
                            frequency_options,
                            settings.auto_update_check_frequency,
                            function(value)
                                settings.auto_update_check_frequency = value
                            end,
                            refreshMain
                        )
                    end,
                },
                {
                    _('Include Beta Releases'),
                    onoff(settings.auto_update_include_beta),
                    callback = function()
                        settings.auto_update_include_beta = not settings.auto_update_include_beta
                        refreshMain()
                    end,
                },
                section(_('Tools')),
                {
                    _('Copy miniflux.css'),
                    '',
                    callback = function()
                        CopyCss.copyCssToStyletweaks(plugin)
                    end,
                },
                {
                    _('Export Debug Logs'),
                    '',
                    callback = function()
                        ExportLogs.getMenuItem().callback()
                    end,
                },
        }
        for _, entry in ipairs(kv_pairs) do
            if type(entry) == 'table' and not entry.separator then
                entry.key_bold = false
            end
        end
        kv = KeyValuePage:new({
            title = _('Settings'),
            value_overflow_align = 'right',
            kv_pairs = kv_pairs,
        })
        UIManager:show(kv)
    end

    showMain()
end

return SettingsView
