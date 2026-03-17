-- สั่งหยุดการทำงานของสคริปต์ก่อนหน้านี้ทั้งหมด
_G.AutoFarm = false
_G.AutoEat = false
_G.AutoSlide = false 
_G.SlideDelay = 1 
_G.MoneyTrackerEnabled = false
if _G.StamConn then _G.StamConn:Disconnect() end
if _G.SeatFollowConnection then _G.SeatFollowConnection:Disconnect() end
task.wait(0.5)

-- [[ 🔑 ตั้งค่า Script ID เพื่อให้หยุดการทำงานเก่า ]]
_G.ScriptID = tostring(math.random(1, 999999)) .. "-" .. tostring(os.time())
local CurrentID = _G.ScriptID

-- [[ 📦 โหลด UI Library (KT_UI-V1) ]]
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kentatvv1-tech/UI-BYKENTA/refs/heads/main/KT_UI-V1"))()

-- [[ 📋 ตารางข้อมูลงานทั้งหมด ]]
local FarmData = {
    ["Strawberry"] = { Pos = CFrame.new(5963.03, 48.90, -1669.50), Item = "Strawberry", Max = 60 },
    ["Corn"]       = { Pos = CFrame.new(5126.27, 45.23, -2333.77), Item = "Corn", Max = 60 },
    ["Chilli"]     = { Pos = CFrame.new(-636.49, 13.98, -3379.23), Item = "Chilli", Max = 60 },
    ["Banana"]     = { Pos = CFrame.new(-1094.96, 128.40, 2404.25), Item = "Banana", Max = 60 },
    ["Grape"]      = { Pos = CFrame.new(5461.96, 47.30, -1208.75), Item = "Grape", Max = 60 },
    ["Coconut"]    = { Pos = CFrame.new(-2836.33, 18.67, 2199.34), Item = "Coconut", Max = 60 },
    ["Pork"]       = { Pos = CFrame.new(-555.89, 56.65, 3099.75), Item = "Pork", Max = 60 },
    ["Flower"]     = { Pos = CFrame.new(-1763.48, 128.12, 1136.96), Item = "Flower", Max = 300 },
    ["Wood"]       = { Pos = CFrame.new(2331.03, 31.06, -2533.47), Item = "Wood", Max = 60 },
    ["Grassbush"]      = { Pos = CFrame.new(-2461.35, 73.00, -1938.21), Item = "Grassbush", Max = 80 },
}

-- [[ 🕒 Configuration ]]
local Delay_CheckLoop           = 1.5
local Delay_AfterFull_BeforeReset = 11
local Delay_BeforeReset           = 4
local Delay_WalkAtMarket        = 8
local Delay_AfterSell           = 4
local Delay_WarpWait            = 3
local Max_Distance_From_Spawn   = 1000

-- [[ ตัวแปรควบคุมกลาง ]]
_G.WebhookURL = "https://discord.com/api/webhooks/1483336345844977756/mBsHJZjA3gan6HaoIlpS40Ma-ZiKX27BtB8r94EpmwDGHi5Bq-nNC38NhvYZD4Gg-HfL"
_G.MoneyTrackerEnabled = false
_G.AntiAFK = false
_G.SelectedLocation = "Spawn"
_G.SelectedFarmTarget = "None"
_G.AutoFarm = false
_G.AutoEat = false
_G.InfStamina = false

-- [[ ตัวแปรระบบฟาร์ม ]]
_G.VerifyCount = 0
_G.BotStatus = "CHECKING"
_G.PauseUIUpdate = false
_G.MyPersonalSeat = _G.MyPersonalSeat or nil
_G.SeatFollowConnection = _G.SeatFollowConnection or nil
_G.CurrentFarmTargetItem = nil

-- [[ 🎯 ตัวแปรระบบ ESP ]]
_G.ESPEnabled = false
_G.ESPShowName = true
_G.ESPShowDistance = true
_G.ESPShowBox = false
_G.ESPShowTracer = false
_G.ESPColor = Color3.new(1, 1, 1)

-- [[ ℹ️ ข้อมูลสำหรับหน้าเครดิต ]]
local UserInfo = {
    DiscordLink = "https://discord.gg/KTutXbng",
    ScriptStore = "https://www.youtube.com/@KENTAAAEIEI",
    Developer = "XEROX HUP",
    Version = "v1.1",
    UpdateLog = "📝 อัพเดตล่าสุด:\n• เพิ่มระบบควบคุม RGB\n• เพิ่มตัวเลือกปุ่ม Aimbot\n• เพิ่ม Color Picker\n• ลบ Noclip ออก",
    Support = "สำหรับการสนับสนุนและรายงานบั๊ก"
}

local targetAmountToSell = 60
local sellCFrame = CFrame.new(2862.30, 16.19, 2115.02)
local spawnPos = CFrame.new(5972.32, 48.80, -1632.06)

-- [[ 🏃 ฟังก์ชันระบบวิ่ง ]]
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")
local Player = game.Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local function getRunButton()
    local pgui = Player:FindFirstChild("PlayerGui")
    if pgui then
        local target = pgui:FindFirstChild("UIList")
        if target then target = target:FindFirstChild("MobileButton") end
        if target then target = target:FindFirstChild("List2") end
        if target then target = target:FindFirstChild("LeftShift") end
        if target then target = target:FindFirstChild("TextButton") end
        return target
    end
    return nil
end

