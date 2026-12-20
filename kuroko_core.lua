-- ============================================================
-- KUROKO UI CORE v1.0
-- Modüler, özelleştirilebilir menü çekirdeği
-- Xeno / Luau uyumlu
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- 1. GLOBAL DURUM
-- ============================================================
local Core = {}
Core.Version = "1.0"
Core.Modules = {}
Core.Settings = {}
Core.Connections = {}
Core.Running = true
Core.ConfigFile = "KUROKO_UI_Config.json"
Core.ThemeFile = "KUROKO_UI_Theme.json"

-- Varsayılan tema
Core.Theme = {
    Bg = Color3.fromRGB(18, 12, 24),
    BgSecondary = Color3.fromRGB(30, 22, 38),
    BgTitle = Color3.fromRGB(32, 20, 44),
    Accent = Color3.fromRGB(255, 105, 0),
    Accent2 = Color3.fromRGB(255, 160, 60),
    Text = Color3.fromRGB(220, 220, 220),
    TextDim = Color3.fromRGB(150, 150, 160),
    Success = Color3.fromRGB(80, 220, 120),
    Warning = Color3.fromRGB(255, 210, 60),
    Danger = Color3.fromRGB(255, 60, 60),
    Border = Color3.fromRGB(70, 50, 90),
    Corner = 12,
    Transparency = 0,
    Font = Enum.Font.Gotham,
    CodeFont = Enum.Font.Code,
}

Core.Themes = {
    Dark = { Bg = Color3.fromRGB(18,12,24), BgSecondary = Color3.fromRGB(30,22,38), BgTitle = Color3.fromRGB(32,20,44), Accent = Color3.fromRGB(255,105,0), Accent2 = Color3.fromRGB(255,160,60), Text = Color3.fromRGB(220,220,220), Border = Color3.fromRGB(70,50,90) },
    Light = { Bg = Color3.fromRGB(240,240,245), BgSecondary = Color3.fromRGB(225,225,235), BgTitle = Color3.fromRGB(210,210,225), Accent = Color3.fromRGB(60,120,255), Accent2 = Color3.fromRGB(100,160,255), Text = Color3.fromRGB(30,30,40), Border = Color3.fromRGB(180,180,200) },
    Neon = { Bg = Color3.fromRGB(5,5,15), BgSecondary = Color3.fromRGB(10,10,30), BgTitle = Color3.fromRGB(15,15,40), Accent = Color3.fromRGB(0,255,200), Accent2 = Color3.fromRGB(0,200,255), Text = Color3.fromRGB(200,255,255), Border = Color3.fromRGB(0,150,150) },
    Cyberpunk = { Bg = Color3.fromRGB(15,5,25), BgSecondary = Color3.fromRGB(25,10,40), BgTitle = Color3.fromRGB(35,15,55), Accent = Color3.fromRGB(255,0,200), Accent2 = Color3.fromRGB(0,255,255), Text = Color3.fromRGB(240,220,255), Border = Color3.fromRGB(255,0,200) },
    Discord = { Bg = Color3.fromRGB(54,57,63), BgSecondary = Color3.fromRGB(64,68,75), BgTitle = Color3.fromRGB(45,48,53), Accent = Color3.fromRGB(88,101,242), Accent2 = Color3.fromRGB(114,137,218), Text = Color3.fromRGB(220,221,222), Border = Color3.fromRGB(80,85,95) },
    Minecraft = { Bg = Color3.fromRGB(40,40,40), BgSecondary = Color3.fromRGB(55,55,55), BgTitle = Color3.fromRGB(30,30,30), Accent = Color3.fromRGB(80,180,80), Accent2 = Color3.fromRGB(100,200,100), Text = Color3.fromRGB(230,230,230), Border = Color3.fromRGB(90,90,90) },
}

-- ============================================================
-- 2. YARDIMCI FONKSİYONLAR
-- ============================================================
function Core.AddConn(conn)
    table.insert(Core.Connections, conn)
    return conn
end

function Core.DisconnectAll()
    for _, conn in ipairs(Core.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Core.Connections = {}
end

function Core.SaveFile(name, data)
    if writefile then
        pcall(function() writefile(name, HttpService:JSONEncode(data)) end)
    end
end

function Core.LoadFile(name)
    if isfile and readfile and isfile(name) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(name))
        end)
        if ok and type(data) == "table" then return data end
    end
    return nil
