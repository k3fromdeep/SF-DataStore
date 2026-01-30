--[[
    [SF-DataCore Migrations]
    Handles data schema versioning.
    
    Structure:
    [VersionString] = function(data) -> transforms data -> returns newData
]]

local Migrations = {}

-- Define your migrations here
local Processors = {
    -- Example:
    -- ["1.0.1"] = function(data)
    --     data.Coins = data.Cash -- Rename Cash to Coins
    --     data.Cash = nil
    --     return data
    -- end
}

function Migrations.Process(data, targetVersion)
    if not data.Version then return data end
    
    -- In a real implementation, we would compare data.Version vs targetVersion
    -- and run every processor in between.
    -- For v1, we just return the data as is.
    
    return data
end

return Migrations
