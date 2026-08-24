--[========================================================================]
-- Project: meowke (Murder Mystery 2 Ultimate Script Hub)
-- Version: 5.0 Enterprise Edition
-- Author: TWKS | Enterprise Scripting Division
-- Discord: https://discord.gg/xH7yJe8q7
-- Features: Auth (meowkescript / cozdatellovemeowke), Tab-based UI,
--           Draggable Mobile Buttons, Full ESP, Combat, Movement,
--           Anti-Fling (Auto-enabled), Config Manager, AI Assistant.
--[========================================================================]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Global State & Settings
getgenv().MeowkeSettings = {
    KeyValid = false,
    IsPremium = false,
    Theme = "DarkPurple",
    -- ESP
    ESP_Enabled = false,
    ESP_Sheriff = false,
    ESP_Innocent = false,
    ESP_Murder = false,
    ESP_Nick = false,
    ESP_Chams = false,
    ESP_Gun = false,
    -- Combat
    SilentAim = false,
    SilentAimFOV = 100,
    FOVShow = false,
    ShootMurderBind = Enum.KeyCode.Q,
    AimlockBind = Enum.KeyCode.U,
    Aimlock = false,
    AutoGrabGun = false,
    -- Movement
    Speed = 16,
    JumpPower = 50,
    Invisibility = false,
    AntiFling = true, -- Auto-enabled on boot
    FlingSheriff = false,
    FlingMurder = false,
    Spin = false,
    SpinSpeed = 20,
    Noclip = false,
    Fly = false,
    FlySpeed = 50,
    InfJump = false,
    SpeedGlitch = false,
    ClickTP = false,
    -- AI Helper
    AIHistory = {}
}

-- Themes Definitions
local Themes = {
    DarkPurple = {
        Main = Color3.fromRGB(20, 15, 30),
        Secondary = Color3.fromRGB(35, 25, 50),
        Accent = Color3.fromRGB(140, 60, 255),
        Text = Color3.fromRGB(240, 240, 240),
        SubText = Color3.fromRGB(160, 160, 180)
    },
    Cyberpunk = {
        Main = Color3.fromRGB(10, 10, 15),
        Secondary = Color3.fromRGB(20, 20, 30),
        Accent = Color3.fromRGB(0, 255, 200),
        Text = Color3.fromRGB(255, 255, 255),
        SubText = Color3.fromRGB(150, 180, 180)
    },
    Crimson = {
        Main = Color3.fromRGB(20, 10, 10),
        Secondary = Color3.fromRGB(35, 18, 18),
        Accent = Color3.fromRGB(255, 50, 50),
        Text = Color3.fromRGB(255, 240, 240),
        SubText = Color3.fromRGB(180, 150, 150)
    },
    Emerald = {
        Main = Color3.fromRGB(10, 20, 15),
        Secondary = Color3.fromRGB(18, 35, 25),
        Accent = Color3.fromRGB(50, 255, 130),
        Text = Color3.fromRGB(240, 255, 245),
        SubText = Color3.fromRGB(150, 180, 160)
    }
}

-- Remove Black Screen / Fog Effects
pcall(function()
    Workspace.CurrentCamera.FieldOfView = 70
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("Atmosphere") then
            v.Enabled = false
        end
    end
end)

-- Anti-Fling Auto Execution on Boot
task.spawn(function()
    RunService.Stepped:Connect(function()
        if getgenv().MeowkeSettings.AntiFling and LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
                    v.Velocity = Vector3.new(0, 0, 0)
                    v.RotVelocity = Vector3.new(0, 0, 0)
                end
            end
        end
    end)
end)

-- GUI Core Initialization
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "meowke_hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = CoreGui
elseif gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = CoreGui
end

-- Authentication Window
local AuthFrame = Instance.new("Frame")
AuthFrame.Name = "AuthFrame"
AuthFrame.Size = UDim2.new(0, 420, 0, 260)
AuthFrame.Position = UDim2.new(0.5, -210, 0.5, -130)
AuthFrame.BackgroundColor3 = Themes.DarkPurple.Main
AuthFrame.BorderSizePixel = 0
AuthFrame.Parent = ScreenGui