local function triggerRun()
    if UIS.KeyboardEnabled then
        VIM:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
        task.wait(0.01)
        VIM:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
    end
    if UIS.TouchEnabled then
        local btn = getRunButton()
        if btn and btn.Visible then
            firesignal(btn.MouseButton1Click)
            firesignal(btn.Activated)
        end
    end
end

local function smartRun()
    local char = Player.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then
        if hum.WalkSpeed <= 16.1 then
            triggerRun()
        end
    end
end

-- [[ 🛠️ ระบบ Auto Slide ]]
local function getSlideButton()
    local pgui = Player:FindFirstChild("PlayerGui")
    if pgui then
        local target = pgui:FindFirstChild("UIList")
        if target then target = target:FindFirstChild("MobileButton") end
        if target then target = target:FindFirstChild("List2") end
        if target then target = target:FindFirstChild("C") end
        if target then target = target:FindFirstChild("TextButton") end
        return target
    end
    return nil
end

task.spawn(function()
    while true do
        if CurrentID ~= _G.ScriptID then break end
        if _G.AutoSlide and _G.BotStatus ~= "SELLING_START" and _G.BotStatus ~= "SELLING_IN_PROGRESS" then
            local isTyping = UIS:GetFocusedTextBox() ~= nil
            if not isTyping then
                if UIS.KeyboardEnabled then
                    pcall(function()
                        VIM:SendKeyEvent(true, Enum.KeyCode.C, false, game)
                        task.wait(0.05)
                        VIM:SendKeyEvent(false, Enum.KeyCode.C, false, game)
                    end)
                end
                local btn = getSlideButton()
                if btn and btn.Visible then
                    pcall(function()
                        firesignal(btn.MouseButton1Click)
                        firesignal(btn.Activated)
                    end)
                end
            end
            task.wait(_G.SlideDelay)
        else
            task.wait(1)
        end
    end
end)

-- [[ ฟังก์ชันสำหรับการวาร์ป ]]
local function teleportTo(cframe)
    local char = game.Players.LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = cframe
    end
end

-- [[ ฟังก์ชันหยุดถาวร ]]
local function PermanentStop()
    local player = game.Players.LocalPlayer
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")

    if hum and root then
        hum:MoveTo(root.Position)
        hum:Move(Vector3.new(0,0,0))
    end

    local remote = game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("NetworkFramework"):WaitForChild("NetworkEvent")
    local joinTimeID = player:GetAttribute("JoinTime")
    if joinTimeID then
        local args = {"invoke", tostring(joinTimeID), "BrakAutoFarm", "\002\006\215\177\235^\156\001\003\001\002\001\001\001\fSomeToken321"}
        for i = 1, 3 do
            pcall(function() remote:FireServer(unpack(args)) end)
            task.wait(0.1)
        end
    end

    local ui = player.PlayerGui:FindFirstChild("AutoFarm")
    if ui then
        for _, v in pairs(ui:GetDescendants()) do
            if v:IsA("LocalScript") or v:IsA("ModuleScript") then
                v.Disabled = true
            end
        end
        ui.Enabled = false
    end

    pcall(function()
        player.DevComputerMovementMode = Enum.DevComputerMovementMode.UserChoice
        player.DevTouchMovementMode = Enum.DevTouchMovementMode.UserChoice
    end)
    
    _G.CurrentFarmTargetItem = nil
end

-- [[ 📦 ระบบ Smart Warp แบบเก้าอี้ถาวร ]]
local function getOrPullSeat()
    if _G.MyPersonalSeat and _G.MyPersonalSeat.Parent and _G.MyPersonalSeat:IsA("Seat") then
        return _G.MyPersonalSeat
    end
    local player = game.Players.LocalPlayer
    player:RequestStreamAroundAsync(sellCFrame.Position)
    task.wait(1.5)
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Seat") and v.Occupant == nil then
            local char = player.Character
            if char and not v:IsDescendantOf(char) then
                local name = v.Name:lower()
                local isInCar = false
                local parentModel = v:FindFirstAncestorOfClass("Model")
                if parentModel then
                    local pName = parentModel.Name:lower()
                    if pName:find("car") or pName:find("vehicle") or parentModel:FindFirstChild("DriveSeat") then
                        isInCar = true
                    end
                end
                if not v:IsA("VehicleSeat") and not name:find("car") and not isInCar then
                    _G.MyPersonalSeat = v
                    return v
                end
            end
        end
    end
    return nil
end

