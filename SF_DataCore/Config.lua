--[[
    [SF-DataCore Configuration]
    Adjust these values to tune performance and safety.
]]

return {
    -- [CORE SETTINGS]
    DataVersion = "1.0.0", -- Changing this creates a fresh data scope
    AutosaveInterval = 180, -- Seconds (3 Minutes is standard)
    SessionLockTimeout = 1200, -- 20 Minutes (Force release lock if server dead)
    
    -- [SAFETY]
    StudioSafeMode = true, -- If true, uses MockStore in Studio to prevent API calls
    IsVerbose = true, -- Print debug logs to console
    
    -- [THROTTLING]
    RequestBudgetBuffer = 10, -- Keep at least this many requests in budget
    RetryAttempts = 5, -- How many times to retry a failed save
    RetryDelay = 2, -- Seconds between retries (exponenital backoff will scale this)
}
