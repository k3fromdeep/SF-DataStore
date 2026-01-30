--[[
    ⭐ SF-DataCore v1.0.0
    "The Fortress for Your Data"
    Built by Script Foundry
    
    ===========================================================================
    
    📦 INSTALLATION
    1. Place this 'SF_DataCore' folder into 'ServerScriptService'.
    2. Enable 'API Services' in Game Settings > Security.
       (If API Services are disabled, this will run in Mock DataStore mode)
    
    ===========================================================================
    
    🚀 QUICK START
    
    local ServerScriptService = game:GetService("ServerScriptService")
    local DataCore = require(ServerScriptService.SF_DataCore.DataCore)

    game.Players.PlayerAdded:Connect(function(player)
        -- 1. Load Profile (handles Session Locking automatically)
        local profile = DataCore:Load(player)
        
        if profile then
            print(player.Name .. " loaded!")
            
            -- 2. Get/Set Data
            local coins = DataCore:Get(player, "Coins") or 0
            
            DataCore:Increment(player, "Coins", 100)
        else
            -- Locked by another server (Protection)
            player:Kick("Profile locked. Please rejoin.")
        end
    end)

    game.Players.PlayerRemoving:Connect(function(player)
        -- 3. Release Lock (Auto-saves)
        DataCore:Release(player)
    end)
    
    ===========================================================================
    
    📚 API REFERENCE
    
    [DataCore:Load(player)]
    > Loads data. Returns Profile or nil if locked.
    
    [DataCore:Get(player, key)]
    > Returns value at key.
    
    [DataCore:Set(player, key, value)]
    > Sets value at key.
    
    [DataCore:Increment(player, key, amount)]
    > Adds amount to number value.
    
    [DataCore:Release(player)]
    > Saves data and clears session lock. Call on PlayerRemoving.
    
    ===========================================================================
    
    ⚠️ CONFIGURATION
    Edit the 'Config' module in this folder to change:
    - AutosaveInterval
    - SessionLockTimeout
    - StudioSafeMode
]]

return {}