local function warpWithPermanentSeat(goalCFrame, isManual, isFarmingWarp)
    if CurrentID ~= _G.ScriptID then return end
    if not isManual and not _G.AutoFarm then return end
    
    local char = game.Players.LocalPlayer.Character
    if not char then return end
    local root = char:WaitForChild("HumanoidRootPart")
    local humanoid = char:WaitForChild("Humanoid")
    local runService = game:GetService("RunService")
    
    local seat = getOrPullSeat()
    
    if seat then
        _G.PauseUIUpdate = true
        if _G.SeatFollowConnection then _G.SeatFollowConnection:Disconnect() end

        local animScript = char:FindFirstChild("Animate")
        if animScript then animScript.Disabled = true end

        seat.Anchored = true
        seat.CFrame = root.CFrame * CFrame.new(0, -1, 0)
        
        local sitAttempts = 0
        repeat
            if not isManual and not _G.AutoFarm then break end
            seat:Sit(humanoid)
            task.wait(0.1)
            sitAttempts = sitAttempts + 1
        until humanoid.SeatPart == seat or sitAttempts > 10
        
        if humanoid.SeatPart ~= seat then
            if not isManual and not _G.AutoFarm then
                _G.PauseUIUpdate = false
                if animScript then animScript.Disabled = false end
                return
            end
        end

        task.wait(0.2)
        seat.CFrame = goalCFrame
        task.wait(Delay_WarpWait)

        root.Anchored = true
        humanoid.Sit = false
        task.wait(0.1)

        root.CFrame = goalCFrame * CFrame.new(0, 2, 0)
        root.Velocity = Vector3.new(0, 0, 0)
        root.RotVelocity = Vector3.new(0, 0, 0)
        task.wait(0.1)

        root.Anchored = false
        if animScript then animScript.Disabled = false end

        task.spawn(function()
            task.wait(0.6)
            if isFarmingWarp and (isManual or (_G.AutoFarm and CurrentID == _G.ScriptID)) then
                smartRun()
            end
        end)

        _G.SeatFollowConnection = runService.Heartbeat:Connect(function()
            if CurrentID ~= _G.ScriptID then if _G.SeatFollowConnection then _G.SeatFollowConnection:Disconnect() end return end
            if not isManual and not _G.AutoFarm then if _G.SeatFollowConnection then _G.SeatFollowConnection:Disconnect() end return end
            
            if seat and seat.Parent and root and root.Parent then
                seat.CFrame = root.CFrame * CFrame.new(0, -10, 0)
            else
                if _G.SeatFollowConnection then _G.SeatFollowConnection:Disconnect() end
            end
        end)
        
        _G.PauseUIUpdate = false
    end
end

-- [[ 🌐 ส่วน WEBHOOK LOGIC ]]
local HttpService = game:GetService("HttpService")
local request_func = request or (http and http.request) or http_request or (syn and syn.request) or (fluxus and fluxus.request)
local lastMoney = 0

local function extractNumber(str)
    if not str or str == "" then return nil end
    local numeric = str:gsub("[%D]", "")
    return tonumber(numeric)
end

local function notify(title, desc, color)
    if not request_func or _G.WebhookURL == "" then return end
    local proxy_url = _G.WebhookURL:gsub("discord.com", "hooks.hyra.io")
    
    local data = {
        ["embeds"] = {{
            ["title"] = title,
            ["description"] = desc,
            ["color"] = color,
            ["footer"] = {["text"] = "Some Town"},
            ["timestamp"] = DateTime.now():ToIsoDate()
        }}
    }
    
    pcall(function()
        request_func({
            Url = proxy_url,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(data)
        })
    end)
end

local function getAllPossibleMoney()
    local success, res = pcall(function()
        return Player.PlayerGui.Inventory.CanvasGroup.Main.Body.Cash.Main.Amount.Text
    end)
    if success and extractNumber(res) then return extractNumber(res) end

    local sources = {Player:FindFirstChild("Backpack"), Player.Character}
    for _, src in pairs(sources) do
        if src then
            for _, item in pairs(src:GetChildren()) do
                if item.Name:find("เงิน") or item.Name:find("Cash") then
                    local num = extractNumber(item.Name)
                    if num then return num end
                end
            end
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(1) do
        if CurrentID ~= _G.ScriptID then break end
        if _G.MoneyTrackerEnabled then
            local currentMoney = getAllPossibleMoney()
            if currentMoney and lastMoney and currentMoney ~= lastMoney then
                if lastMoney ~= 0 then
                    local diff = currentMoney - lastMoney
                    if diff > 0 then
                        notify("📈 เงินเพิ่ม!", "👤: "..Player.Name.."\n💰: +"..diff.."\n💵 รวม: "..currentMoney, 65280)
                    elseif diff < 0 then
                        notify("📉 เงินลด!", "👤: "..Player.Name.."\n💸: -"..math.abs(diff).."\n💵 รวม: "..currentMoney, 16711680)
                    end
                end
                lastMoney = currentMoney
            elseif currentMoney and not lastMoney then
                lastMoney = currentMoney
            end
        end
    end
end)

-- [[ ระบบ Anti-AFK ]]
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    if _G.AntiAFK and CurrentID == _G.ScriptID then
        local camera = workspace.CurrentCamera
        camera.CFrame = camera.CFrame * CFrame.Angles(0, math.rad(0.1), 0)
    end
end)

-- ============================================================================
-- สร้าง UI ด้วย KT_UI-V1
-- ============================================================================
local WindowSize = UIS.TouchEnabled and UDim2.fromOffset(550, 550) or UDim2.fromOffset(570,450 )

local Window = Library:Window({
    Title = "XEROX HUP ",
    Desc = "AutoFarm Some Town | ใช้ปุ่ม RightShift เพื่อเปิด/ปิด UI",
    Icon = 80134707372943,
    Theme = "Dark",
    Config = {
        Keybind = Enum.KeyCode.RightShift,
        Size = WindowSize
    },
    CloseUIButton = {
        Enabled = true,
        Text = "Close"
    }
})

-- สร้างแท็บต่างๆ
local FarmTab = Window:Tab({ Title = " ฟาร์ม", Icon = "tractor" })
local TeleportTab = Window:Tab({ Title = " เทเลพอร์ต", Icon = "map-pin" })
local WebhookTab = Window:Tab({ Title = " Webhook", Icon = "webhook" })
local FixLagTab = Window:Tab({ Title = " ลดแลค", Icon = "zap" })
local SettingsTab = Window:Tab({ Title = " ตั้งค่า", Icon = "settings" })