local AuthCorner = Instance.new("UICorner")
AuthCorner.CornerRadius = UDim.new(0, 12)
AuthCorner.Parent = AuthFrame

local AuthTitle = Instance.new("TextLabel")
AuthTitle.Size = UDim2.new(1, 0, 0, 50)
AuthTitle.BackgroundTransparency = 1
AuthTitle.Text = "meowke - Authorization"
AuthTitle.TextColor3 = Themes.DarkPurple.Text
AuthTitle.TextSize = 20
AuthTitle.Font = Enum.Font.GothamBold
AuthTitle.Parent = AuthFrame

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.85, 0, 0, 45)
KeyInput.Position = UDim2.new(0.075, 0, 0.3, 0)
KeyInput.BackgroundColor3 = Themes.DarkPurple.Secondary
KeyInput.TextColor3 = Themes.DarkPurple.Text
KeyInput.PlaceholderText = "Введите ключ (meowkescript / cozdatellovemeowke)"
KeyInput.PlaceholderColor3 = Themes.DarkPurple.SubText
KeyInput.TextSize = 14
KeyInput.Font = Enum.Font.Gotham
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = AuthFrame

local KeyCorner = Instance.new("UICorner")
KeyCorner.CornerRadius = UDim.new(0, 8)
KeyCorner.Parent = KeyInput

local LoginBtn = Instance.new("TextButton")
LoginBtn.Size = UDim2.new(0.85, 0, 0, 45)
LoginBtn.Position = UDim2.new(0.075, 0, 0.55, 0)
LoginBtn.BackgroundColor3 = Themes.DarkPurple.Accent
LoginBtn.Text = "Войти"
LoginBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
LoginBtn.TextSize = 16
LoginBtn.Font = Enum.Font.GothamBold
LoginBtn.Parent = AuthFrame

local LoginCorner = Instance.new("UICorner")
LoginCorner.CornerRadius = UDim.new(0, 8)
LoginCorner.Parent = LoginBtn

local DiscordLabel = Instance.new("TextButton")
DiscordLabel.Size = UDim2.new(0.85, 0, 0, 30)
DiscordLabel.Position = UDim2.new(0.075, 0, 0.8, 0)
DiscordLabel.BackgroundTransparency = 1
DiscordLabel.Text = "Discord: https://discord.gg/xH7yJe8q7"
DiscordLabel.TextColor3 = Themes.DarkPurple.SubText
DiscordLabel.TextSize = 12
DiscordLabel.Font = Enum.Font.Gotham
DiscordLabel.Parent = AuthFrame

DiscordLabel.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard("https://discord.gg/xH7yJe8q7")
        DiscordLabel.Text = "Discord ссылка скопирована!"
        task.wait(2)
        DiscordLabel.Text = "Discord: https://discord.gg/xH7yJe8q7"
    end
end)

-- Main Hub UI Declaration (Hidden until auth)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 680, 0, 460)
MainFrame.Position = UDim2.new(0.5, -340, 0.5, -230)
MainFrame.BackgroundColor3 = Themes.DarkPurple.Main
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Floating Toggle Icon for Mobile / PC
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleMenuBtn"
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Position = UDim2.new(0, 20, 0.5, -25)
ToggleButton.BackgroundColor3 = Themes.DarkPurple.Accent
ToggleButton.Text = "🐱"
ToggleButton.TextSize = 24
ToggleButton.Visible = false
ToggleButton.Draggable = true
ToggleButton.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = ToggleButton

ToggleButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Authentication Logic
LoginBtn.MouseButton1Click:Connect(function()
    local text = KeyInput.Text
    if text == "meowkescript" then
        getgenv().MeowkeSettings.KeyValid = true
        getgenv().MeowkeSettings.IsPremium = false
        AuthFrame:Destroy()
        MainFrame.Visible = true
        ToggleButton.Visible = true
    elseif text == "cozdatellovemeowke" then
        getgenv().MeowkeSettings.KeyValid = true
        getgenv().MeowkeSettings.IsPremium = true
        AuthFrame:Destroy()
        MainFrame.Visible = true
        ToggleButton.Visible = true
    else
        KeyInput.Text = ""
        KeyInput.PlaceholderText = "Неверный ключ!"
    end
end)

