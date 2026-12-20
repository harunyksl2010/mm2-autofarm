-- MM2 PROTO Auto Farm + WalkSpeed + JumpPower + Killer Flee + Coin ESP
-- Xeno'da çalıştır

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do task.wait() LocalPlayer = Players.LocalPlayer end

local ConfigFileName = "PROTO_MM2_Config.json"
local Settings = {
    AutoFarmCoins = false,
    AutoFarmCandy = false,
    ESP = false,
    CoinESP = false,
    KillerPriority = true,
    TweenSpeed = 18,
    FleeDistance = 15,
    KillerRadius = 80,
    MaxDistance = 300,
    WalkSpeed = 16,
    JumpPower = 50,
}

local CurrentTween = nil
local VisitedCoins = {}
local Logs = {}
local MaxLogs = 15
local connections = {}
local running = true
local CoinHighlights = {}

local function addConn(conn)
    table.insert(connections, conn)
    return conn
end

local function SaveConfig()
    if writefile then
        pcall(function() writefile(ConfigFileName, HttpService:JSONEncode(Settings)) end)
    end
end

local function LoadConfig()
    if isfile and readfile and isfile(ConfigFileName) then
        pcall(function()
            local decoded = HttpService:JSONDecode(readfile(ConfigFileName))
            if type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if Settings[k] ~= nil then Settings[k] = v end
                end
            end
        end)
    end
end
LoadConfig()

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
if PlayerGui:FindFirstChild("PROTO_Halloween_UI") then PlayerGui.PROTO_Halloween_UI:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PROTO_Halloween_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 760)
MainFrame.Position = UDim2.new(0.5, -140, 0.02, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 12, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner") MainCorner.CornerRadius = UDim.new(0, 12) MainCorner.Parent = MainFrame
local MainStroke = Instance.new("UIStroke") MainStroke.Color = Color3.fromRGB(255, 105, 0) MainStroke.Thickness = 2 MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(32, 20, 44)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
local TitleCorner = Instance.new("UICorner") TitleCorner.CornerRadius = UDim.new(0, 12) TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🎃 PROTO + Coin ESP"
TitleLabel.TextColor3 = Color3.fromRGB(255, 130, 20)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 65)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.Parent = TitleBar
local CloseCorner = Instance.new("UICorner") CloseCorner.CornerRadius = UDim.new(0, 8) CloseCorner.Parent = CloseBtn

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -20, 1, -48)
ContentFrame.Position = UDim2.new(0, 10, 0, 42)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 6)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ContentFrame

local function CreateToggle(text, settingKey)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    Btn.AutoButtonColor = false
    Btn.Parent = ContentFrame
    local BtnCorner = Instance.new("UICorner") BtnCorner.CornerRadius = UDim.new(0, 8) BtnCorner.Parent = Btn
    local BtnStroke = Instance.new("UIStroke") BtnStroke.Thickness = 1.2 BtnStroke.Parent = Btn

    local function Update()
        if Settings[settingKey] then
            Btn.Text = text .. " : ON"
            Btn.BackgroundColor3 = Color3.fromRGB(255, 105, 0)
            Btn.TextColor3 = Color3.fromRGB(18, 12, 24)
            BtnStroke.Color = Color3.fromRGB(255, 160, 60)
        else
            Btn.Text = text .. " : OFF"
            Btn.BackgroundColor3 = Color3.fromRGB(30, 22, 38)
            Btn.TextColor3 = Color3.fromRGB(220, 220, 220)
            BtnStroke.Color = Color3.fromRGB(70, 50, 90)
        end
    end
    Update()

    addConn(Btn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        Update()
        SaveConfig()
        if not Settings[settingKey] and (settingKey == "AutoFarmCoins" or settingKey == "AutoFarmCandy") and CurrentTween then
            CurrentTween:Cancel() CurrentTween = nil
        end
        if settingKey == "CoinESP" and not Settings.CoinESP then
            for item, hl in pairs(CoinHighlights) do
                if hl and hl.Parent then hl:Destroy() end
            end
            CoinHighlights = {}
        end
    end))