-- ==================== แท็บ Farm ====================
FarmTab:Section({ Title = "⚠️ คำเตือน" })
FarmTab:Button({
    Title = "ข้อควรปฏิบัติ",
    Desc = "ถ้าจะเปลี่ยนงาน ให้ปิด Auto Farm เดิน 1 ก้าว แล้วเลือกงานใหม่ แล้วค่อยเปิด Auto Farm",
    Callback = function() end
})

FarmTab:Section({ Title = "เลือกงานฟาร์ม" })
FarmTab:Dropdown({
    Title = "เลือกสิ่งที่ต้องการฟาร์ม",
    List = {"Strawberry", "Corn", "Chilli", "Banana", "Grape", "Coconut", "Pork", "Flower", "Wood", "Grassbush"},
    Value = _G.SelectedFarmTarget,
    Callback = function(Value)
        _G.SelectedFarmTarget = Value
        _G.BotStatus = "CHECKING"
        _G.CurrentFarmTargetItem = nil
        if _G.AutoFarm then
            task.spawn(function() task.wait(0.1); smartRun() end)
        end
    end
})

FarmTab:Toggle({
    Title = "เปิด/ปิด Auto Farm",
    Desc = "เริ่มฟาร์มอัตโนมัติ",
    Value = _G.AutoFarm,
    Callback = function(v)
        _G.AutoFarm = v
        if not v then
            _G.BotStatus = "CHECKING"
            PermanentStop()
        else
            _G.BotStatus = "CHECKING"
            task.spawn(function() task.wait(0.5); smartRun() end)
        end
    end
})

FarmTab:Section({ Title = "ตั้งค่า Auto Slide" })
FarmTab:Toggle({
    Title = "เปิด Auto Slide",
    Desc = "กด C อัตโนมัติ (สไลด์)",
    Value = _G.AutoSlide,
    Callback = function(v) _G.AutoSlide = v end
})

FarmTab:Slider({
    Title = "ระยะห่างในการสไลด์ (วินาที)",
    Desc = "1-20 วินาที",
    Min = 1,
    Max = 20,
    Rounding = 1,
    Value = _G.SlideDelay,
    Callback = function(val)
        _G.SlideDelay = val
    end
})

-- ==================== แท็บ Teleport ====================
TeleportTab:Section({ Title = "⚠️ คำเตือน" })
TeleportTab:Button({
    Title = "ข้อควรปฏิบัติ",
    Desc = "ห้ามวาร์ปขณะ Auto Farm เปิดอยู่เด็ดขาด! ให้ปิด Auto Farm เดิน 1 ก้าว แล้วกดวาร์ป ห้ามกดซ้ำ",
    Callback = function() end
})

TeleportTab:Section({ Title = "เลือกจุดหมาย" })
TeleportTab:Dropdown({
    Title = "สถานที่",
    List = {"ร้านค้า", "ตลาดโลก", "เรเบลฟ้า", "อู่", "โรงบาล", "สถานีตำรวจ"},
    Value = _G.SelectedLocation,
    Callback = function(Value) _G.SelectedLocation = Value end
})

TeleportTab:Button({
    Title = "เทเลพอร์ตไปยังที่เลือก",
    Desc = "ต้องปิด Auto Farm ก่อนเท่านั้น",
    Callback = function()
        if _G.SelectedLocation == "ร้านค้า" then warpWithPermanentSeat(CFrame.new(3000.52, 14.63, 2278.16), true, false)
        elseif _G.SelectedLocation == "ตลาดโลก" then warpWithPermanentSeat(CFrame.new(2851.19, 14.57, 2112.10), true, false)
        elseif _G.SelectedLocation == "เรเบลฟ้า" then warpWithPermanentSeat(CFrame.new(1977.28, 14.09, 2520.64), true, false)
        elseif _G.SelectedLocation == "อู่" then warpWithPermanentSeat(CFrame.new(2832.98, 14.27, 2648.37), true, false)
        elseif _G.SelectedLocation == "โรงบาล" then warpWithPermanentSeat(CFrame.new(2803.07, 14.27, 3452.44), true, false)
        elseif _G.SelectedLocation == "สถานีตำรวจ" then warpWithPermanentSeat(CFrame.new(3522.56, 14.27, 3252.11), true, false)
        end
    end
})

-- ==================== แท็บ Webhook ====================
WebhookTab:Section({ Title = "ตั้งค่า Webhook" })
WebhookTab:Button({
    Title = "วิธีตั้งค่า Webhook",
    Desc = "เปิด Console (F9) แล้วพิมพ์: _G.WebhookURL = 'ลิงก์ของคุณ'",
    Callback = function()
        print("👉 ใส่คำสั่ง: _G.WebhookURL = 'https://discord.com/api/webhooks/...'")
    end
})

WebhookTab:Button({
    Title = "ทดสอบ Webhook",
    Desc = "กดเพื่อส่งข้อความทดสอบ (ต้องตั้งค่า URL ก่อน)",
    Callback = function()
        if _G.WebhookURL == "" then
            Window:Notify({
                Title = "Error",
                Desc = "กรุณาตั้งค่า _G.WebhookURL ใน Console",
                Time = 5
            })
            return
        end
        notify("🧪 Test Message", "Webhook ของคุณทำงานปกติ!\n👤: "..Player.Name, 16776960)
        Window:Notify({
            Title = "Success",
            Desc = "ส่งข้อความทดสอบไปที่ Discord แล้ว!",
            Time = 5
        })
    end
})

