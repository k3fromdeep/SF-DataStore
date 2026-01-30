--[[
    [SF-DataCore MockStore]
    Mimics DataStoreService for local Studio testing or when API is down.
    Data is lost when the server closes.
]]

local MockStore = {}
MockStore.__index = MockStore

local _storage = {} -- Global storage for the session

function MockStore.new()
    return setmetatable({}, MockStore)
end

function MockStore:UpdateAsync(key, transformFunction)
    if not transformFunction then return nil end
    
    local current = _storage[key]
    local success, result = pcall(transformFunction, current)
    
    if success then
        _storage[key] = result
        return result
    else
        warn("[MockStore] UpdateAsync Error: " .. tostring(result))
        return nil
    end
end

function MockStore:GetAsync(key)
    return _storage[key]
end

function MockStore:SetAsync(key, value)
    _storage[key] = value
end

function MockStore:RemoveAsync(key)
    _storage[key] = nil
end

return MockStore
