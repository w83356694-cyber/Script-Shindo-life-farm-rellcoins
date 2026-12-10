--[[
Shindo Kage Farm (Timer Rejoin)
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local TeleportService = game:GetService("TeleportService")

-- ============ CONFIG ============
local PLACE_ID = 4616652839
local PRIVATE_SERVER_ID = "19fbe2" -- كود سيرفرك
local REJOIN_DELAY = 170 -- دقيقتين و 50 ثانية (170 ثانية)
local isRunning = false
-- =================================

local Window = Rayfield:CreateWindow({
   Name = "Shindo Kage Farm",
   LoadingTitle = "جاري تحميل السكريبت...",
   LoadingSubtitle = "by VANTA",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- دالة الريجوين على السيرفر الخاص
local function autoRejoin()
    Rayfield:Notify({
        Title = "تم",
        Content = "جاري إعادة الدخول للسيرفر...",
        Duration = 2
    })
    task.wait(2)
    
    pcall(function()
        TeleportService:TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {game.Players.LocalPlayer})
    end)
end

-- اللوب الأساسي (بيعتمد على الوقت)
local function startFarmLoop()
    task.spawn(function()
        while isRunning do
            -- بيستنى 170 ثانية
            task.wait(REJOIN_DELAY)
            
            -- لو السويتش لسه شغال، يعمل ريجوين
            if isRunning then
                autoRejoin()
                -- بيستنى 10 ثواني عشان اللعبة تقفل وتفتح
                task.wait(10) 
            end
        end
    end)
end

-- زرار التشغيل
FarmTab:CreateToggle({
   Name = "تشغيل الريجوين التلقائي",
   CurrentValue = false,
   Flag = "AutoFarmToggle",
   Callback = function(Value)
       isRunning = Value
       if isRunning then
           startFarmLoop()
       end
   end,
})

-- زرار الدخول للسيرفر الخاص
FarmTab:CreateButton({
   Name = "دخول السيرفر الخاص",
   Callback = function()
       pcall(function()
           TeleportService:TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {game.Players.LocalPlayer})
       end)
   end,
})

-- سلايدر الوقت
SettingsTab:CreateSlider({
   Name = "وقت الانتظار (ثواني)",
   Range = {30, 300},
   Increment = 10,
   Suffix = "s",
   CurrentValue = 170,
   Flag = "DelaySlider",
   Callback = function(Value)
       REJOIN_DELAY = Value
   end,
})

Rayfield:Notify({
   Title = "VANTA",
   Content = "تم التحميل. شغل السويتش عشان يبدأ العداد.",
   Duration = 3
})
