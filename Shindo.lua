-- TinyTask Macro for Shindo Life (Delta Executor)
-- يقوم بتسجيل حركاتك في اللعبة وإعادتها

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Shindo TinyTask Macro",
   LoadingTitle = "Loading...",
   LoadingSubtitle = "by Assistant",
   KeySystem = false
})

local MacroTab = Window:CreateTab("Macro", 4483362458)

local isRecording = false
local isPlaying = false
local recordedEvents = {}

-- الدالة اللي تبدأ التسجيل
MacroTab:CreateButton({
   Name = "1. ابدأ التسجيل (Record)",
   Callback = function()
       isRecording = true
       recordedEvents = {}
       Rayfield:Notify({Title = "Recording", Content = "سجل حركاتك الآن...", Duration = 3})
       
       -- خدعة: نقوم بتسجيل حركات الشخصية (الضغطات)
       local UserInputService = game:GetService("UserInputService")
       local RunService = game:GetService("RunService")
       
       local startTime = tick()
       
       -- ربط التسجيل لالتقاط ضغطات الكيبورد والجويستيك
       local connection
       connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
           if not isRecording then return end
           if gameProcessed then return end
           
           table.insert(recordedEvents, {
               type = "input",
               key = input.KeyCode,
               time = tick() - startTime
           })
       end)
       
       -- سيتم إيقاف التسجيل لما تضغط الزر مرة ثانية
       task.spawn(function()
           while isRecording do
               task.wait(1)
           end
           connection:Disconnect()
           Rayfield:Notify({Title = "Stopped", Content = "تم حفظ " .. #recordedEvents .. " حركة", Duration = 3})
       end)
   end,
})

-- زر إيقاف التسجيل
MacroTab:CreateButton({
   Name = "2. أوقف التسجيل (Stop)",
   Callback = function()
       isRecording = false
   end,
})

-- دالة التشغيل
MacroTab:CreateButton({
   Name = "3. شغل الماكرو (Play)",
   Callback = function()
       if #recordedEvents == 0 then
           Rayfield:Notify({Title = "Error", Content = "لم يتم تسجيل أي شيء بعد!", Duration = 3})
           return
       end
       
       isPlaying = true
       Rayfield:Notify({Title = "Playing", Content = "جاري تشغيل الحركات...", Duration = 3})
       
       task.spawn(function()
           local VirtualUser = game:GetService("VirtualUser")
           
           for i, event in ipairs(recordedEvents) do
               if not isPlaying then break end
               
               -- تنفيذ الحركة المسجلة
               if event.type == "input" then
                   -- محاكاة ضغط الزر
                   if event.key == Enum.KeyCode.Space then
                       -- قفز
                       game.Players.LocalPlayer.Character.Humanoid.Jump = true
                   elseif event.key == Enum.KeyCode.W then
                       -- تقدم للأمام (تقريبي)
                       game.Players.LocalPlayer.Character.Humanoid:MoveTo(game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, 0, -5))
                   end
               end
               
               -- الانتظار حسب الوقت المسجل
               local nextEventTime = (recordedEvents[i + 1] and recordedEvents[i + 1].time) or event.time
               task.wait(nextEventTime - event.time)
           end
           
           isPlaying = false
           Rayfield:Notify({Title = "Done", Content = "انتهى الماكرو!", Duration = 3})
       end)
   end,
})

-- زر إيقاف التشغيل
MacroTab:CreateButton({
   Name = "4. أوقف التشغيل (Cancel Play)",
   Callback = function()
       isPlaying = false
       Rayfield:Notify({Title = "Stopped", Content = "تم إيقاف الماكرو", Duration = 3})
   end,
})