end

function Core.SaveConfig()
    Core.SaveFile(Core.ConfigFile, Core.Settings)
end

function Core.LoadConfig()
    local data = Core.LoadFile(Core.ConfigFile)
    if data then
        for k, v in pairs(data) do
            Core.Settings[k] = v
        end
    end
end

function Core.SaveTheme()
    Core.SaveFile(Core.ThemeFile, Core.Theme)
end

function Core.LoadTheme()
    local data = Core.LoadFile(Core.ThemeFile)
    if data then
        for k, v in pairs(data) do
            if Core.Theme[k] ~= nil then Core.Theme[k] = v end
        end
    end
end

-- ============================================================
-- 3. GUI ÇEKİRDEĞİ
-- ============================================================
Core.PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
if Core.PlayerGui:FindFirstChild("KUROKO_UI") then
    Core.PlayerGui.KUROKO_UI:Destroy()
end

Core.ScreenGui = Instance.new("ScreenGui")
Core.ScreenGui.Name = "KUROKO_UI"
Core.ScreenGui.ResetOnSpawn = false
Core.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Core.ScreenGui.Parent = Core.PlayerGui

Core.MainFrame = Instance.new("Frame")
Core.MainFrame.Name = "Main"
Core.MainFrame.Size = UDim2.new(0, 320, 0, 640)
Core.MainFrame.Position = UDim2.new(0.5, -160, 0.5, -320)
Core.MainFrame.BackgroundColor3 = Core.Theme.Bg
Core.MainFrame.BorderSizePixel = 0
Core.MainFrame.Active = true
Core.MainFrame.Draggable = true
Core.MainFrame.Parent = Core.ScreenGui

Core.MainCorner = Instance.new("UICorner")
Core.MainCorner.CornerRadius = UDim.new(0, Core.Theme.Corner)
Core.MainCorner.Parent = Core.MainFrame

Core.MainStroke = Instance.new("UIStroke")
Core.MainStroke.Color = Core.Theme.Accent
Core.MainStroke.Thickness = 2
Core.MainStroke.Parent = Core.MainFrame

-- Başlık çubuğu
Core.TitleBar = Instance.new("Frame")
Core.TitleBar.Name = "TitleBar"
Core.TitleBar.Size = UDim2.new(1, 0, 0, 38)
Core.TitleBar.BackgroundColor3 = Core.Theme.BgTitle
Core.TitleBar.BorderSizePixel = 0
Core.TitleBar.Parent = Core.MainFrame

Core.TitleCorner = Instance.new("UICorner")
Core.TitleCorner.CornerRadius = UDim.new(0, Core.Theme.Corner)
Core.TitleCorner.Parent = Core.TitleBar

Core.TitleLabel = Instance.new("TextLabel")
Core.TitleLabel.Size = UDim2.new(1, -90, 1, 0)
Core.TitleLabel.Position = UDim2.new(0, 12, 0, 0)
Core.TitleLabel.BackgroundTransparency = 1
Core.TitleLabel.Text = "❄ KUROKO UI"
Core.TitleLabel.TextColor3 = Core.Theme.Accent
Core.TitleLabel.Font = Core.Theme.Font
Core.TitleLabel.TextSize = 15
Core.TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
Core.TitleLabel.Parent = Core.TitleBar

-- Çarpı butonu
Core.CloseBtn = Instance.new("TextButton")
Core.CloseBtn.Size = UDim2.new(0, 28, 0, 28)
Core.CloseBtn.Position = UDim2.new(1, -32, 0, 5)
Core.CloseBtn.BackgroundColor3 = Core.Theme.Danger
Core.CloseBtn.Text = "X"
Core.CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
Core.CloseBtn.Font = Core.Theme.Font
Core.CloseBtn.TextSize = 16
Core.CloseBtn.BorderSizePixel = 0
Core.CloseBtn.Parent = Core.TitleBar

Core.CloseCorner = Instance.new("UICorner")
Core.CloseCorner.CornerRadius = UDim.new(0, 8)
Core.CloseCorner.Parent = Core.CloseBtn

