--[[
Shindo Kage Farm + Auto Rejoin
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ============ CONFIG ============
local PRIVATE_SERVER_ID = "FILL_PRIVATE_SERVER_CODE" -- حط كود سيرفرك هنا
local PLACE_ID = 4616652839
local REJOIN_DELAY = 120 -- 120 ثانية (دقيقتين)
local isRunning = false
-- =================================

local Window = Rayfield:CreateWindow({
   Name = "Shindo Kage Farm",
   LoadingTitle = "جاري تحميل السكريبت...",
   LoadingSubtitle = "by VANTA",
   ConfigurationSaving = {
      Enabled = false,
      FolderName = nil, -- Create a custom folder for your hub/game
      FileName = "ShindoConfig"
   },
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- دالة دخول السيرفر
local function joinServer()
    if PRIVATE_SERVER_ID ~= "FILL_PRIVATE_SERVER_CODE" then
        pcall(function()
            game:GetService("TeleportService"):TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {game.Players.LocalPlayer})
        end)
    else
        Rayfield:Notify({
            Title = "تنبيه",
            Content = "مافيش ID للسيرفر الخاص! حطه في الكود.",
            Duration = 5,
            Image = 4483362458,
        })
    end
end

-- دالة اختيار الكيج واستلام الـ RJ
local function claimKage()
    -- هتغير الأسماء دي لو اللعبة مغيراها
    pcall(function()
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseKage")
        if remote then remote:FireServer("Kage") end
    end)
    
    task.wait(3)
    
    pcall(function()
        local claimRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ClaimReward")
        if claimRemote then claimRemote:FireServer() end
    end)
end

-- دالة إعادة الاتصال
local function autoRejoin()
    Rayfield:Notify({
        Title = "تم",
        Content = "استلمت الكوينز، جاري إعادة الدخول...",
        Duration = 3,
        Image = 4483362458,
    })
    task.wait(2)
    game:GetService("TeleportService"):TeleportToPlaceInstance(PLACE_ID, game.JobId, game.Players.LocalPlayer)
end

-- زرار التشغيل
FarmTab:CreateToggle({
   Name = "تشغيل الـ Kage Farm",
   CurrentValue = false,
   Flag = "AutoFarmToggle",
   Callback = function(Value)
       isRunning = Value
       if isRunning then
           task.spawn(function()
               while isRunning do
                   claimKage()
                   task.wait(5)
                   autoRejoin()
                   task.wait(REJOIN_DELAY)
               end
           end)
       end
   end,
})

-- زرار الدخول
FarmTab:CreateButton({
   Name = "دخول السيرفر الخاص",
   Callback = function()
       joinServer()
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

Rayfield:Notify({
   Title = "VANTA",
   Content = "تم تحميل سكريبت الشيندو بنجاح",
   Duration = 5,
   Image = 4483362458,
})
