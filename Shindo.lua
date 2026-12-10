--[[
Shindo Kage Farm + Auto Rejoin + Auto-Start Loop
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local TeleportService = game:GetService("TeleportService")

-- ============ CONFIG ============
local PLACE_ID = 4616652839
local REJOIN_DELAY = 120
local isRunning = false
local LOADSTRING_URL = "https://raw.githubusercontent.com/w83356694-cyber/Script-Shindo-life-farm-rellcoins/refs/heads/main/Shindo.lua" -- غير اللينك ده للينك Raw بتاعك
-- =================================

-- 1. نظام حفظ الحالة عشان يشتغل لوحده بعد الـ Rejoin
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

-- 2. دالة اختيار الكيج واستلام الكوينز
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

-- 3. دالة إعادة الاتصال
local function autoRejoin()
    Rayfield:Notify({
        Title = "تم",
        Content = "جاري إعادة الدخول...",
        Duration = 2
    })
    task.wait(2)
    
    -- حفظ إن السكريبت شغال عشان لما يرجع يكمل
    getgenv().ShindoAutoFarmEnabled = true
    
    local currentJobId = game.JobId
    if currentJobId and currentJobId ~= "" then
        pcall(function()
            -- لو الـ Executor بيدعم Queue on Teleport، هنخليه يشغل السكريبت تاني أوتوماتيك
            if queue_on_teleport then
                queue_on_teleport('loadstring(game:HttpGet("' .. LOADSTRING_URL .. '"))()')
            end
            TeleportService:TeleportToPlaceInstance(PLACE_ID, currentJobId, game.Players.LocalPlayer)
        end)
    else
        pcall(function()
            TeleportService:Teleport(PLACE_ID, game.Players.LocalPlayer)
        end)
    end
end

-- 4. اللوب الأساسي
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

-- 5. زرار التشغيل (مع الحفظ)
FarmTab:CreateToggle({
   Name = "تشغيل الـ Kage Farm",
   CurrentValue = isRunning, -- بيبدأ شغال لو كان متحفظ
   Flag = "AutoFarmToggle",
   Callback = function(Value)
       isRunning = Value
       getgenv().ShindoAutoFarmEnabled = Value
       if isRunning then
           startFarmLoop()
       end
   end,
})

-- 6. زرار الدخول
FarmTab:CreateButton({
   Name = "دخول اللعبة",
   Callback = function()
       pcall(function()
           TeleportService:Teleport(PLACE_ID, game.Players.LocalPlayer)
       end)
   end,
})

-- 7. سلايدر الوقت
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

-- 8. لو السكريبت اشتغل تلقائي بعد الـ Rejoin، هيبدأ اللوب لوحده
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
