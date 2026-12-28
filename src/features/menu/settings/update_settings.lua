local UpdateSettings = {}

---Check if it's time for an automatic update check
---@param settings MinifluxSettings Settings instance
---@return boolean True if check is due
function UpdateSettings.isUpdateCheckDue(settings)
    if not settings.auto_update_enabled then
        return false
    end

    if settings.auto_update_check_frequency == 'manual' then
        return false
    end

    local last_check = settings.auto_update_last_check
    local current_time = os.time()
    local time_diff = current_time - last_check

    local frequency_seconds = {
        daily = 24 * 60 * 60, -- 1 day
        weekly = 7 * 24 * 60 * 60, -- 7 days
        monthly = 30 * 24 * 60 * 60, -- 30 days
    }

    local required_interval = frequency_seconds[settings.auto_update_check_frequency]
    if not required_interval then
        return false
    end

    return time_diff >= required_interval
end

---Mark that an update check was performed
---@param settings MinifluxSettings Settings instance
function UpdateSettings.markUpdateCheckPerformed(settings)
    settings.auto_update_last_check = os.time()
end

return UpdateSettings
