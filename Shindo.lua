--[[
Shindo Rell Coin Farm (Kage -> Claim -> Rejoin Loop)
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

-- ============ CONFIG ============
local PLACE_ID = 4616652839
local REJOIN_DELAY = 170 -- 170 ثانية
local isRunning = false
-- =================================

local Window = Rayfield:CreateWindow({
   Name = "Shindo Rell Coin Farm",
   LoadingTitle = "Loading...",
   LoadingSubtitle = "by VANTA",
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- دالة اختيار الكيج واستلام الفلوس
local function claimKage()
    -- محاولة اختيار الكيج (الكود ده بيحاول يضغط الزرار أوتوماتيك)
    pcall(function()
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseKage")
        if remote then remote:FireServer("Kage") end
    end)
    
    task.wait(4) -- استنى 4 ثواني عشان يدخل السيرفر
    
    -- محاولة استلام الفلوس
    pcall(function()
        local claimRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ClaimReward")
        if claimRemote then claimRemote:FireServer() end
    end)
end

-- دالة الريجوين على نفس السيرفر
local function autoRejoin()
    Rayfield:Notify({Title = "Rejoining", Content = "Going back to same server...", Duration = 2})
    task.wait(2)
    
    -- حفظ الحالة عشان السكريبت يشتغل تاني بعد الرجوع
    getgenv().ShindoFarmActive = true
    
    pcall(function()
        -- لو الـ Executor بيدعم، ده هيشغل السكريبت تاني أوتوماتيك
        if queue_on_teleport then
            queue_on_teleport('loadstring(game:HttpGet("https://raw.githubusercontent.com/w83356694-cyber/Script-Shindo-life-farm-rellcoins/refs/heads/main/Shindo.lua"))()')
        end
        
        -- الريجوين باستخدام كود السيرفر
        TeleportService:TeleportToPrivateServer(PLACE_ID, "19fbe2", {Players.LocalPlayer})
    end)
end

-- اللوب الأساسي
local function startFarmLoop()
    coroutine.wrap(function()
        while isRunning do
            claimKage()       -- يختار ويستلم
            task.wait(5)
            autoRejoin()      -- يرجع
            task.wait(15)     -- يستنى اللعبة تفتح
            task.wait(REJOIN_DELAY) -- يستنى 170 ثانية
        end
    end)()
end

-- زرار التشغيل
FarmTab:CreateToggle({
   Name = "Enable Auto Farm",
   CurrentValue = isRunning,
   Callback = function(Value)
       isRunning = Value
       getgenv().ShindoFarmActive = Value
       
       if isRunning then
           Rayfield:Notify({Title = "Started", Content = "Farming...", Duration = 3})
           startFarmLoop()
       else
           Rayfield:Notify({Title = "Stopped", Content = "Stopped.", Duration = 3})
       end
   end,
})

-- زرار الدخول
FarmTab:CreateButton({
   Name = "Join Private Server",
   Callback = function()
       pcall(function()
           TeleportService:TeleportToPrivateServer(PLACE_ID, "19fbe2", {Players.LocalPlayer})
       end)
   end,
})

-- سلايدر الوقت
SettingsTab:CreateSlider({
   Name = "Delay (Seconds)",
   Range = {30, 300},
   Increment = 10,
   Suffix = "s",
   CurrentValue = REJOIN_DELAY,
   Callback = function(Value) 
       REJOIN_DELAY = Value 
   end,
})

-- لو السكريبت اشتغل أوتوماتيك بعد الرجوع
if isRunning then
    Rayfield:Notify({Title = "Resumed", Content = "Resuming...", Duration = 3})
    startFarmLoop()
else
    Rayfield:Notify({Title = "VANTA", Content = "Loaded.", Duration = 3})
end
