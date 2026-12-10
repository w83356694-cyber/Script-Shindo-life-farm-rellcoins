local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local recorded = {}
local recording = false
local playing = false
local playbackConnection = nil
local loopPlayback = false
local legitMode = true
local bodyPos, bodyGyro

-- ==========================================
-- إنشاء واجهة Rayfield
-- ==========================================
local Window = Rayfield:CreateWindow({
   Name = "TinyTask (Rayfield UI)",
   LoadingTitle = "Loading Movement Recorder...",
   LoadingSubtitle = "by Grok + Rayfield",
   KeySystem = false
})

local MainTab = Window:CreateTab("Recorder", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- ==========================================
-- وظائف التسجيل الأساسية
-- ==========================================
local function startRecording()
    if recording or playing then return end
    recorded = {}
    recording = true
    Rayfield:Notify({Title = "Recording", Content = "Started recording your movement...", Duration = 3})
end

local function stopRecording()
    if not recording then return end
    recording = false
    Rayfield:Notify({Title = "Stopped", Content = "Saved " .. #recorded .. " frames.", Duration = 3})
end

RunService.Heartbeat:Connect(function()
    if recording then
        table.insert(recorded, {time = tick(), cframe = rootPart.CFrame})
    end
end)

local function startPlayback()
    if #recorded == 0 or playing then return end
    playing = true
    humanoid.AutoRotate = false
    Rayfield:Notify({Title = "Playing", Content = "Playing back movement...", Duration = 3})

    if legitMode then
        bodyPos = Instance.new("BodyPosition")
        bodyPos.MaxForce = Vector3.new(40000, 40000, 40000)
        bodyPos.P = 12000
        bodyPos.D = 1000
        bodyPos.Parent = rootPart

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(40000, 40000, 40000)
        bodyGyro.P = 15000
        bodyGyro.D = 1000
        bodyGyro.Parent = rootPart
    end

    local playbackStart = tick()
    local startFrameTime = recorded[1].time

    playbackConnection = RunService.Heartbeat:Connect(function()
        if not playing then return end

        local elapsed = tick() - playbackStart
        local target = recorded[#recorded]

        for _, entry in ipairs(recorded) do
            if (entry.time - startFrameTime) >= elapsed then
                target = entry
                break
            end
        end

        if legitMode and bodyPos and bodyGyro then
            bodyPos.Position = target.cframe.Position
            bodyGyro.CFrame = target.cframe
        else
            rootPart.CFrame = target.cframe
        end

        if elapsed >= (recorded[#recorded].time - startFrameTime) then
            if loopPlayback then
                playbackStart = tick()
            else
                playing = false
                humanoid.AutoRotate = true
                playbackConnection:Disconnect()
                if bodyPos then bodyPos:Destroy() end
                if bodyGyro then bodyGyro:Destroy() end
                Rayfield:Notify({Title = "Finished", Content = "Playback complete.", Duration = 3})
            end
        end
    end)
end

local function stopPlayback()
    if playing then
        playing = false
        humanoid.AutoRotate = true
        if playbackConnection then playbackConnection:Disconnect() end
        if bodyPos then bodyPos:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        Rayfield:Notify({Title = "Stopped", Content = "Playback cancelled.", Duration = 3})
    end
end

-- ==========================================
-- إضافة الأزرار للواجهة
-- ==========================================
MainTab:CreateButton({
   Name = "▶ Start Recording",
   Callback = function() startRecording() end,
})

MainTab:CreateButton({
   Name = "⏹ Stop Recording",
   Callback = function() stopRecording() end,
})

MainTab:CreateButton({
   Name = "▶ Run Playback",
   Callback = function() startPlayback() end,
})

MainTab:CreateButton({
   Name = "⏹ Stop Playback",
   Callback = function() stopPlayback() end,
})

-- ==========================================
-- الإعدادات في تبويب Settings
-- ==========================================
SettingsTab:CreateToggle({
   Name = "Loop Playback",
   CurrentValue = false,
   Flag = "LoopToggle",
   Callback = function(Value)
       loopPlayback = Value
   end,
})

SettingsTab:CreateToggle({
   Name = "Legit Movement",
   CurrentValue = true,
   Flag = "LegitToggle",
   Callback = function(Value)
       legitMode = Value
   end,
})

Rayfield:Notify({Title = "Loaded", Content = "TinyTask GUI is ready!", Duration = 3})