WebhookTab:Toggle({
    Title = "เปิดใช้งาน Money Tracker",
    Desc = "ติดตามการเปลี่ยนแปลงเงิน และแจ้งเตือนผ่าน Webhook",
    Value = _G.MoneyTrackerEnabled,
    Callback = function(v) _G.MoneyTrackerEnabled = v end
})

-- ==================== แท็บ Fix Lag ====================
FixLagTab:Button({
    Title = "เพิ่ม FPS (Boost FPS)",
    Desc = "ลดกราฟิก ลบเอฟเฟกต์ที่ไม่จำเป็น",
    Callback = function()
        local p = game.Players.LocalPlayer
        local lighting = game:GetService("Lighting")
        pcall(function()
            lighting.GlobalShadows = false
            lighting.Brightness = 1
            lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
            for _, v in pairs(lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Bloom") or v:IsA("Blur") or v:IsA("Sky") then
                    v:Destroy()
                end
            end
        end)
        local function MakeItUgly(obj)
            if obj:IsDescendantOf(p.Character) then return end
            if obj:IsA("BasePart") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
                obj.Material = Enum.Material.Plastic
                obj.Reflectance = 0
                obj.CastShadow = false
                if obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
                    obj.RenderFidelity = Enum.RenderFidelity.Performance
                    obj.CollisionFidelity = Enum.CollisionFidelity.Box
                end
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj:Destroy()
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                obj.Enabled = false
            end
        end
        for _, v in pairs(workspace:GetDescendants()) do
            pcall(function() MakeItUgly(v) end)
        end
        workspace.DescendantAdded:Connect(function(v)
            pcall(function() MakeItUgly(v) end)
        end)
        settings().Rendering.QualityLevel = 1
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    end
})

-- ==================== แท็บ Settings ====================
SettingsTab:Section({ Title = "ระบบทั่วไป" })
SettingsTab:Toggle({
    Title = "Auto Eat",
    Desc = "กินอาหาร/น้ำอัตโนมัติเมื่อหิวหรือกระหาย",
    Value = _G.AutoEat,
    Callback = function(v)
        _G.AutoEat = v
        if v then
            task.spawn(function()
                while _G.AutoEat and CurrentID == _G.ScriptID do
                    pcall(function()
                        local pGui = Player:WaitForChild("PlayerGui")
                        local statusGui = pGui.Status.Main.Status
                        if statusGui.Hunger.Bar.Size.Y.Scale <= 0.20 or statusGui.Thirsty.Bar.Size.Y.Scale <= 0.20 then
                            local item = statusGui.Hunger.Bar.Size.Y.Scale <= 0.20 and "Bread" or "Water"
                            game:GetService("ReplicatedStorage").Modules.NetworkFramework.NetworkEvent:FireServer("fire", nil, "Use Item", item)
                        end
                    end)
                    task.wait(10)
                end
            end)
        end
    end
})

SettingsTab:Toggle({
    Title = "Infinite Stamina",
    Desc = "พลังไม่มีวันหมด",
    Value = _G.InfStamina,
    Callback = function(v)
        _G.InfStamina = v
        if v then
            local player = game.Players.LocalPlayer
            local runService = game:GetService("RunService")
            pcall(function()
                local mainUI = player.PlayerGui:WaitForChild("Status"):WaitForChild("Main")
                local staminaFolder = mainUI:WaitForChild("Stamina")
                local immortalBar = staminaFolder:FindFirstChild("Immortal_Bar") or Instance.new("Frame")
                immortalBar.Name = "Immortal_Bar"
                immortalBar.Parent = staminaFolder
                immortalBar.Size = UDim2.new(1, 0, 1, 0)
                immortalBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                immortalBar.ZIndex = 20
                _G.StamConn = runService.RenderStepped:Connect(function()
                    if CurrentID ~= _G.ScriptID or not _G.InfStamina then
                        if _G.StamConn then _G.StamConn:Disconnect() end
                        return
                    end
                    immortalBar.Visible = true
                    if staminaFolder:FindFirstChild("Bar") then staminaFolder.Bar.Visible = false end
                    local char = player.Character
                    if char and char:FindFirstChild("Humanoid") then
                        local hum = char.Humanoid
                        if hum.MoveDirection.Magnitude > 0 then
                            if hum.WalkSpeed > 16.1 then
                                hum.WalkSpeed = 22
                            elseif hum.WalkSpeed < 16 and hum.WalkSpeed > 0 then
                                hum.WalkSpeed = 16
                            end
                        end
                        char:SetAttribute("Stamina", 100)
                    end
                end)
            end)
        else
            if _G.StamConn then _G.StamConn:Disconnect() end
            pcall(function()
                if Player.Character and Player.Character:FindFirstChild("Humanoid") then
                    Player.Character.Humanoid.WalkSpeed = 16
                end
                local staminaFolder = PlayerGui.Status.Main.Stamina
                if staminaFolder:FindFirstChild("Immortal_Bar") then staminaFolder.Immortal_Bar.Visible = false end
                if staminaFolder:FindFirstChild("Bar") then staminaFolder.Bar.Visible = true end
            end)
        end
    end
})

SettingsTab:Toggle({
    Title = "Anti-AFK",
    Desc = "ป้องกันการโดนเตะเนื่องจากอยู่นิ่ง",
    Value = _G.AntiAFK,
    Callback = function(v) _G.AntiAFK = v end
})

SettingsTab:Button({
    Title = "Revive (ใช้เมื่อตาย)",
    Desc = "กดเพื่อฆ่าตัวละครปัจจุบัน แล้วเกิดใหม่",
    Callback = function()
        if Player.Character and Player.Character:FindFirstChild("Humanoid") then
            Player.Character.Humanoid.Health = 0
        end
    end
})

-- ==================== แท็บ ESP ====================
local ESPTab = Window:Tab({ Title = " ESP", Icon = "eye" })

ESPTab:Section({ Title = "ตั้งค่า ESP" })
ESPTab:Toggle({
    Title = "เปิดใช้งาน ESP",
    Desc = "แสดงข้อมูลผู้เล่น",
    Value = _G.ESPEnabled,
    Callback = function(v) _G.ESPEnabled = v end
})
ESPTab:Toggle({
    Title = "แสดงชื่อ",
    Desc = "แสดงชื่อผู้เล่น",
    Value = _G.ESPShowName,
    Callback = function(v) _G.ESPShowName = v end
})
ESPTab:Toggle({
    Title = "แสดงระยะทาง",
    Desc = "แสดงระยะห่างจากผู้เล่น",
    Value = _G.ESPShowDistance,
    Callback = function(v) _G.ESPShowDistance = v end
})
ESPTab:Toggle({
    Title = "แสดงกรอบ",
    Desc = "แสดงกรอบรอบตัวผู้เล่น",
    Value = _G.ESPShowBox,
    Callback = function(v) _G.ESPShowBox = v end
})
ESPTab:Toggle({
    Title = "แสดงเส้น (Tracer)",
    Desc = "แสดงเส้นจากหน้าจอไปยังผู้เล่น",
    Value = _G.ESPShowTracer,
    Callback = function(v) _G.ESPShowTracer = v end
})
ESPTab:Slider({
    Title = "สีแดง (R)",
    Min = 0,
    Max = 255,
    Rounding = 1,
    Value = _G.ESPColor.R * 255,
    Callback = function(val) _G.ESPColor = Color3.new(val/255, _G.ESPColor.G, _G.ESPColor.B) end
})
ESPTab:Slider({
    Title = "สีเขียว (G)",
    Min = 0,
    Max = 255,
    Rounding = 1,
    Value = _G.ESPColor.G * 255,
    Callback = function(val) _G.ESPColor = Color3.new(_G.ESPColor.R, val/255, _G.ESPColor.B) end
})
ESPTab:Slider({
    Title = "สีน้ำเงิน (B)",
    Min = 0,
    Max = 255,
    Rounding = 1,
    Value = _G.ESPColor.B * 255,
    Callback = function(val) _G.ESPColor = Color3.new(_G.ESPColor.R, _G.ESPColor.G, val/255) end
})

-- ==================== แท็บ เครดิต ====================
local CreditsTab = Window:Tab({ Title = " เครดิต", Icon = "info" })

CreditsTab:Section({ Title = "เกี่ยวกับสคริปต์" })
CreditsTab:Button({
    Title = "Developers: "..UserInfo.Developer,
    Desc = "",
    Callback = function() end
})
CreditsTab:Button({
    Title = "Version: "..UserInfo.Version,
    Desc = "",
    Callback = function() end
})
CreditsTab:Button({
    Title = "Update Log: "..UserInfo.UpdateLog,
    Desc = "",
    Callback = function() end
})
CreditsTab:Button({
    Title = "Discord",
    Desc = "Click to copy the link and open it.",
    Callback = function()
        setclipboard(UserInfo.DiscordLink)
        game:GetService("GuiService"):OpenBrowserPopup(UserInfo.DiscordLink)
    end
})
CreditsTab:Button({
    Title = "YouTube",
    Desc = "Visit the script store",
    Callback = function()
        game:GetService("GuiService"):OpenBrowserPopup(UserInfo.ScriptStore)
    end
})
CreditsTab:Button({
    Title = UserInfo.Support,
    Desc = "",
    Callback = function() end
})

-- [[ 🔄 ระบบตรวจสอบไอเทม ]]
task.spawn(function()
    while true do
        if CurrentID ~= _G.ScriptID then break end
        task.wait(Delay_CheckLoop)
        local currentJobData = FarmData[_G.SelectedFarmTarget]
        if _G.AutoFarm and currentJobData and not _G.PauseUIUpdate then
            pcall(function()
                local body = Player.PlayerGui.Inventory.CanvasGroup.Main.Body
                local currentCount = 0
                for _, item in pairs(body:GetChildren()) do
                    if item.Name == currentJobData.Item then
                        local amt = item.Main.Amount.Text:match("^(%d+)")
                        if amt then currentCount = tonumber(amt) break end
                    end
                end
                if currentCount >= currentJobData.Max then
                    _G.VerifyCount = _G.VerifyCount + 1
                    if _G.VerifyCount >= 3 then
                        if _G.BotStatus == "FARMING" then _G.BotStatus = "WAITING_TO_RESET" end
                        _G.VerifyCount = 0
                    end
                else
                    _G.VerifyCount = 0
                end
            end)
        end
    end
end)

-- [[ 🚜 Main Loops ]]
task.spawn(function()
    while true do
        if CurrentID ~= _G.ScriptID then break end
        task.wait(0.5)
        local currentJobData = FarmData[_G.SelectedFarmTarget]
        if _G.AutoFarm and currentJobData then
            local char = Player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 and root then
                if _G.BotStatus == "CHECKING" then
                    local alreadyFull = false
                    pcall(function()
                        local body = Player.PlayerGui.Inventory.CanvasGroup.Main.Body
                        for _, item in pairs(body:GetChildren()) do
                            if item.Name == currentJobData.Item then
                                local amt = item.Main.Amount.Text:match("^(%d+)")
                                if amt and tonumber(amt) >= currentJobData.Max then alreadyFull = true; break end
                            end
                        end
                    end)
                    if alreadyFull then _G.BotStatus = "SELLING_START"
                    else 
                        warpWithPermanentSeat(currentJobData.Pos, false, true)
                        if _G.AutoFarm then _G.BotStatus = "FARMING" end
                    end
                end
                if not _G.AutoFarm then PermanentStop(); continue end
                local distanceFromSpawn = (root.Position - currentJobData.Pos.Position).Magnitude
                if _G.BotStatus == "FARMING" and distanceFromSpawn > Max_Distance_From_Spawn then
                    warpWithPermanentSeat(currentJobData.Pos, false, true)
                end
                if _G.BotStatus == "WAITING_TO_RESET" then
                    task.wait(Delay_AfterFull_BeforeReset)
                    if _G.AutoFarm then _G.BotStatus = "SELLING_START" end
                elseif _G.BotStatus == "SELLING_START" then
                    _G.BotStatus = "SELLING_IN_PROGRESS"
                    task.wait(Delay_BeforeReset)
                    if _G.AutoFarm then
                        hum.Health = 0
                        local newChar = Player.CharacterAdded:Wait()
                        local newRoot = newChar:WaitForChild("HumanoidRootPart", 20)
                        local newHum = newChar:WaitForChild("Humanoid", 20)
                        task.wait(3)
                        if _G.AutoFarm and CurrentID == _G.ScriptID then
                            newRoot.CFrame = sellCFrame
                            local walkEndTime = tick() + Delay_WalkAtMarket
                            task.spawn(function()
                                while tick() < walkEndTime and _G.AutoFarm and CurrentID == _G.ScriptID do
                                    newHum:MoveTo(newRoot.Position + (newRoot.CFrame.LookVector * 0.1))
                                    task.wait(0.1)
                                end
                            end)
                            task.wait(Delay_WalkAtMarket)
                            if _G.AutoFarm and CurrentID == _G.ScriptID then
                                local isStillHoldingItem = true
                                repeat
                                    if not _G.AutoFarm then break end
                                    pcall(function() game:GetService("ReplicatedStorage").Modules.NetworkFramework.NetworkEvent:FireServer("fire", nil, "Economy", currentJobData.Item, currentJobData.Max) end)
                                    local checkStart = tick()
                                    while tick() - checkStart < 1.5 do
                                        local currentCount = 0
                                        pcall(function()
                                            local body = Player.PlayerGui.Inventory.CanvasGroup.Main.Body
                                            for _, item in pairs(body:GetChildren()) do
                                                if item.Name == currentJobData.Item then
                                                    local amt = item.Main.Amount.Text:match("^(%d+)")
                                                    if amt then currentCount = tonumber(amt) end
                                                end
                                            end
                                        end)
                                        if currentCount == 0 then isStillHoldingItem = false; break end
                                        task.wait(0.3)
                                    end
                                until not isStillHoldingItem or not _G.AutoFarm or CurrentID ~= _G.ScriptID
                                task.wait(Delay_AfterSell)
                                if _G.AutoFarm then _G.BotStatus = "INIT" end
                            end
                        end
                    end
                elseif _G.BotStatus == "INIT" then
                    warpWithPermanentSeat(currentJobData.Pos, false, true)
                    if _G.AutoFarm then _G.BotStatus = "FARMING" end
                elseif _G.BotStatus == "FARMING" then
                    local targetItem = _G.CurrentFarmTargetItem
                    if not (targetItem and targetItem.Parent and targetItem:FindFirstChild("TouchTransmitter")) then
                        _G.CurrentFarmTargetItem = nil
                        targetItem = nil
                        local dist = 150
                        for _, v in pairs(workspace:GetDescendants()) do
                            if v:IsA("TouchTransmitter") and v.Parent and v.Parent:IsA("BasePart") then
                                local d = (v.Parent.Position - root.Position).Magnitude
                                if d < dist then dist = d; targetItem = v.Parent end
                            end
                        end
                        _G.CurrentFarmTargetItem = targetItem
                    end
                    if targetItem and _G.AutoFarm then hum:MoveTo(targetItem.Position) end
                end
            end
        else PermanentStop() end
    end
end)

-- ============================================================================
-- [[ 🎯 ระบบ ESP (แก้ไขแล้ว - รองรับ Workspace > Character > ชื่อผู้เล่น) ]]
-- ============================================================================
local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "XEROX ESP"
ESPGui.Parent = Player:WaitForChild("PlayerGui")
ESPGui.ResetOnSpawn = false
local ESPObjects = {}

-- ฟังก์ชันหา Character จาก Workspace > Character > ชื่อผู้เล่น
local function getCharParts(plr)
    -- ลองหาจาก Workspace > Character > ชื่อผู้เล่น ก่อน (path หลักของเกมนี้)
    local charFolder = workspace:FindFirstChild("Character")
    local char = charFolder and charFolder:FindFirstChild(plr.Name)
    -- fallback: plr.Character ปกติ
    if not char then char = plr.Character end
    -- fallback: workspace โดยตรง
    if not char then char = workspace:FindFirstChild(plr.Name) end
    if not char then return nil, nil, nil end
    local head = char:FindFirstChild("Head")
    local root = char:FindFirstChild("HumanoidRootPart")
    return head, root, char
end

local function createESPForPlayer(plr)
    if plr == Player then return end
    if ESPObjects[plr] then return end

    local head, root, char = getCharParts(plr)
    if not char then return end
    local adornee = head or root
    if not adornee then return end

    local esp = {}

    -- Name Billboard
    local nameBillboard = Instance.new("BillboardGui")
    nameBillboard.Name = "NameESP"
    nameBillboard.Adornee = adornee
    nameBillboard.Size = UDim2.new(0, 200, 0, 50)
    nameBillboard.StudsOffset = Vector3.new(0, 3, 0)
    nameBillboard.AlwaysOnTop = true
    nameBillboard.Parent = ESPGui
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = _G.ESPColor
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = plr.Name
    nameLabel.Parent = nameBillboard
    esp.Name = nameBillboard
    esp.NameLabel = nameLabel

    -- Box Billboard
    local boxBillboard = Instance.new("BillboardGui")
    boxBillboard.Name = "BoxESP"
    boxBillboard.Adornee = adornee
    boxBillboard.Size = UDim2.new(0, 30, 0, 50)
    boxBillboard.StudsOffset = Vector3.new(0, 0, 0)
    boxBillboard.AlwaysOnTop = true
    boxBillboard.Parent = ESPGui
    local boxFrame = Instance.new("Frame")
    boxFrame.Name = "BoxFrame"
    boxFrame.Size = UDim2.new(1, 0, 1, 0)
    boxFrame.BackgroundTransparency = 1
    boxFrame.BorderColor3 = _G.ESPColor
    boxFrame.BorderSizePixel = 2
    boxFrame.Parent = boxBillboard
    esp.Box = boxBillboard
    esp.BoxFrame = boxFrame

    ESPObjects[plr] = esp
end

local function updateESP()
    if not _G.ESPEnabled then
        for plr, esp in pairs(ESPObjects) do
            if esp.Name then esp.Name:Destroy() end
            if esp.Box then esp.Box:Destroy() end
        end
        ESPObjects = {}
        return
    end

    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr ~= Player then
            local head, root, char = getCharParts(plr)
            local adornee = head or root

            if not ESPObjects[plr] then
                -- สร้างใหม่ถ้ายังไม่มี
                if char and adornee then
                    createESPForPlayer(plr)
                end
            else
                local esp = ESPObjects[plr]
                if char and adornee then
                    -- อัปเดต Name ESP
                    if esp.Name then
                        esp.Name.Adornee = adornee
                        if _G.ESPShowName then
                            local myRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                            local distance = myRoot and (adornee.Position - myRoot.Position).Magnitude or 0
                            local distText = _G.ESPShowDistance and string.format(" [%.1fm]", distance) or ""
                            if esp.NameLabel then
                                esp.NameLabel.Text = plr.Name .. distText
                                esp.NameLabel.TextColor3 = _G.ESPColor
                            end
                            esp.Name.Enabled = true
                        else
                            esp.Name.Enabled = false
                        end
                    end
                    -- อัปเดต Box ESP
                    if esp.Box then
                        esp.Box.Adornee = adornee
                        if _G.ESPShowBox then
                            if esp.BoxFrame then esp.BoxFrame.BorderColor3 = _G.ESPColor end
                            esp.Box.Enabled = true
                        else
                            esp.Box.Enabled = false
                        end
                    end
                else
                    -- ไม่พบ character ให้ลบ ESP
                    if esp.Name then esp.Name:Destroy() end
                    if esp.Box then esp.Box:Destroy() end
                    ESPObjects[plr] = nil
                end
            end
        end
    end

    -- ลบ ESP ของผู้เล่นที่ออกไปแล้ว
    for plr, esp in pairs(ESPObjects) do
        if not game.Players:FindFirstChild(plr.Name) then
            if esp.Name then esp.Name:Destroy() end
            if esp.Box then esp.Box:Destroy() end
            ESPObjects[plr] = nil
        end
    end
end

-- Heartbeat loop
game:GetService("RunService").Heartbeat:Connect(function()
    if CurrentID ~= _G.ScriptID then
        for plr, esp in pairs(ESPObjects) do
            if esp.Name then esp.Name:Destroy() end
            if esp.Box then esp.Box:Destroy() end
        end
        ESPObjects = {}
        return
    end
    updateESP()
end)

-- ผู้เล่นใหม่เข้ามา
game.Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.5)
        if _G.ESPEnabled then
            createESPForPlayer(plr)
        end
    end)
end)

-- แจ้งเตือนโหลดเสร็จ
Window:Notify({
    Title = "xerox AutoFarm", 
    Desc = "โหลดสำเร็จ! ใช้ RightShift เพื่อเปิด/ปิด UI",
    Time = 5
})