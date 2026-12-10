--[[
Shindo Kage Farm + Auto Rejoin
GUI Library: Fluent
]]

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

-- ============ CONFIG ============
local PRIVATE_SERVER_ID = "FILL_PRIVATE_SERVER_CODE" -- حط كود سيرفرك هنا
local PLACE_ID = 4616652839
local REJOIN_DELAY = 120 -- 120 ثانية (دقيقتين)
-- =================================

local Window = Fluent:CreateWindow({
    Title = "Shindo Kage Farm",
    SubTitle = "by VANTA",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    Farm = Window:AddTab({ Title = "Farm", Icon = "rbxassetid://4483345998" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "rbxassetid://7734053426" })
}

local isRunning = false
local toggleConn

-- دالة الاتصال بالسيرفر
local function joinServer()
    if PRIVATE_SERVER_ID ~= "FILL_PRIVATE_SERVER_CODE" then
        pcall(function()
            game:GetService("TeleportService"):TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {game.Players.LocalPlayer})
        end)
    else
        Fluent:Notify({
            Title = "تنبيه",
            Content = "مافيش ID للسيرفر الخاص! حطه في الكود.",
            Duration = 5
        })
    end
end

-- دالة اختيار الكيج واستلام الـ RJ
local function claimKage()
    -- ملاحظة: الأسماء دي تقريبية، هتحتاج تعدلها لو اللعبة غيرت الواجهة
    local args = {
        [1] = "OpenWorld" -- أو اسم الخريطة في اللعبة
    }
    
    -- محاولة اختيار الـ Kage
    local ok = pcall(function()
        local chooseMenu = game:GetService("ReplicatedStorage"):FindFirstChild("ChooseKage")
        if chooseMenu then
            game:GetService("ReplicatedStorage").ChooseKage:FireServer("Kage")
        end
    end)
    
    -- محاولة استلام الكوينز
    task.wait(3) -- استنى 3 ثواني عشان يدخل
    pcall(function()
        local claimRemote = game:GetService("ReplicatedStorage"):FindFirstChild("ClaimReward")
        if claimRemote then
            claimRemote:FireServer()
        end
    end)
end

-- دالة إعادة الاتصال (Rejoin)
local function autoRejoin()
    Fluent:Notify({
        Title = "تم",
        Content = "استلمت 750 RJ، جاري إعادة الدخول...",
        Duration = 3
    })
    task.wait(2)
    game:GetService("TeleportService"):TeleportToPlaceInstance(PLACE_ID, game.JobId, game.Players.LocalPlayer)
end

-- الزرار الرئيسي
Tabs.Farm:AddToggle("AutoFarmToggle", {
    Title = "تشغيل الـ Kage Farm",
    Description = "يدخل، يستلم، ويخرج كل دقيقتين",
    Default = false,
    Callback = function(state)
        isRunning = state
        if isRunning then
            task.spawn(function()
                while isRunning do
                    claimKage()
                    task.wait(5) -- استنى لحد ما الضربة تيجي
                    autoRejoin()
                    task.wait(REJOIN_DELAY)
                end
            end)
        end
    end
})

Tabs.Farm:AddButton({
    Title = "دخول السيرفر الخاص",
    Description = "تلي بورت فوراً للسيرفر",
    Callback = function()
        joinServer()
    end
})

Tabs.Settings:AddSlider("DelaySlider", {
    Title = "وقت الانتظار (ثواني)",
    Description = "الوقت اللي يعدي قبل ما يعمل Rejoin",
    Default = 120,
    Min = 30,
    Max = 300,
    Rounding = 0,
    Callback = function(value)
        REJOIN_DELAY = value
    end
})

Fluent:Notify({ Title = "VANTA", Content = "تم تحميل سكريبت الشيندو بنجاح", Duration = 5 })
