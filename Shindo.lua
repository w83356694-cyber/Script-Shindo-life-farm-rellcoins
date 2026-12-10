--[[
Shindo Kage Farm + Auto Rejoin (Dual Method)
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local TeleportService = game:GetService("TeleportService")

-- ============ CONFIG ============
local PLACE_ID = 4616652839
local PRIVATE_SERVER_ID = "a82597" -- كود سيرفرك الخاص الجديد
local REJOIN_DELAY = 120 -- 120 ثانية
local isRunning = false
local LOADSTRING_URL = "https://raw.githubusercontent.com/w83356694-cyber/Script-Shindo-life-farm-rellcoins/refs/heads/main/Shindo.lua" -- لينك Raw بتاعك
-- =================================

-- الحفظ عشان يشتغل لوحده بعد الدخول
if getgenv().ShindoAutoFarmEnabled then
    isRunning = true
end

local Window = Rayfield:CreateWindow({
   Name = "Shindo Kage Farm",
   LoadingTitle = "جاري تحميل السكريبت...",
   LoadingSubtitle = "by VANTA",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- دالة اختيار الكيج واستلام الكوينز
local function claimKage()
    pcall(function()
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseKage")
        if remote then remote:FireServer("Kage") end
    end)
    
    task.wait(4)
    
    pcall(function()
        local claimRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ClaimReward")
        if claimRemote then claimRemote:FireServer() end
    end)
end

-- دالة إعادة الاتصال (مزدوجة عشان تضمن الدخول)
local function autoRejoin()
    Rayfield:Notify({
        Title = "تم",
        Content = "جاري إعادة الدخول للسيرفر...",
        Duration = 2
    })
    task.wait(2)
    
    getgenv().ShindoAutoFarmEnabled = true
    
    pcall(function()
        if queue_on_teleport then
            queue_on_teleport('loadstring(game:HttpGet("' .. LOADSTRING_URL .. '"))()')
        end
        
        -- المحاولة الأولى: استخدام الـ Private Server ID
        TeleportService:TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {game.Players.LocalPlayer})
    end)
end

-- اللوب الأساسي
local function startFarmLoop()
    task.spawn(function()
        while isRunning do
            claimKage()
            task.wait(5)
            autoRejoin()
            task.wait(REJOIN_DELAY)
        end
    end)
end

-- زرار التشغيل
FarmTab:CreateToggle({
   Name = "تشغيل الـ Kage Farm",
   CurrentValue = isRunning,
   Flag = "AutoFarmToggle",
   Callback = function(Value)
       isRunning = Value
       getgenv().ShindoAutoFarmEnabled = Value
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
   CurrentValue = 120,
   Flag = "DelaySlider",
   Callback = function(Value)
       REJOIN_DELAY = Value
   end,
})

if isRunning then
    Rayfield:Notify({
        Title = "VANTA",
        Content = "تم استئناف الـ Kage Farm أوتوماتيك",
        Duration = 3
    })
    startFarmLoop()
else
    Rayfield:Notify({
        Title = "VANTA",
        Content = "تم تحميل السكريبت. فعل السويتش للبدء",
        Duration = 3
    })
end
