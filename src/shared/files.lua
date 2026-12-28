local lfs = require('libs/libkoreader-lfs')
local Error = require('shared/error')
local _ = require('gettext')
local T = require('ffi/util').template

-- **Files** - Basic file utilities for common file operations like writing,
-- directory creation, and path manipulation.
local Files = {}

-- =============================================================================
-- BASIC FILE OPERATIONS
-- =============================================================================

---Remove trailing slashes from a string
---@param s string String to remove trailing slashes from
---@return string String with trailing slashes removed
function Files.rtrimSlashes(s)
    local n = #s
    while n > 0 and s:find('^/', n) do
        n = n - 1
    end
    return s:sub(1, n)
end

---Write content to a file
---@param file_path string Path to write to
---@param content string Content to write
---@return boolean|nil success, Error|nil error
function Files.writeFile(file_path, content)
    local file, errmsg = io.open(file_path, 'w')
    if not file then
        return nil, Error.new(T(_('Failed to open file for writing: %1'), errmsg or _('unknown error')))
    end

    local success, write_errmsg = file:write(content)
    if not success then
        file:close()
        return nil, Error.new(T(_('Failed to write content: %1'), write_errmsg or _('unknown error')))
    end

    file:close()
    return true, nil
end

---Create directory if it doesn't exist
---@param dir_path string Directory path to create
---@return boolean|nil success, Error|nil error
function Files.createDirectory(dir_path)
    if not lfs.attributes(dir_path, 'mode') then
        local success = lfs.mkdir(dir_path)
        if not success then
            return nil, Error.new(_('Failed to create directory'))
        end
    end
    return true, nil
end

return Files
