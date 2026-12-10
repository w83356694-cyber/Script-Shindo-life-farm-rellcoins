--[[
Shindo AFK + Auto Claim + Anti-Kick
Target: Shindo Life 2 (Roblox Mobile)
Executor: Delta (Mobile)
]]

local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ============ CONFIG ============
local PRIVATE_SERVER_ID = "FILL_PRIVATE_SERVER_CODE"  -- كود السيرفر الخاص بك
local PLACE_ID = 4616652839                           -- PlaceId بتاع شيندو
local CLAIM_BUTTON_NAME = "Claim"                     -- اسم زرار الـ RJ
local AUTO_RECONNECT = true                           -- لو اطردك يرجع تاني أوتوماتيك
-- =================================

-- 1. نظام الحماية (Anti-Kick)
local mt = getrawmetatable(game)
local old_namecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if method == "Kick" and self == LocalPlayer then
        print("[Anti-Kick] تم منع محاولة الطرد!")
        return nil
    end
    return old_namecall(self, ...)
end)
setreadonly(mt, true)

-- 2. لو اطردك بالغصب (Anti-Disconnect / Auto-Rejoin)
game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(State)
    if State == Enum.TeleportState.Started then
        -- ممكن تضيف إعادة اتصال هنا لو حبيت
    end
end)

LocalPlayer.AncestryChanged:Connect(function(_, parent)
    if not parent and AUTO_RECONNECT then
        task.wait(2)
        TeleportService:TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {LocalPlayer})
    end
end)

-- 3. الدخول للسيرفر الخاص
if PRIVATE_SERVER_ID ~= "FILL_PRIVATE_SERVER_CODE" then
    pcall(function()
        TeleportService:TeleportToPrivateServer(PLACE_ID, PRIVATE_SERVER_ID, {LocalPlayer})
    end)
end

-- 4. منع الطرد بسبب الخمول (Anti-AFK للموبايل)
local vu = game:GetService("VirtualUser")
LocalPlayer.Idled:Connect(function()
    vu:CaptureController()
    vu:ClickButton2(Vector2.new())
end)

-- 5. البحث عن زرار الـ Claim والضغط عليه
local function findClaimButton()
    -- البحث في واجهة اللعبة (PlayerGui)
    for _, gui in pairs(LocalPlayer:WaitForChild("PlayerGui"):GetDescendants()) do
        if gui:IsA("TextButton") or gui:IsA("ImageButton") then
            if gui.Name:lower():find(CLAIM_BUTTON_NAME:lower()) and gui.Visible then
                return gui
            end
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(0.5) do
        local btn = findClaimButton()
        if btn then
            pcall(function()
                -- محاكاة اللمس (مناسب للموبايل)
                if firesignal then
                    firesignal(btn.MouseButton1Click)
                elseif firetouchinterest then
                    firetouchinterest(btn, Vector3.new(), 1)
                    task.wait(0.05)
                    firetouchinterest(btn, Vector3.new(), 0)
                else
                    btn:Click()
                end
                print("[AFK] تم جمع الـ RJ")
            end)
        end
    end
end)

print("[AFK] السكريبت شغال. Anti-Kick مفعل.")
