local save_data = {}
local SAVE_FILE = "anipix_save.lua"

local function serialize_value(val, indent)
    indent = indent or ""
    local t = type(val)
    if t == "number" then
        if val ~= val or val == math.huge or val == -math.huge then
            return "0"
        end
        return tostring(val)
    elseif t == "boolean" then
        return val and "true" or "false"
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "table" then
        local parts = { "{\n" }
        local next_indent = indent .. "  "
        for k, v in pairs(val) do
            local kt = type(k)
            if kt == "string" or kt == "number" then
                local key_str = (kt == "string")
                    and string.format("[%q] = ", k)
                    or string.format("[%d] = ", k)
                parts[#parts + 1] = next_indent .. key_str .. serialize_value(v, next_indent) .. ",\n"
            end
        end
        parts[#parts + 1] = indent .. "}"
        return table.concat(parts)
    end
    return "nil"
end

function save_data.save(data)
    if type(data) ~= "table" then
        return false, "invalid_data"
    end
    local payload = "return " .. serialize_value(data) .. "\n"
    local ok, err = pcall(function()
        return love.filesystem.write(SAVE_FILE, payload)
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, nil
end

function save_data.load(defaults)
    local fallback = defaults or {}
    local info = love.filesystem.getInfo(SAVE_FILE)
    if not info then
        return fallback, false
    end
    local content, read_err = love.filesystem.read(SAVE_FILE)
    if not content then
        return fallback, false, read_err
    end
    local chunk, load_err = loadstring and loadstring(content) or load(content)
    if not chunk then
        return fallback, false, load_err
    end
    if setfenv then
        setfenv(chunk, {})
    end
    local ok, loaded = pcall(chunk)
    if not ok or type(loaded) ~= "table" then
        return fallback, false, "corrupt_save"
    end
    for k, v in pairs(defaults or {}) do
        if loaded[k] == nil then
            loaded[k] = v
        end
    end
    return loaded, true
end

function save_data.reset()
    if love.filesystem.getInfo(SAVE_FILE) then
        return love.filesystem.remove(SAVE_FILE)
    end
    return true
end

return save_data
