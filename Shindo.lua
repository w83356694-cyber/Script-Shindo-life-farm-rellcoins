--[[
Shindo Kage Farm + Auto Rejoin (Fixed Error 771)
GUI Library: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ============ CONFIG ============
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
      FolderName = nil, 
      FileName = "ShindoConfig"
   },
   KeySystem = false
})

local FarmTab = Window:CreateTab("Farm", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- دالة اختيار الكيج واستلام الـ RJ
local function claimKage()
    pcall(function()
        -- هنا بيحاول يختار الكيج
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseKage")
        if remote then remote:FireServer("Kage") end
    end)
    
    task.wait(4) -- استنى 4 ثواني عشان اللعبة تسجل الاختيار
    
    pcall(function()
        -- هنا بيستلم الكوينز
        local claimRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ClaimReward")
        if claimRemote then claimRemote:FireServer() end
    end)
end

-- دالة إعادة الاتصال (محدثة عشان تتجنب 771)
local function autoRejoin()
    Rayfield:Notify({
        Title = "تم",
        Content = "جاري إعادة الدخول لنفس السيرفر...",
        Duration = 3,
        Image = 4483362458,
    })
    task.wait(2)
    
    -- السحر كله هنا: بياخد الـ JobId (كود السيرفر) ويروح عليه
    local currentJobId = game.JobId
    
    if currentJobId and currentJobId ~= "" then
        pcall(function()
            game:GetService("TeleportService"):TeleportToPlaceInstance(PLACE_ID, currentJobId, game.Players.LocalPlayer)
        end)
    else
        -- لو مفيش JobId (يعني إنت في اللوبي)، يدخلك سيرفر عادي
        pcall(function()
            game:GetService("TeleportService"):Teleport(PLACE_ID, game.Players.LocalPlayer)
        end)
    end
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

-- زرار الدخول العادي (لو إنت في اللوبي)
FarmTab:CreateButton({
   Name = "دخول اللعبة",
   Callback = function()
       pcall(function()
           game:GetService("TeleportService"):Teleport(PLACE_ID, game.Players.LocalPlayer)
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

Rayfield:Notify({
   Title = "VANTA",
   Content = "تم تحميل سكريبت الشيندو بنجاح",
   Duration = 5,
   Image = 4483362458,
})
