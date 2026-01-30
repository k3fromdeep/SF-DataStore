# SF-DataCore v1.0.0
**"The Fortress for Your Data"**
*Built by Script Foundry*

## 📦 Installation
1.  Place the `SF_DataCore` folder into **ServerScriptService**.
2.  Enable **API Services** in Roblox Studio (Game Settings > Security > Enable Studio Access to API Services).
    *   *Note: If API Services are off, SF-DataCore will automatically use a temporary MockStore so you can still test safely.*

## 🚀 Quick Start
```lua
local ServerScriptService = game:GetService("ServerScriptService")
local DataCore = require(ServerScriptService.SF_DataCore.DataCore)

game.Players.PlayerAdded:Connect(function(player)
    -- 1. Load Profile (Automatically handles Session Locking)
    local profile = DataCore:Load(player)
    
    if profile then
        print(player.Name .. " loaded!")
        
        -- 2. Get/Set Data
        local coins = DataCore:Get(player, "Coins") or 0
        print("Coins:", coins)
        
        DataCore:Increment(player, "Coins", 100)
    else
        -- Profile is locked by another server (Protection)
        player:Kick("Profile locked. Please rejoin.")
    end
end)

game.Players.PlayerRemoving:Connect(function(player)
    -- 3. Release Lock (Auto-saves)
    DataCore:Release(player)
end)
```

## 📚 API Reference

### `DataCore:Load(player)`
Loads the player's data.
*   **Returns**: Profile object or `nil` if locked.
*   **Protection**: Checks if another server is currently writing to this key.

### `DataCore:Get(player, key)`
Matches `profile.Data[key]`. Returns nil if key doesn't exist.

### `DataCore:Set(player, key, value)`
Sets a value. Marks data as dirty for autosave.

### `DataCore:Increment(player, key, amount)`
Adds `amount` to a number value. Safe method.

### `DataCore:Save(player)`
Force saves the data without releasing the session lock.

### `DataCore:Release(player)`
Saves data and **Releases the Session Lock**. MUST be called on PlayerRemoving.

---

## ⚠️ Configuration
Edit `Config.lua` to change:
*   `AutosaveInterval` (Default: 3 minutes)
*   `SessionLockTimeout` (Default: 20 minutes)
*   `StudioSafeMode` (Default: true)