end

CreateToggle("🪙 Auto Farm Coins", "AutoFarmCoins")
CreateToggle("🍬 Auto Farm Candy", "AutoFarmCandy")
CreateToggle("👻 Role ESP", "ESP")
CreateToggle("🪙 Coin ESP", "CoinESP")
CreateToggle("🔪 Killer Yakını Öncelik", "KillerPriority")

local function CreateSlider(title, minVal, maxVal, settingKey, formatter)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 52)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 22, 38)
    Frame.BorderSizePixel = 0
    Frame.Parent = ContentFrame
    local Corner = Instance.new("UICorner") Corner.CornerRadius = UDim.new(0, 8) Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -20, 0, 18)
    Label.Position = UDim2.new(0, 10, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = ""
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 11
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 14)
    Bar.Position = UDim2.new(0, 10, 0, 28)
    Bar.BackgroundColor3 = Color3.fromRGB(60, 40, 80)
    Bar.BorderSizePixel = 0
    Bar.Active = true
    Bar.Parent = Frame
    local BarCorner = Instance.new("UICorner") BarCorner.CornerRadius = UDim.new(0, 6) BarCorner.Parent = Bar

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new(0, 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(255, 105, 0)
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar
    local FillCorner = Instance.new("UICorner") FillCorner.CornerRadius = UDim.new(0, 6) FillCorner.Parent = Fill

    local dragging = false

    local function UpdateVisual()
        local ratio = (Settings[settingKey] - minVal) / (maxVal - minVal)
        ratio = math.clamp(ratio, 0, 1)
        Fill.Size = UDim2.new(ratio, 0, 1, 0)
        local text, color = formatter(Settings[settingKey])
        Label.Text = text
        Label.TextColor3 = color
        Fill.BackgroundColor3 = color
    end
    UpdateVisual()

    addConn(Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            AddLog("[AYAR] " .. title .. " ayarlanıyor...")
        end
    end))

    addConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local mouseX = input.Position.X
            local barX = Bar.AbsolutePosition.X
            local barW = Bar.AbsoluteSize.X
            local rel = math.clamp((mouseX - barX) / barW, 0, 1)
            Settings[settingKey] = math.floor(minVal + rel * (maxVal - minVal))
            UpdateVisual()
        end
    end))

    addConn(Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 and dragging then
            dragging = false
            SaveConfig()
            AddLog(string.format("[ONAYLANDI] %s: %d", title, Settings[settingKey]))
        end
    end))

    addConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            SaveConfig()
            AddLog(string.format("[DURDU] %s: %d", title, Settings[settingKey]))
        end
    end))
end

CreateSlider("Tween Hızı", 5, 50, "TweenSpeed", function(v)
    if v <= 14 then return string.format("⚡ Hız: %d  🟢 Düşük Risk", v), Color3.fromRGB(80, 220, 120)
    elseif v <= 24 then return string.format("⚡ Hız: %d  🟡 Orta Risk", v), Color3.fromRGB(255, 210, 60)
    elseif v <= 34 then return string.format("⚡ Hız: %d  🟠 Yüksek Risk", v), Color3.fromRGB(255, 140, 40)
    else return string.format("⚡ Hız: %d  🔴 Çok Yüksek Risk", v), Color3.fromRGB(255, 60, 60) end
end)

CreateSlider("Kaçış Mesafesi", 1, 50, "FleeDistance", function(v)
    if v <= 10 then return string.format("🏃 Kaçış: %d  🟢 Güvenli", v), Color3.fromRGB(80, 220, 120)
    elseif v <= 25 then return string.format("🏃 Kaçış: %d  🟡 Normal", v), Color3.fromRGB(255, 210, 60)
    else return string.format("🏃 Kaçış: %d  🔴 Uzak", v), Color3.fromRGB(255, 140, 40) end
end)

