--[[
    ⭐ SF-DataCore v1
    "The Fortress for your Data."
    
    Author: Logic (Script Foundry)
]]

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Config = require(script.Parent.Config)
local MockStore = require(script.Parent.MockStore)
local Migrations = require(script.Parent.Migrations)

local DataCore = {}
DataCore.__index = DataCore

-- [ PRIVATE ]
local GlobalStore = nil
if Config.StudioSafeMode and RunService:IsStudio() then
    GlobalStore = MockStore.new()
    print("[SF-DataCore] 🛡️ Studio Mode Active. MockStore enabled.")
else
    GlobalStore = DataStoreService:GetDataStore("SF_Core_" .. Config.DataVersion)
end

local Sessions = {} -- [Player] = {Data = {}, Meta = {}, Key = ""}

-- [ HELPER: DEEP FULL COPY ]
local function DeepCopy(orig)
    local copy = {}
    for k, v in pairs(orig) do
        if type(v) == "table" then copy[k] = DeepCopy(v) else copy[k] = v end
    end
    return copy
end

-- [ CORE LOGIC: SESSION LOCK ]
local function LoadProfile(player)
    local key = "Player_" .. player.UserId
    
    local success, result = pcall(function()
        return GlobalStore:UpdateAsync(key, function(stored)
            -- 1. Session Lock Check
            local currentJob = game.JobId
            if stored and stored.Session and stored.Session.JobId then
                if stored.Session.JobId ~= currentJob then
                    -- Check timeout
                    local lastActive = stored.Session.LastActive or 0
                    if (os.time() - lastActive) < Config.SessionLockTimeout then
                        return nil -- LOCKED
                    end
                end
            end
            
            -- 2. Initialize or Migrate
            if not stored then
                stored = {
                    Data = {}, -- User Game Data
                    Meta = {Created = os.time(), Version = Config.DataVersion},
                    Session = {}
                }
            end
            
            -- 3. Claim Lock
            stored.Session = {
                JobId = currentJob,
                LastActive = os.time(),
                IsActive = true
            }
            
            return stored
        end)
    end)
    
    if success and result then
        Sessions[player] = DeepCopy(result)
        Sessions[player].Key = key
        print("[SF-DataCore] ✅ Loaded " .. player.Name)
        return Sessions[player]
    else
        warn("[SF-DataCore] 🔒 Could not acquire lock for " .. player.Name)
        return nil
    end
end

local function SaveProfile(player, release)
    local session = Sessions[player]
    if not session then return end
    
    if release then
        session.Session.IsActive = false
        session.Session.JobId = nil
    else
        session.Session.LastActive = os.time()
    end
    
    local success, err = pcall(function()
        GlobalStore:UpdateAsync(session.Key, function(stored)
            -- Verify we still own the lock
            if stored and stored.Session.JobId ~= game.JobId and stored.Session.IsActive then
                return nil -- We lost the lock, do not overwrite
            end
            return session -- Save our local copy
        end)
    end)
    
    if success then
        if Config.IsVerbose then print("[SF-DataCore] Saved " .. player.Name) end
    else
        warn("[SF-DataCore] Save Failed: " .. tostring(err))
    end
end

-- [ PUBLIC API ]

function DataCore:Load(player)
    if Sessions[player] then return Sessions[player] end
    
    local profile = LoadProfile(player)
    if not profile then
        player:Kick("Data Protection: Session is locked by another server. Please rejoin in 2 minutes.")
    end
    return profile
end

function DataCore:Get(player, key)
    if not Sessions[player] then return nil end
    return Sessions[player].Data[key]
end

function DataCore:Set(player, key, value)
    if not Sessions[player] then return end
    Sessions[player].Data[key] = value
end

function DataCore:Increment(player, key, amount)
    if not Sessions[player] then return end
    local current = Sessions[player].Data[key] or 0
    Sessions[player].Data[key] = current + amount
end

function DataCore:Save(player)
    SaveProfile(player, false)
end

function DataCore:Release(player)
    SaveProfile(player, true)
    Sessions[player] = nil
end

-- [ LIFECYCLE ]
Players.PlayerRemoving:Connect(function(player)
    DataCore:Release(player)
end)

game:BindToClose(function()
    for player, _ in pairs(Sessions) do
        DataCore:Release(player)
    end
    task.wait(2)
end)

-- Autosave loop
task.spawn(function()
    while true do
        task.wait(Config.AutosaveInterval)
        for player, _ in pairs(Sessions) do
            SaveProfile(player, false)
        end
    end
end)

return DataCore