-- İçerik alanı
Core.ContentFrame = Instance.new("Frame")
Core.ContentFrame.Name = "Content"
Core.ContentFrame.Size = UDim2.new(1, -16, 1, -48)
Core.ContentFrame.Position = UDim2.new(0, 8, 0, 42)
Core.ContentFrame.BackgroundTransparency = 1
Core.ContentFrame.Parent = Core.MainFrame

Core.Layout = Instance.new("UIListLayout")
Core.Layout.Padding = UDim.new(0, 6)
Core.Layout.SortOrder = Enum.SortOrder.LayoutOrder
Core.Layout.Parent = Core.ContentFrame

-- ============================================================
-- 4. BİLDİRİM SİSTEMİ
-- ============================================================
Core.NotifyGui = Instance.new("ScreenGui")
Core.NotifyGui.Name = "KUROKO_Notify"
Core.NotifyGui.ResetOnSpawn = false
Core.NotifyGui.Parent = Core.PlayerGui

Core.NotifyFrame = Instance.new("Frame")
Core.NotifyFrame.Size = UDim2.new(0, 260, 0, 0)
Core.NotifyFrame.Position = UDim2.new(1, -270, 0, 20)
Core.NotifyFrame.BackgroundTransparency = 1
Core.NotifyFrame.Parent = Core.NotifyGui

Core.NotifyLayout = Instance.new("UIListLayout")
Core.NotifyLayout.Padding = UDim.new(0, 6)
Core.NotifyLayout.Parent = Core.NotifyFrame

function Core.Notify(text, kind)
    local color = Core.Theme.Accent
    if kind == "success" then color = Core.Theme.Success
    elseif kind == "warning" then color = Core.Theme.Warning
    elseif kind == "error" then color = Core.Theme.Danger end

    local n = Instance.new("Frame")
    n.Size = UDim2.new(1, 0, 0, 34)
    n.BackgroundColor3 = Core.Theme.BgSecondary
    n.BorderSizePixel = 0
    n.Parent = Core.NotifyFrame

    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = n
    local s = Instance.new("UIStroke") s.Color = color s.Thickness = 1.5 s.Parent = n

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 1, 0)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Core.Theme.Text
    l.Font = Core.Theme.Font
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = n

    task.delay(3, function()
        if n and n.Parent then n:Destroy() end
    end)
end

-- ============================================================
-- 5. MODÜL SİSTEMİ
-- ============================================================
function Core.RegisterModule(name, def)
    Core.Modules[name] = def

    local old = Core.ContentFrame:FindFirstChild(name)
    if old then old:Destroy() end

    local wrap = Instance.new("Frame")
    wrap.Name = name
    wrap.Size = UDim2.new(1, 0, 0, 0)
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.BackgroundTransparency = 1
    wrap.Parent = Core.ContentFrame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.Parent = wrap

    def.Build(wrap, Core)
end

-- ============================================================
-- 6. YENİDEN ÇİZ (tema değişince)
-- ============================================================
function Core.ApplyTheme(themeName)
    if not Core.Themes[themeName] then return end
    for k, v in pairs(Core.Themes[themeName]) do
        Core.Theme[k] = v
    end
    Core.MainFrame.BackgroundColor3 = Core.Theme.Bg
    Core.MainStroke.Color = Core.Theme.Accent
    Core.TitleBar.BackgroundColor3 = Core.Theme.BgTitle
    Core.TitleLabel.TextColor3 = Core.Theme.Accent
    Core.CloseBtn.BackgroundColor3 = Core.Theme.Danger
    Core.SaveTheme()
    Core.Notify("Tema: " .. themeName, "success")
end

-- ============================================================
-- 7. KAPAT / TEMİZLE
-- ============================================================
Core.CloseBtn.MouseButton1Click:Connect(function()
    Core.Running = false
    Core.DisconnectAll()
    if Core.NotifyGui then Core.NotifyGui:Destroy() end
    Core.ScreenGui:Destroy()
    print("KUROKO UI temizlendi.")
end)

-- ============================================================
-- 8. BAŞLAT
-- ============================================================
Core.LoadConfig()
Core.LoadTheme()

print("KUROKO UI Core yüklendi. Modüller bekleniyor.")
_G.KUROKO_UI = Core