CreateSlider("Yürüme Hızı", 1, 100, "WalkSpeed", function(v)
    if v <= 16 then return string.format("🚶 Hız: %d  🟢 Normal", v), Color3.fromRGB(80, 220, 120)
    elseif v <= 40 then return string.format("🚶 Hız: %d  🟡 Hızlı", v), Color3.fromRGB(255, 210, 60)
    elseif v <= 70 then return string.format("🚶 Hız: %d  🟠 Çok Hızlı", v), Color3.fromRGB(255, 140, 40)
    else return string.format("🚶 Hız: %d  🔴 Aşırı", v), Color3.fromRGB(255, 60, 60) end
end)

CreateSlider("Zıplama", 1, 200, "JumpPower", function(v)
    if v <= 50 then return string.format("🦘 Zıplama: %d  🟢 Normal", v), Color3.fromRGB(80, 220, 120)
    elseif v <= 100 then return string.format("🦘 Zıplama: %d  🟡 Yüksek", v), Color3.fromRGB(255, 210, 60)
    elseif v <= 150 then return string.format("🦘 Zıplama: %d  🟠 Çok Yüksek", v), Color3.fromRGB(255, 140, 40)
    else return string.format("🦘 Zıplama: %d  🔴 Aşırı", v), Color3.fromRGB(255, 60, 60) end
end)

local LogFrame = Instance.new("Frame")
LogFrame.Size = UDim2.new(1, 0, 0, 110)
LogFrame.BackgroundColor3 = Color3.fromRGB(10, 8, 14)
LogFrame.BorderSizePixel = 0
LogFrame.Parent = ContentFrame
local LogCorner = Instance.new("UICorner") LogCorner.CornerRadius = UDim.new(0, 8) LogCorner.Parent = LogFrame

local LogTitle = Instance.new("TextLabel")
LogTitle.Size = UDim2.new(1, -16, 0, 14)
LogTitle.Position = UDim2.new(0, 8, 0, 4)
LogTitle.BackgroundTransparency = 1
LogTitle.Text = "Canlı Log"
LogTitle.TextColor3 = Color3.fromRGB(255, 140, 40)
LogTitle.Font = Enum.Font.GothamBold
LogTitle.TextSize = 10
LogTitle.TextXAlignment = Enum.TextXAlignment.Left
LogTitle.Parent = LogFrame

local LogBox = Instance.new("TextBox")
LogBox.Size = UDim2.new(1, -16, 1, -22)
LogBox.Position = UDim2.new(0, 8, 0, 18)
LogBox.BackgroundTransparency = 1
LogBox.Text = ""
LogBox.TextColor3 = Color3.fromRGB(190, 230, 190)
LogBox.TextSize = 10
LogBox.Font = Enum.Font.Code
LogBox.TextXAlignment = Enum.TextXAlignment.Left
LogBox.TextYAlignment = Enum.TextYAlignment.Top
LogBox.TextWrapped = true
LogBox.MultiLine = true
LogBox.ClearTextOnFocus = false
LogBox.Parent = LogFrame

function AddLog(msg)
    table.insert(Logs, msg)
    if #Logs > MaxLogs then table.remove(Logs, 1) end
    LogBox.Text = table.concat(Logs, "\n")
end

AddLog("Menü hazır. Slider: sol tık sürükle, sağ tık onayla.")

-- ESP
local function GetPlayerRoleColor(player)
    local character = player.Character
    local backpack = player:FindFirstChild("Backpack")
    local function hasTool(toolName)
        return (character and character:FindFirstChild(toolName)) or (backpack and backpack:FindFirstChild(toolName))
    end
    if hasTool("Knife") then return Color3.fromRGB(255, 45, 45)
    elseif hasTool("Gun") then return Color3.fromRGB(45, 140, 255)
    else return Color3.fromRGB(60, 230, 100) end
end