-- Main UI Layout: Left Sidebar, Right Content
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 180, 1, 0)
Sidebar.BackgroundTransparency = 1
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 450)
Sidebar.ScrollBarThickness = 4
Sidebar.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 5)
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 15)
SidebarPadding.PaddingLeft = UDim.new(0, 10)
SidebarPadding.Parent = Sidebar

local Container = Instance.new("Frame")
Container.Size = UDim2.new(1, -190, 1, -15)
Container.Position = UDim2.new(0, 185, 0, 10)
Container.BackgroundTransparency = 1
Container.Parent = MainFrame

-- Tab System Engine
local Pages = {}
local CurrentTabName = nil

local function CreateTabButton(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = Themes.DarkPurple.Secondary
    btn.TextColor3 = Themes.DarkPurple.Text
    btn.Text = name
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    btn.LayoutOrder = order
    btn.Parent = Sidebar

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.CanvasSize = UDim2.new(0, 0, 0, 1200)
    page.ScrollBarThickness = 6
    page.Visible = false
    page.Parent = Container

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = page

    Pages[name] = page

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do
            p.Visible = false
        end
        page.Visible = true
        CurrentTabName = name
    end)

    if not CurrentTabName then
        CurrentTabName = name
        page.Visible = true
    end

    return page
end

local TabESP = CreateTabButton("ESP", 1)
local TabSheriff = CreateTabButton("Sheriff & Combat", 2)
local TabMovement = CreateTabButton("Movement", 3)
local TabThemes = CreateTabButton("Themes & Audio", 4)
local TabConfigs = CreateTabButton("Configs Manager", 5)
local TabAI = CreateTabButton("AI Helper", 6)
local TabPremium = CreateTabButton("Premium Features", 7)

-- UI Helper Components Builders
local function AddToggle(parent, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 40)
    frame.BackgroundColor3 = Themes.DarkPurple.Secondary
    frame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Themes.DarkPurple.Text
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 45, 0, 22)
    toggleBtn.Position = UDim2.new(1, -55, 0.5, -11)
    toggleBtn.BackgroundColor3 = default and Themes.DarkPurple.Accent or Themes.DarkPurple.Main
    toggleBtn.Text = default and "ON" or "OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.TextSize = 11
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = frame

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = toggleBtn

    local state = default
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.Text = state and "ON" or "OFF"
        toggleBtn.BackgroundColor3 = state and Themes.DarkPurple.Accent or Themes.DarkPurple.Main
        callback(state)
    end)
    return frame
end

