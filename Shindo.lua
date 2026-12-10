--[[
Shindo Kage Farm (Feinite Yield Rejoin Method)
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local TeleportService = game:GetService("TeleportService")

-- ============ CONFIG ============
local PLACE_ID = 4616652839
local REJOIN_DELAY = 170
local isRunning = false
-- =================================

local Window = Rayfield:CreateWindow({
   Name = "Shindo Kage Farm",
   LoadingTitle = "Loading Script...",
   LoadingSubtitle = "by VANTA",
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- Rejoin Function (Feinite Yield Method)
local function autoRejoin()
    Rayfield:Notify({Title = "Success", Content = "Rejoining same server...", Duration = 2})
    task.wait(2)
    
    local jobId = game.JobId
    if jobId and jobId ~= "" then
        pcall(function()
            TeleportService:TeleportToPlaceInstance(PLACE_ID, jobId, game.Players.LocalPlayer)
        end)
    else
        -- Fallback if JobId is missing
        pcall(function()
            TeleportService:Teleport(PLACE_ID, game.Players.LocalPlayer)
        end)
    end
end

local function startFarmLoop()
    coroutine.wrap(function()
        while isRunning do
            task.wait(REJOIN_DELAY)
            if isRunning then
                autoRejoin()
                task.wait(10) 
            end
        end
    end)()
end

FarmTab:CreateToggle({
   Name = "Enable Auto Rejoin",
   CurrentValue = false,
   Callback = function(Value)
       isRunning = Value
       if isRunning then
           Rayfield:Notify({Title = "Started", Content = "Timer started. Rejoining in " .. REJOIN_DELAY .. " seconds.", Duration = 3})
           startFarmLoop()
       else
           Rayfield:Notify({Title = "Stopped", Content = "Auto Rejoin disabled.", Duration = 3})
       end
   end,
})

FarmTab:CreateButton({
   Name = "Rejoin Now (Test)",
   Callback = function()
       autoRejoin()
   end,
})

SettingsTab:CreateSlider({
   Name = "Rejoin Delay (Seconds)",
   Range = {30, 300},
   Increment = 10,
   Suffix = "s",
   CurrentValue = 170,
   Callback = function(Value) 
       REJOIN_DELAY = Value 
   end,
})

Rayfield:Notify({Title = "VANTA", Content = "Script Loaded Successfully", Duration = 3})