local function FindMurderer()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local bp = player:FindFirstChild("Backpack")
            local ch = player.Character
            local hasKnife = (ch and ch:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife"))
            if hasKnife then return player end
        end
    end
    return nil
end

local function UpdateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local highlight = player.Character:FindFirstChild("PROTO_ESP")
            if Settings.ESP then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "PROTO_ESP"
                    highlight.FillTransparency = 0.5
                    highlight.OutlineTransparency = 0
                    highlight.Parent = player.Character
                end
                local roleColor = GetPlayerRoleColor(player)
                highlight.FillColor = roleColor
                highlight.OutlineColor = roleColor
            else
                if highlight then highlight:Destroy() end
            end
        end
    end
end

local function FindCoinContainer()
    for _, child in ipairs(workspace:GetChildren()) do
        local container = child:FindFirstChild("CoinContainer")
        if container then return container end
    end
    return workspace:FindFirstChild("CoinContainer", true)
end

-- Coin ESP güncelleme
local function UpdateCoinESP()
    local container = FindCoinContainer()
    if not container then return end

    if not Settings.CoinESP then
        for item, hl in pairs(CoinHighlights) do
            if hl and hl.Parent then hl:Destroy() end
        end
        CoinHighlights = {}
        return
    end

    -- Yeni coin'lere highlight ekle
    for _, item in ipairs(container:GetChildren()) do
        if not CoinHighlights[item] and item:IsA("BasePart") and not item:GetAttribute("Collected") then
            local visual = item:FindFirstChild("CoinVisual")
            local target = (visual and visual:IsA("BasePart")) and visual or item
            if target.Transparency <= 0.5 then
                local hl = Instance.new("Highlight")
                hl.Name = "PROTO_COIN_ESP"
                hl.FillColor = Color3.fromRGB(255, 215, 0)
                hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                hl.FillTransparency = 0.4
                hl.OutlineTransparency = 0
                hl.Parent = item
                CoinHighlights[item] = hl
            end
        end
    end

    -- Toplanan coin'lerin highlight'ını sil
    for item, hl in pairs(CoinHighlights) do
        if not item.Parent or item:GetAttribute("Collected") or (hl and not hl.Parent) then
            if hl and hl.Parent then hl:Destroy() end
            CoinHighlights[item] = nil
        end
    end
end

local function GetValidCoinPart(item)
    if VisitedCoins[item] then return nil end
    local visual = item:FindFirstChild("CoinVisual")
    if visual and visual:IsA("BasePart") then
        if visual.Transparency > 0.5 then return nil end
        return visual
    end
    if item:IsA("BasePart") then
        if item.Transparency > 0.5 then return nil end
        return item
    elseif item:IsA("Model") then
        local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")
        if part and part.Transparency <= 0.5 then return part end
    end
    return nil
end

local function GetNearestCollectible(container, murdererRoot)
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart or not container then return nil, nil end

    local bestPart, bestItem, bestScore = nil, nil, math.huge
    for _, item in ipairs(container:GetChildren()) do
        local targetPart = GetValidCoinPart(item)
        if targetPart then
            local myDist = (rootPart.Position - targetPart.Position).Magnitude
            if myDist < Settings.MaxDistance then
                local score = myDist
                if Settings.KillerPriority and murdererRoot then
                    local killerDist = (murdererRoot.Position - targetPart.Position).Magnitude
                    if killerDist < Settings.KillerRadius then score = score - 1000 end
                end
                if score < bestScore then bestScore = score bestPart = targetPart bestItem = item end
            end
        end
    end
    return bestPart, bestItem
end

addConn(RunService.Stepped:Connect(function()
    if (Settings.AutoFarmCoins or Settings.AutoFarmCandy) and LocalPlayer.Character then
        local rootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if rootPart then rootPart.Velocity = Vector3.zero rootPart.RotVelocity = Vector3.zero end
    end
end))

task.spawn(function()
    while running do
        task.wait(0.5)
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                if humanoid.WalkSpeed ~= Settings.WalkSpeed then humanoid.WalkSpeed = Settings.WalkSpeed end
                if humanoid.UseJumpPower then
                    if humanoid.JumpPower ~= Settings.JumpPower then humanoid.JumpPower = Settings.JumpPower end
                else
                    if humanoid.JumpHeight ~= Settings.JumpPower then humanoid.JumpHeight = Settings.JumpPower end
                end
            end
        end
    end
end)

task.spawn(function()
    while running do task.wait(0.3) UpdateESP() end
end)

task.spawn(function()
    while running do task.wait(0.5) UpdateCoinESP() end
end)

local function FleeFrom(murdererRoot, rootPart)
    local dir = (rootPart.Position - murdererRoot.Position).Unit
    local fleePos = rootPart.Position + dir * Settings.FleeDistance
    local tween = TweenService:Create(rootPart, TweenInfo.new(0.8, Enum.EasingStyle.Linear), {CFrame = CFrame.new(fleePos)})
    tween:Play()
    tween.Completed:Wait()
    AddLog(string.format("[KAÇIŞ] %d birim uzaklaşıldı.", Settings.FleeDistance))
end

task.spawn(function()
    while running do
        task.wait(0.1)
        if Settings.AutoFarmCoins or Settings.AutoFarmCandy then
            local character = LocalPlayer.Character
            local rootPart = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local container = FindCoinContainer()

            if rootPart and humanoid and humanoid.Health > 0 and container then
                local murderer = FindMurderer()
                local murdererRoot = murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart")

                if murdererRoot and (murdererRoot.Position - rootPart.Position).Magnitude < Settings.FleeDistance + 20 then
                    AddLog("[KAÇIŞ] Katil yakında!")
                    FleeFrom(murdererRoot, rootPart)
                    continue
                end

                local targetPart, targetItem = GetNearestCollectible(container, murdererRoot)
                if targetPart and targetItem then
                    local dist = (rootPart.Position - targetPart.Position).Magnitude
                    local duration = math.clamp(dist / Settings.TweenSpeed, 0.05, 5)
                    CurrentTween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPart.Position)})
                    CurrentTween:Play()

                    local isKillerNear = murdererRoot and (murdererRoot.Position - targetPart.Position).Magnitude < Settings.KillerRadius
                    AddLog(string.format("[COIN] %s | mesafe %d | süre %.1fs%s",
                        isKillerNear and "KATİL YAKINI" or "normal", math.floor(dist), duration, isKillerNear and " 🔪" or ""))

                    local startTime = tick()
                    while CurrentTween and CurrentTween.PlaybackState == Enum.PlaybackState.Playing do
                        if not (Settings.AutoFarmCoins or Settings.AutoFarmCandy) then CurrentTween:Cancel() break end
                        if not targetItem.Parent or targetPart.Transparency > 0.5 or (tick() - startTime) > (duration + 0.5) then CurrentTween:Cancel() break end
                        task.wait(0.05)
                    end

                    VisitedCoins[targetItem] = true
                    task.delay(3, function() VisitedCoins[targetItem] = nil end)
                    task.wait(0.12)
                else
                    VisitedCoins = {}
                end
            end
        end
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    running = false
    if CurrentTween then CurrentTween:Cancel() CurrentTween = nil end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    connections = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            local h = player.Character:FindFirstChild("PROTO_ESP")
            if h then h:Destroy() end
        end
    end
    for item, hl in pairs(CoinHighlights) do
        if hl and hl.Parent then hl:Destroy() end
    end
    CoinHighlights = {}
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            if humanoid.UseJumpPower then humanoid.JumpPower = 50 else humanoid.JumpHeight = 7.2 end
        end
        local root = character:FindFirstChild("HumanoidRootPart")
        if root then root.Velocity = Vector3.zero root.RotVelocity = Vector3.zero end
    end
    ScreenGui:Destroy()
    print("Her şey temizlendi.")
end)

print("PROTO + Coin ESP yüklendi.")