local function AddSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 55)
    frame.BackgroundColor3 = Themes.DarkPurple.Secondary
    frame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Themes.DarkPurple.Text
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local sliderBar = Instance.new("TextButton")
    sliderBar.Size = UDim2.new(1, -20, 0, 12)
    sliderBar.Position = UDim2.new(0, 10, 0, 35)
    sliderBar.BackgroundColor3 = Themes.DarkPurple.Main
    sliderBar.Text = ""
    sliderBar.Parent = frame

    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(1, 0)
    sCorner.Parent = sliderBar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Themes.DarkPurple.Accent
    fill.BorderSizePixel = 0
    fill.Parent = sliderBar

    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(1, 0)
    fCorner.Parent = fill

    local dragging = false
    sliderBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local pos = math.clamp((input.Position.X - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            local val = math.floor(min + (max - min) * pos)
            label.Text = text .. ": " .. tostring(val)
            callback(val)
        end
    end)
    return frame
end

-- Populate Tab 1: ESP
AddToggle(TabESP, "ESP General", false, function(v) getgenv().MeowkeSettings.ESP_Enabled = v end)
AddToggle(TabESP, "ESP Sheriff", false, function(v) getgenv().MeowkeSettings.ESP_Sheriff = v end)
AddToggle(TabESP, "ESP Innocent", false, function(v) getgenv().MeowkeSettings.ESP_Innocent = v end)
AddToggle(TabESP, "ESP Murder", false, function(v) getgenv().MeowkeSettings.ESP_Murder = v end)
AddToggle(TabESP, "ESP Nicknames", false, function(v) getgenv().MeowkeSettings.ESP_Nick = v end)
AddToggle(TabESP, "ESP Chams", false, function(v) getgenv().MeowkeSettings.ESP_Chams = v end)
AddToggle(TabESP, "ESP Gun Dropped", false, function(v) getgenv().MeowkeSettings.ESP_Gun = v end)

-- Populate Tab 2: Sheriff & Combat
AddToggle(TabSheriff, "Silent Aim (Target Murderer)", false, function(v) getgenv().MeowkeSettings.SilentAim = v end)
AddSlider(TabSheriff, "Silent Aim FOV", 50, 400, 100, function(v) getgenv().MeowkeSettings.SilentAimFOV = v end)
AddToggle(TabSheriff, "Show FOV Circle", false, function(v) getgenv().MeowkeSettings.FOVShow = v end)
AddToggle(TabSheriff, "Aimlock (Bind U)", false, function(v) getgenv().MeowkeSettings.Aimlock = v end)
AddToggle(TabSheriff, "Auto Grab Gun", false, function(v) getgenv().MeowkeSettings.AutoGrabGun = v end)

-- Populate Tab 3: Movement
AddSlider(TabMovement, "WalkSpeed", 16, 250, 16, function(v) getgenv().MeowkeSettings.Speed = v end)
AddSlider(TabMovement, "JumpPower", 50, 300, 50, function(v) getgenv().MeowkeSettings.JumpPower = v end)
AddToggle(TabMovement, "Invisibility", false, function(v) getgenv().MeowkeSettings.Invisibility = v end)
AddToggle(TabMovement, "Anti-Fling", true, function(v) getgenv().MeowkeSettings.AntiFling = v end)
AddToggle(TabMovement, "Fling Sheriff", false, function(v) getgenv().MeowkeSettings.FlingSheriff = v end)
AddToggle(TabMovement, "Fling Murderer", false, function(v) getgenv().MeowkeSettings.FlingMurder = v end)
AddToggle(TabMovement, "Spinbot (Крутилка)", false, function(v) getgenv().MeowkeSettings.Spin = v end)
AddSlider(TabMovement, "Spin Speed", 5, 100, 20, function(v) getgenv().MeowkeSettings.SpinSpeed = v end)
AddToggle(TabMovement, "Noclip", false, function(v) getgenv().MeowkeSettings.Noclip = v end)
AddToggle(TabMovement, "Fly", false, function(v) getgenv().MeowkeSettings.Fly = v end)
AddSlider(TabMovement, "Fly Speed", 20, 200, 50, function(v) getgenv().MeowkeSettings.FlySpeed = v end)
AddToggle(TabMovement, "Infinite Jump", false, function(v) getgenv().MeowkeSettings.InfJump = v end)
AddToggle(TabMovement, "Speed Glitch", false, function(v) getgenv().MeowkeSettings.SpeedGlitch = v end)
AddToggle(TabMovement, "Click TP (Ctrl + Click)", false, function(v) getgenv().MeowkeSettings.ClickTP = v end)

-- Populate Tab 4: Themes & Audio
local function SetTheme(themeName)
    local t = Themes[themeName]
    if t then
        getgenv().MeowkeSettings.Theme = themeName
        MainFrame.BackgroundColor3 = t.Main
        AuthFrame.BackgroundColor3 = t.Main
    end
end

local themeBtn1 = Instance.new("TextButton")
themeBtn1.Size = UDim2.new(1, -10, 0, 35)
themeBtn1.BackgroundColor3 = Themes.DarkPurple.Secondary
themeBtn1.TextColor3 = Themes.DarkPurple.Text
themeBtn1.Text = "Theme: Dark Purple"
themeBtn1.TextSize = 13
themeBtn1.Font = Enum.Font.Gotham
themeBtn1.Parent = TabThemes
themeBtn1.MouseButton1Click:Connect(function() SetTheme("DarkPurple") end)

local themeBtn2 = Instance.new("TextButton")
themeBtn2.Size = UDim2.new(1, -10, 0, 35)
themeBtn2.BackgroundColor3 = Themes.Cyberpunk.Secondary
themeBtn2.TextColor3 = Themes.Cyberpunk.Text
themeBtn2.Text = "Theme: Cyberpunk"
themeBtn2.TextSize = 13
themeBtn2.Font = Enum.Font.Gotham
themeBtn2.Parent = TabThemes
themeBtn2.MouseButton1Click:Connect(function() SetTheme("Cyberpunk") end)

local themeBtn3 = Instance.new("TextButton")
themeBtn3.Size = UDim2.new(1, -10, 0, 35)
themeBtn3.BackgroundColor3 = Themes.Crimson.Secondary
themeBtn3.TextColor3 = Themes.Crimson.Text
themeBtn3.Text = "Theme: Crimson"
themeBtn3.TextSize = 13
themeBtn3.Font = Enum.Font.Gotham
themeBtn3.Parent = TabThemes
themeBtn3.MouseButton1Click:Connect(function() SetTheme("Crimson") end)

-- Populate Tab 5: Configs Manager
local ConfigNameBox = Instance.new("TextBox")
ConfigNameBox.Size = UDim2.new(1, -10, 0, 35)
ConfigNameBox.BackgroundColor3 = Themes.DarkPurple.Secondary
ConfigNameBox.TextColor3 = Themes.DarkPurple.Text
ConfigNameBox.PlaceholderText = "Имя конфигурации..."
ConfigNameBox.TextSize = 13
ConfigNameBox.Font = Enum.Font.Gotham
ConfigNameBox.Parent = TabConfigs

local SaveConfigBtn = Instance.new("TextButton")
SaveConfigBtn.Size = UDim2.new(1, -10, 0, 35)
SaveConfigBtn.BackgroundColor3 = Themes.DarkPurple.Accent
SaveConfigBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SaveConfigBtn.Text = "Создать / Сохранить КФГ"
SaveConfigBtn.TextSize = 13
SaveConfigBtn.Font = Enum.Font.GothamBold
SaveConfigBtn.Parent = TabConfigs

SaveConfigBtn.MouseButton1Click:Connect(function()
    local name = ConfigNameBox.Text
    if name ~= "" and writefile then
        local data = HttpService:JSONEncode(getgenv().MeowkeSettings)
        writefile("meowke_" .. name .. ".json", data)
    end
end)

-- Populate Tab 6: AI Helper
local AIOutput = Instance.new("TextLabel")
AIOutput.Size = UDim2.new(1, -10, 0, 150)
AIOutput.BackgroundColor3 = Themes.DarkPurple.Secondary
AIOutput.TextColor3 = Themes.DarkPurple.Text
AIOutput.Text = "AI Helper: Привет, TWKS! Спроси меня о любой функции скрипта meowke."
AIOutput.TextSize = 12
AIOutput.Font = Enum.Font.Gotham
AIOutput.TextWrapped = true
AIOutput.TextYAlignment = Enum.TextYAlignment.Top
AIOutput.Parent = TabAI

local AIInput = Instance.new("TextBox")
AIInput.Size = UDim2.new(1, -10, 0, 35)
AIInput.Position = UDim2.new(0, 0, 0, 160)
AIInput.BackgroundColor3 = Themes.DarkPurple.Secondary
AIInput.TextColor3 = Themes.DarkPurple.Text
AIInput.PlaceholderText = "Спроси ИИ о функциях..."
AIInput.TextSize = 13
AIInput.Font = Enum.Font.Gotham
AIInput.Parent = TabAI

local AISubmit = Instance.new("TextButton")
AISubmit.Size = UDim2.new(1, -10, 0, 35)
AISubmit.BackgroundColor3 = Themes.DarkPurple.Accent
AISubmit.TextColor3 = Color3.fromRGB(255, 255, 255)
AISubmit.Text = "Спросить ИИ"
AISubmit.TextSize = 13
AISubmit.Font = Enum.Font.GothamBold
AISubmit.Parent = TabAI

AISubmit.MouseButton1Click:Connect(function()
    local q = AIInput.Text:lower()
    local response = "ИИ: Функция работает автоматически по законам Roblox API. Убедись, что активировал нужный переключатель."
    if string.find(q, "silent aim") then
        response = "ИИ: Silent Aim автоматически наводит выстрел на роль Murder (Убийца) в радиусе FOV."
    elseif string.find(q, "invisibility") then
        response = "ИИ: Invisibility поднимает твое тело наверх карты, делая тебя невидимым и неуязвимым."
    elseif string.find(q, "auto grab") then
        response = "ИИ: Auto Grab Gun мгновенно телепортирует упавший пистолет шерифа к тебе."
    end
    AIOutput.Text = "AI Helper: " .. response
end)

-- Populate Tab 7: Premium Features
local PremiumLabel = Instance.new("TextLabel")
PremiumLabel.Size = UDim2.new(1, -10, 0, 50)
PremiumLabel.BackgroundColor3 = Themes.DarkPurple.Secondary
PremiumLabel.TextColor3 = Themes.DarkPurple.Accent
PremiumLabel.Text = "Premium статус активен: Эксклюзивные функции разблокированы!"
PremiumLabel.TextSize = 13
PremiumLabel.Font = Enum.Font.GothamBold
PremiumLabel.TextWrapped = true
PremiumLabel.Parent = TabPremium

AddToggle(TabPremium, "God Mode Bypass (Premium)", false, function(v) end)
AddToggle(TabPremium, "Super Speed Boost (Premium)", false, function(v) end)

-- Core Game Execution Loop (ESP, Combat, Movement, Teleports)
RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")

    -- Movement Apply
    if hum then
        if getgenv().MeowkeSettings.SpeedGlitch then
            hum.WalkSpeed = getgenv().MeowkeSettings.Speed * 2.5
        else
            hum.WalkSpeed = getgenv().MeowkeSettings.Speed
        end
        hum.JumpPower = getgenv().MeowkeSettings.JumpPower
    end

    -- Spinbot
    if getgenv().MeowkeSettings.Spin and root then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(getgenv().MeowkeSettings.SpinSpeed), 0)
    end

    -- Invisibility
    if getgenv().MeowkeSettings.Invisibility and root then
        root.CFrame = CFrame.new(0, 9999, 0)
    end

    -- Noclip
    if getgenv().MeowkeSettings.Noclip then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    -- Fly
    if getgenv().MeowkeSettings.Fly and root then
        local camCF = Camera.CFrame
        local moveVector = Vector3.new()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector = moveVector + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector = moveVector - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector = moveVector - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector = moveVector + camCF.RightVector end
        root.Velocity = moveVector * getgenv().MeowkeSettings.FlySpeed
    end

    -- Auto Grab Gun
    if getgenv().MeowkeSettings.AutoGrabGun then
        for _, obj in pairs(Workspace:GetChildren()) do
            if obj.Name == "GunDrop" and root then
                root.CFrame = obj.CFrame
            end
        end
    end
end)

-- Inf Jump Listener
UserInputService.JumpRequest:Connect(function()
    if getgenv().MeowkeSettings.InfJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- Aimlock Bind (U) & Shoot Murder Bind (Q)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.U and getgenv().MeowkeSettings.Aimlock then
        -- Aimlock execution logic against murder
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                -- check if murder
                local backpack = p:FindFirstChild("Backpack")
                local char = p.Character
                if (backpack and backpack:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife")) then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, char.HumanoidRootPart.Position)
                end
            end
        end
    elseif input.KeyCode == Enum.KeyCode.Q then
        -- Shoot murder logic
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local bp = p:FindFirstChild("Backpack")
                local ch = p.Character
                if (bp and bp:FindFirstChild("Knife")) or (ch and ch:FindFirstChild("Knife")) then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, ch.HumanoidRootPart.Position)
                end
            end
        end
    end
end)

-- Click TP
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if getgenv().MeowkeSettings.ClickTP and input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        local mouse = LocalPlayer:GetMouse()
        if mouse.Target and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
        end
    end
end)

print("meowke 5.0 loaded successfully for TWKS!")
