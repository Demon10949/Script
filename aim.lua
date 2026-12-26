local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function isTouchDevice()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local ConfigFolder = "UltraAimbotConfig"
local ConfigFile = ConfigFolder .. "/Settings.json"

local DefaultConfig = {
    AimbotEnabled = false,
    CursorMagnetEnabled = false,
    EspEnabled = true,
    WallCheckEnabled = true,
    TeamCheckEnabled = true,
    FriendCheckEnabled = false,
    AutoShootEnabled = false,
    BotEnabled = false,
    BotRadius = 300,
    BotTurnSpeed = 0.35,
    FovRadius = 200,
    TargetPart = "Head",
    GuiPosition = {
        XScale = 0.05,
        XOffset = 0,
        YScale = 0.25,
        YOffset = 0
    }
}

local Config = {}

for key, value in pairs(DefaultConfig) do
    Config[key] = value
end

pcall(function()
    if not isfolder(ConfigFolder) then
        makefolder(ConfigFolder)
    end

    if isfile(ConfigFile) then
        local data = HttpService:JSONDecode(readfile(ConfigFile))

        if type(data) == "table" then
            for key, value in pairs(data) do
                if Config[key] ~= nil and type(value) == type(Config[key]) then
                    Config[key] = value
                end
            end
        end
    end
end)

local AimbotEnabled = Config.AimbotEnabled
local CursorMagnetEnabled = Config.CursorMagnetEnabled

if isTouchDevice() then
    CursorMagnetEnabled = false
end

if not AimbotEnabled then
    CursorMagnetEnabled = false
end

local EspEnabled = Config.EspEnabled
local WallCheckEnabled = Config.WallCheckEnabled
local TeamCheckEnabled = Config.TeamCheckEnabled
local FriendCheckEnabled = Config.FriendCheckEnabled
local AutoShootEnabled = Config.AutoShootEnabled == true

local BotEnabled = Config.BotEnabled == true
local BotRadius = math.clamp(tonumber(Config.BotRadius) or 300, 50, 1000)
local BotTurnSpeed = math.clamp(tonumber(Config.BotTurnSpeed) or 0.35, 0.05, 1)

local ForceFieldCheckEnabled = Config.ForceFieldCheckEnabled

if ForceFieldCheckEnabled == nil then
    ForceFieldCheckEnabled = true
end

local SavedFovRadius = math.clamp(tonumber(Config.FovRadius) or 200, 10, 600)
local FovRadius = SavedFovRadius
local FovCircleVisible = Config.FovCircleVisible ~= false

if CursorMagnetEnabled then
    FovRadius = 90
end

local TargetPart = Config.TargetPart

local bodyParts = {
    "Head",
    "Torso",
    "HumanoidRootPart"
}

local currentPartIndex = 1

for i, part in ipairs(bodyParts) do
    if part == TargetPart then
        currentPartIndex = i
        break
    end
end

local espBoxes = {}

local function saveConfig()
    Config.AimbotEnabled = AimbotEnabled
    Config.CursorMagnetEnabled = CursorMagnetEnabled
    Config.EspEnabled = EspEnabled
    Config.WallCheckEnabled = WallCheckEnabled
    Config.TeamCheckEnabled = TeamCheckEnabled
    Config.FriendCheckEnabled = FriendCheckEnabled
    Config.AutoShootEnabled = AutoShootEnabled
    Config.BotEnabled = BotEnabled
    Config.BotRadius = BotRadius
    Config.BotTurnSpeed = BotTurnSpeed
    Config.ForceFieldCheckEnabled = ForceFieldCheckEnabled
    Config.FovRadius = CursorMagnetEnabled and SavedFovRadius or FovRadius
    Config.FovCircleVisible = FovCircleVisible
    Config.TargetPart = TargetPart

    pcall(function()
        if not isfolder(ConfigFolder) then
            makefolder(ConfigFolder)
        end

        writefile(ConfigFile, HttpService:JSONEncode(Config))
    end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltraAimbotMenuGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local NotificationContainer = Instance.new("Frame")
NotificationContainer.Size = UDim2.new(0, 420, 0, 100)
NotificationContainer.Position = UDim2.new(0.5, -210, 0, 0)
NotificationContainer.BackgroundTransparency = 1
NotificationContainer.Parent = ScreenGui

local function showLoadNotification()
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 400, 0, 42)
    label.Position = UDim2.new(0, 10, 0, -55)
    label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    label.BackgroundTransparency = 0.05
    label.BorderSizePixel = 1
    label.BorderColor3 = Color3.fromRGB(0, 153, 255)
    label.Text = "Ultra Aimbot loaded"
    label.TextColor3 = Color3.fromRGB(235, 235, 235)
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 17
    label.Parent = NotificationContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = label

    local enterTween = TweenService:Create(
        label,
        TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        {
            Position = UDim2.new(0, 10, 0, 10)
        }
    )

    enterTween:Play()
    enterTween.Completed:Wait()
    task.wait(1.5)

    local exitTween = TweenService:Create(
        label,
        TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
        {
            Position = UDim2.new(0, 10, 0, -55)
        }
    )

    exitTween:Play()
    exitTween.Completed:Wait()
    label:Destroy()
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 490)
local savedPosition = Config.GuiPosition

MainFrame.Position = UDim2.new(
    savedPosition.XScale,
    savedPosition.XOffset,
    savedPosition.YScale,
    savedPosition.YOffset
)

local MainScale = Instance.new("UIScale")
MainScale.Scale = 1
MainScale.Parent = MainFrame

MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(0, 102, 204)
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local function saveGuiPosition()
    local pos = MainFrame.Position

    Config.GuiPosition = {
        XScale = pos.X.Scale,
        XOffset = pos.X.Offset,
        YScale = pos.Y.Scale,
        YOffset = pos.Y.Offset
    }

    saveConfig()
end

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -35, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Title.Text = "  SMART AIMBOT + ESP (F1)"
Title.TextColor3 = Color3.fromRGB(0, 153, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 35, 0, 35)
CloseButton.Position = UDim2.new(1, -35, 0, 0)
CloseButton.BackgroundColor3 = Color3.fromRGB(30, 10, 10)
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 50, 50)
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.TextSize = 18
CloseButton.Parent = MainFrame

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 30, 0, 35)
MinimizeButton.Position = UDim2.new(1, -65, 0, 0)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Color3.fromRGB(0, 153, 255)
MinimizeButton.Font = Enum.Font.SourceSansBold
MinimizeButton.TextSize = 24
MinimizeButton.Parent = MainFrame
MinimizeButton.Visible = isTouchDevice()

local menuCollapsed = false
local expandedSize = MainFrame.Size
local collapsedSize = UDim2.new(expandedSize.X.Scale, expandedSize.X.Offset, 0, 35)

local function setMenuCollapsed(collapsed)
    if not isTouchDevice() then
        menuCollapsed = false
        MinimizeButton.Visible = false
        MainFrame.Size = expandedSize
        return
    end

    MinimizeButton.Visible = true
    menuCollapsed = collapsed

    for _, child in ipairs(MainFrame:GetChildren()) do
        if child ~= Title and child ~= CloseButton and child ~= MinimizeButton then
            if child:IsA("GuiObject") then
                child.Visible = not collapsed

                if child.Name == "CursorToggleBtn" then
                    child.Visible = not collapsed and not isTouchDevice()
                end
            end
        end
    end

    MainFrame.Size = collapsed and collapsedSize or expandedSize
    MinimizeButton.Text = collapsed and "+" or "−"
    MinimizeButton.TextSize = collapsed and 20 or 24
end

MinimizeButton.Activated:Connect(function()
    if isTouchDevice() then
        setMenuCollapsed(not menuCollapsed)
    end
end)

local function updateResponsiveLayout()
    local camera = workspace.CurrentCamera

    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local touchDevice = isTouchDevice()

    MinimizeButton.Visible = touchDevice

    if touchDevice then
        CursorMagnetEnabled = false

        local scaleX = viewport.X / 360
        local scaleY = viewport.Y / 590

        MainScale.Scale = math.clamp(math.min(scaleX, scaleY), 0.62, 0.95)
    else
        MainScale.Scale = 1
        setMenuCollapsed(false)
    end
end

updateResponsiveLayout()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
end

UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(updateResponsiveLayout)
UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(updateResponsiveLayout)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 30)
StatusLabel.Position = UDim2.new(0, 0, 0, 40)
StatusLabel.BackgroundTransparency = 1
StatusLabel.TextColor3 = Color3.fromRGB(200, 50, 50)
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.TextSize = 16
StatusLabel.Parent = MainFrame

local FovLabel = Instance.new("TextButton")
FovLabel.Size = UDim2.new(0, 120, 0, 30)
FovLabel.Position = UDim2.new(0, 10, 0, 80)
FovLabel.BackgroundTransparency = 1
FovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FovLabel.TextXAlignment = Enum.TextXAlignment.Left
FovLabel.Font = Enum.Font.SourceSans
FovLabel.TextSize = 16
FovLabel.AutoButtonColor = false
FovLabel.Parent = MainFrame

local FovMinus = Instance.new("TextButton")
FovMinus.Size = UDim2.new(0, 30, 0, 25)
FovMinus.Position = UDim2.new(0, 150, 0, 82)
FovMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FovMinus.TextColor3 = Color3.fromRGB(0, 153, 255)
FovMinus.Text = "-"
FovMinus.Font = Enum.Font.SourceSansBold
FovMinus.TextSize = 16
FovMinus.Parent = MainFrame

local FovPlus = Instance.new("TextButton")
FovPlus.Size = UDim2.new(0, 30, 0, 25)
FovPlus.Position = UDim2.new(0, 190, 0, 82)
FovPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FovPlus.TextColor3 = Color3.fromRGB(0, 153, 255)
FovPlus.Text = "+"
FovPlus.Font = Enum.Font.SourceSansBold
FovPlus.TextSize = 16
FovPlus.Parent = MainFrame

local FovInput = Instance.new("TextBox")
FovInput.Size = UDim2.new(0, 45, 0, 25)
FovInput.Position = UDim2.new(0, 225, 0, 82)
FovInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FovInput.TextColor3 = Color3.fromRGB(255, 255, 255)
FovInput.PlaceholderText = "..."
FovInput.Text = ""
FovInput.Font = Enum.Font.SourceSans
FovInput.TextSize = 14
FovInput.ClearTextOnFocus = true
FovInput.Parent = MainFrame

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(0, 120, 0, 30)
TargetLabel.Position = UDim2.new(0, 10, 0, 120)
TargetLabel.BackgroundTransparency = 1
TargetLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
TargetLabel.TextXAlignment = Enum.TextXAlignment.Left
TargetLabel.Font = Enum.Font.SourceSans
TargetLabel.TextSize = 16
TargetLabel.Parent = MainFrame

local TargetToggleBtn = Instance.new("TextButton")
TargetToggleBtn.Size = UDim2.new(0, 100, 0, 25)
TargetToggleBtn.Position = UDim2.new(0, 150, 0, 122)
TargetToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TargetToggleBtn.TextColor3 = Color3.fromRGB(0, 153, 255)
TargetToggleBtn.Text = "Change"
TargetToggleBtn.Font = Enum.Font.SourceSans
TargetToggleBtn.TextSize = 14
TargetToggleBtn.Parent = MainFrame

local EspToggleBtn = Instance.new("TextButton")
EspToggleBtn.Size = UDim2.new(0, 120, 0, 25)
EspToggleBtn.Position = UDim2.new(0, 10, 0, 162)
EspToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
EspToggleBtn.Font = Enum.Font.SourceSansBold
EspToggleBtn.TextSize = 14
EspToggleBtn.Parent = MainFrame

local AimbotToggleBtn = Instance.new("TextButton")
AimbotToggleBtn.Size = UDim2.new(0, 120, 0, 25)
AimbotToggleBtn.Position = UDim2.new(0, 145, 0, 162)
AimbotToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
AimbotToggleBtn.Font = Enum.Font.SourceSansBold
AimbotToggleBtn.TextSize = 14
AimbotToggleBtn.Parent = MainFrame

local CursorToggleBtn = Instance.new("TextButton")
CursorToggleBtn.Size = UDim2.new(0, 120, 0, 25)
CursorToggleBtn.Position = UDim2.new(0, 10, 0, 200)
CursorToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
CursorToggleBtn.Font = Enum.Font.SourceSansBold
CursorToggleBtn.TextSize = 14
CursorToggleBtn.Parent = MainFrame

local WallToggleBtn = Instance.new("TextButton")
WallToggleBtn.Size = UDim2.new(0, 120, 0, 25)
WallToggleBtn.Position = UDim2.new(0, 145, 0, 200)
WallToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
WallToggleBtn.Font = Enum.Font.SourceSansBold
WallToggleBtn.TextSize = 14
WallToggleBtn.Parent = MainFrame

local TeamToggleBtn = Instance.new("TextButton")
TeamToggleBtn.Size = UDim2.new(0, 120, 0, 25)
TeamToggleBtn.Position = UDim2.new(0, 10, 0, 238)
TeamToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TeamToggleBtn.Font = Enum.Font.SourceSansBold
TeamToggleBtn.TextSize = 14
TeamToggleBtn.Parent = MainFrame

local FriendToggleBtn = Instance.new("TextButton")
FriendToggleBtn.Size = UDim2.new(0, 120, 0, 25)
FriendToggleBtn.Position = UDim2.new(0, 145, 0, 238)
FriendToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FriendToggleBtn.Font = Enum.Font.SourceSansBold
FriendToggleBtn.TextSize = 14
FriendToggleBtn.Parent = MainFrame

local ForceFieldToggleBtn = Instance.new("TextButton")
ForceFieldToggleBtn.Size = UDim2.new(0, 120, 0, 25)
ForceFieldToggleBtn.Position = UDim2.new(0, 10, 0, 275)
ForceFieldToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ForceFieldToggleBtn.BorderColor3 = Color3.fromRGB(0, 102, 204)
ForceFieldToggleBtn.Font = Enum.Font.SourceSansBold
ForceFieldToggleBtn.TextSize = 14
ForceFieldToggleBtn.Parent = MainFrame

local FovCircleToggleBtn = Instance.new("TextButton")
FovCircleToggleBtn.Size = UDim2.new(0, 120, 0, 25)
FovCircleToggleBtn.Position = UDim2.new(0, 145, 0, 275)
FovCircleToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FovCircleToggleBtn.BorderColor3 = Color3.fromRGB(0, 102, 204)
FovCircleToggleBtn.Font = Enum.Font.SourceSansBold
FovCircleToggleBtn.TextSize = 14
FovCircleToggleBtn.Parent = MainFrame

local AutoShootToggleBtn = Instance.new("TextButton")
AutoShootToggleBtn.Size = UDim2.new(0, 255, 0, 25)
AutoShootToggleBtn.Position = UDim2.new(0, 10, 0, 310)
AutoShootToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
AutoShootToggleBtn.BorderColor3 = Color3.fromRGB(0, 102, 204)
AutoShootToggleBtn.Font = Enum.Font.SourceSansBold
AutoShootToggleBtn.TextSize = 14
AutoShootToggleBtn.Parent = MainFrame

local BotToggleBtn = Instance.new("TextButton")
BotToggleBtn.Size = UDim2.new(0, 255, 0, 25)
BotToggleBtn.Position = UDim2.new(0, 10, 0, 342)
BotToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
BotToggleBtn.BorderColor3 = Color3.fromRGB(0, 102, 204)
BotToggleBtn.Font = Enum.Font.SourceSansBold
BotToggleBtn.TextSize = 14
BotToggleBtn.Parent = MainFrame

local BotRadiusLabel = Instance.new("TextLabel")
BotRadiusLabel.Size = UDim2.new(0, 130, 0, 22)
BotRadiusLabel.Position = UDim2.new(0, 10, 0, 372)
BotRadiusLabel.BackgroundTransparency = 1
BotRadiusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
BotRadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
BotRadiusLabel.Font = Enum.Font.SourceSans
BotRadiusLabel.TextSize = 14
BotRadiusLabel.Text = "Bot Radius: " .. BotRadius
BotRadiusLabel.Parent = MainFrame

local BotRadiusMinus = Instance.new("TextButton")
BotRadiusMinus.Size = UDim2.new(0, 30, 0, 22)
BotRadiusMinus.Position = UDim2.new(0, 150, 0, 372)
BotRadiusMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
BotRadiusMinus.TextColor3 = Color3.fromRGB(0, 153, 255)
BotRadiusMinus.Text = "-"
BotRadiusMinus.Font = Enum.Font.SourceSansBold
BotRadiusMinus.TextSize = 16
BotRadiusMinus.Parent = MainFrame

local BotRadiusPlus = Instance.new("TextButton")
BotRadiusPlus.Size = UDim2.new(0, 30, 0, 22)
BotRadiusPlus.Position = UDim2.new(0, 190, 0, 372)
BotRadiusPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
BotRadiusPlus.TextColor3 = Color3.fromRGB(0, 153, 255)
BotRadiusPlus.Text = "+"
BotRadiusPlus.Font = Enum.Font.SourceSansBold
BotRadiusPlus.TextSize = 16
BotRadiusPlus.Parent = MainFrame

local BotRadiusInput = Instance.new("TextBox")
BotRadiusInput.Size = UDim2.new(0, 45, 0, 22)
BotRadiusInput.Position = UDim2.new(0, 225, 0, 372)
BotRadiusInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
BotRadiusInput.TextColor3 = Color3.fromRGB(255, 255, 255)
BotRadiusInput.PlaceholderText = "..."
BotRadiusInput.Text = ""
BotRadiusInput.Font = Enum.Font.SourceSans
BotRadiusInput.TextSize = 14
BotRadiusInput.ClearTextOnFocus = true
BotRadiusInput.Parent = MainFrame

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -20, 0, 90)
InfoLabel.Position = UDim2.new(0, 10, 0, 398)
InfoLabel.BackgroundTransparency = 1
InfoLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
InfoLabel.Text = "F1 - Menu  |  F2 - Aimbot\nF3 - Magnet Cursor  |  F4 - Auto Shoot\nF5 - Bot (camera lock, no shooting)"
InfoLabel.Font = Enum.Font.SourceSans
InfoLabel.TextSize = 14
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.Parent = MainFrame

local FOVDrawing = Drawing.new("Circle")
FOVDrawing.Visible = true
FOVDrawing.Radius = FovRadius
FOVDrawing.Color = Color3.fromRGB(0, 102, 204)
FOVDrawing.Thickness = 1
FOVDrawing.Filled = false
FOVDrawing.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

pcall(function()
    FOVDrawing.NumSides = 96
end)

local dragging = false
local dragStart = nil
local startPos = nil
local dragInputType = nil

local function updateDrag(position)
    if not dragging or not dragStart or not startPos then
        return
    end

    local scale = math.max(MainScale.Scale, 0.01)
    local delta = (position - dragStart) / scale

    MainFrame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        dragInputType = input.UserInputType
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then
        return
    end

    if dragInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateDrag(input.Position)
    elseif dragInputType == Enum.UserInputType.Touch
        and input.UserInputType == Enum.UserInputType.Touch then
        updateDrag(input.Position)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if (dragInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1)
        or (dragInputType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
		saveGuiPosition()
        dragStart = nil
        startPos = nil
        dragInputType = nil
    end
end)

local function isPlayerValid(player)
    if not player or player == LocalPlayer then
        return false
    end

    if player.Parent ~= Players then
        return false
    end

    if not player.Character or player.Character.Parent ~= workspace then
        return false
    end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not rootPart then
        return false
    end

    return humanoid.Health > 1
end

local function createESP(player)
    if player == LocalPlayer then
        return
    end

    if espBoxes[player] then
        for _, highlight in ipairs(espBoxes[player]) do
            pcall(function()
                highlight:Destroy()
            end)
        end
    end

    espBoxes[player] = {
        Character = nil,
        Highlights = {}
    }
end

local function removeESP(player)
    if espBoxes[player] then
        for _, highlight in ipairs(espBoxes[player].Highlights) do
            pcall(function()
                highlight:Destroy()
            end)
        end

        espBoxes[player] = nil
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        createESP(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        createESP(player)
    end
end)

Players.PlayerRemoving:Connect(removeESP)

local function isFriend(player)
    local success, result = pcall(function()
        return LocalPlayer:IsFriendsWith(player.UserId)
    end)

    return success and result
end

local function getESPColor(player)
    if TeamCheckEnabled and player.Team == LocalPlayer.Team then
        return Color3.fromRGB(50, 255, 50)
    end

    if FriendCheckEnabled and isFriend(player) then
        return Color3.fromRGB(50, 255, 50)
    end

    return Color3.fromRGB(255, 50, 50)
end

local function rebuildESPParts(player, data)
    for _, highlight in ipairs(data.Highlights) do
        pcall(function()
            highlight:Destroy()
        end)
    end

    data.Highlights = {}
    data.Character = player.Character

    if not data.Character then
        return
    end

    local color = getESPColor(player)

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Player"
    highlight.Adornee = data.Character
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.25
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = true
    highlight.Parent = workspace

    table.insert(data.Highlights, highlight)
end

local function updateESP()
    for player, data in pairs(espBoxes) do
        if player == LocalPlayer then
            continue
        end

        if EspEnabled and isPlayerValid(player) and player.Character then
            if data.Character ~= player.Character then
                rebuildESPParts(player, data)
            end

            local color = getESPColor(player)

            for _, highlight in ipairs(data.Highlights) do
                if highlight and highlight.Parent then
                    highlight.FillColor = color
                    highlight.OutlineColor = color
                    highlight.Enabled = true
                end
            end
        else
            for _, highlight in ipairs(data.Highlights) do
                if highlight then
                    highlight.Enabled = false
                end
            end
        end
    end
end

local function isVisible(targetPartObj, targetCharacter)
    if not WallCheckEnabled then
        return true
    end

    local origin = Camera.CFrame.Position
    local direction = targetPartObj.Position - origin

    local ignored = {
        LocalPlayer.Character,
        targetCharacter,
        Camera
    }

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.IgnoreWater = true

    for _ = 1, 50 do
        raycastParams.FilterDescendantsInstances = ignored

        local result = workspace:Raycast(
            origin,
            direction,
            raycastParams
        )

        if not result then
            return true
        end

        local hit = result.Instance

        if hit:IsDescendantOf(targetCharacter) then
            return true
        end

        if hit.CanCollide == false then
            table.insert(ignored, hit)
        else
            return false
        end
    end

    return false
end

local function canTarget(player)
    if not isPlayerValid(player) then
        return false
    end

    if TeamCheckEnabled and player.Team == LocalPlayer.Team then
        return false
    end

    if FriendCheckEnabled and isFriend(player) then
        return false
    end

    if ForceFieldCheckEnabled then
        local character = player.Character

        if character and character:FindFirstChildOfClass("ForceField") then
            return false
        end
    end

    return true
end

local function getTargetPart(player)
    if not player.Character then
        return nil
    end

    local actualPart = TargetPart

    if TargetPart == "Torso" and player.Character:FindFirstChild("UpperTorso") then
        actualPart = "UpperTorso"
    end

    return player.Character:FindFirstChild(actualPart)
end

local function getBestTarget()
    local bestTargetPlayer = nil
    local lowestHealth = math.huge
    local screenCenter

    if not isTouchDevice() and ((AimbotEnabled and CursorMagnetEnabled) or AutoShootEnabled) then
        screenCenter = UserInputService:GetMouseLocation()
    else
        screenCenter = Vector2.new(
            Camera.ViewportSize.X / 2,
            Camera.ViewportSize.Y / 2
        )
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if canTarget(player) then
            local part = getTargetPart(player)
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

            if part and humanoid then
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)

                if onScreen and screenPos.Z > 0 then
                    local distanceToCenter = (
                        Vector2.new(screenPos.X, screenPos.Y) - screenCenter
                    ).Magnitude

                    if distanceToCenter <= FovRadius then
                        if isVisible(part, player.Character) then
                            if humanoid.Health < lowestHealth then
                                lowestHealth = humanoid.Health
                                bestTargetPlayer = player
                            end
                        end
                    end
                end
            end
        end
    end

    return bestTargetPlayer
end

local function getBotTarget()
    local origin = Camera.CFrame.Position
    local candidates = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if canTarget(player) then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local part = getTargetPart(player)

            if part and humanoid and humanoid.Health > 0 then
                local dist = (part.Position - origin).Magnitude

                if dist <= BotRadius and isVisible(part, character) then
                    table.insert(candidates, {
                        Player = player,
                        Part = part,
                        Distance = dist,
                        Health = humanoid.Health
                    })
                end
            end
        end
    end

    table.sort(candidates, function(a, b)
        if math.abs(a.Distance - b.Distance) < 0.5 then
            return a.Health < b.Health
        end
        return a.Distance < b.Distance
    end)

    return candidates[1] and candidates[1].Player or nil
end

local function moveCursorToTarget(targetPart)
    if not targetPart then
        return
    end

    if type(mousemoverel) ~= "function" then
        return
    end

    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)

    if not onScreen or screenPos.Z <= 0 then
        return
    end

    local mousePosition = UserInputService:GetMouseLocation()

    local deltaX = screenPos.X - mousePosition.X
    local deltaY = screenPos.Y - mousePosition.Y

    local strength = 0.85
    local maxStep = 60

    local moveX = math.clamp(deltaX * strength, -maxStep, maxStep)
    local moveY = math.clamp(deltaY * strength, -maxStep, maxStep)

    if math.abs(moveX) > 0.2 or math.abs(moveY) > 0.2 then
        mousemoverel(moveX, moveY)
    end
end

local function updateUI()
    FovLabel.Text = "FOV: " .. FovRadius
    FOVDrawing.Radius = FovRadius
    FOVDrawing.Visible = FovCircleVisible

    FovCircleToggleBtn.Text = "FOV Circle: " .. (FovCircleVisible and "ON" or "OFF")
    FovCircleToggleBtn.TextColor3 = FovCircleVisible and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    TargetLabel.Text = "Target: " .. TargetPart

    AimbotToggleBtn.Text = "Aimbot: " .. (AimbotEnabled and "ON" or "OFF")
    AimbotToggleBtn.TextColor3 = AimbotEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    EspToggleBtn.Text = "ESP: " .. (EspEnabled and "ON" or "OFF")
    EspToggleBtn.TextColor3 = EspEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    CursorToggleBtn.Visible = not isTouchDevice()
    CursorToggleBtn.Text = "Magnet Cursor: " .. (CursorMagnetEnabled and "ON" or "OFF")
    CursorToggleBtn.TextColor3 = CursorMagnetEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    if isTouchDevice() then
        InfoLabel.Text = "F1 - Menu  |  F2 - Aimbot\nF4 - Auto Shoot  |  F5 - Bot (camera lock)"
    else
        InfoLabel.Text = "F1 - Menu  |  F2 - Aimbot\nF3 - Magnet Cursor  |  F4 - Auto Shoot\nF5 - Bot (camera lock, no shooting)"
    end

    WallToggleBtn.Text = "Wall Check: " .. (WallCheckEnabled and "ON" or "OFF")
    WallToggleBtn.TextColor3 = WallCheckEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    TeamToggleBtn.Text = "Team Check: " .. (TeamCheckEnabled and "ON" or "OFF")
    TeamToggleBtn.TextColor3 = TeamCheckEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    FriendToggleBtn.Text = "Friend Check: " .. (FriendCheckEnabled and "ON" or "OFF")
    FriendToggleBtn.TextColor3 = FriendCheckEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    ForceFieldToggleBtn.Text = "ForceField Check: " .. (ForceFieldCheckEnabled and "ON" or "OFF")
    ForceFieldToggleBtn.TextColor3 = ForceFieldCheckEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    AutoShootToggleBtn.Text = "Auto Shoot: " .. (AutoShootEnabled and "ON" or "OFF")
    AutoShootToggleBtn.TextColor3 = AutoShootEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    BotToggleBtn.Text = "Bot (F5): " .. (BotEnabled and "ON" or "OFF")
    BotToggleBtn.TextColor3 = BotEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)

    BotRadiusLabel.Text = "Bot Radius: " .. BotRadius

    StatusLabel.Text = "Aimbot: " .. (AimbotEnabled and "ON" or "OFF")
    StatusLabel.TextColor3 = AimbotEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
end

FovLabel.MouseButton1Click:Connect(function()
    FovInput:CaptureFocus()
end)

FovInput.FocusLost:Connect(function()
    local value = tonumber(FovInput.Text)

    if value then
        FovRadius = math.clamp(math.floor(value), 10, 600)
        FovInput.Text = ""
        saveConfig()
        updateUI()
    end
end)

FovPlus.MouseButton1Click:Connect(function()
    FovRadius = math.clamp(FovRadius + 5, 10, 600)
    saveConfig()
    updateUI()
end)

FovMinus.MouseButton1Click:Connect(function()
    FovRadius = math.clamp(FovRadius - 5, 10, 600)
    saveConfig()
    updateUI()
end)

TargetToggleBtn.MouseButton1Click:Connect(function()
    currentPartIndex = currentPartIndex + 1

    if currentPartIndex > #bodyParts then
        currentPartIndex = 1
    end

    TargetPart = bodyParts[currentPartIndex]
    saveConfig()
    updateUI()
end)

EspToggleBtn.MouseButton1Click:Connect(function()
    EspEnabled = not EspEnabled
    saveConfig()
    updateUI()
end)

AimbotToggleBtn.MouseButton1Click:Connect(function()
    AimbotEnabled = not AimbotEnabled

    if not AimbotEnabled then
	    AutoShootEnabled = false
        CursorMagnetEnabled = false
        FovRadius = SavedFovRadius
    end

    saveConfig()
    updateUI()
end)

CursorToggleBtn.MouseButton1Click:Connect(function()
    if not AimbotEnabled then
        CursorMagnetEnabled = false
    else
        CursorMagnetEnabled = not CursorMagnetEnabled

        if CursorMagnetEnabled then
            SavedFovRadius = FovRadius
            FovRadius = 90
        else
            FovRadius = SavedFovRadius
        end
    end

    saveConfig()
    updateUI()
end)

WallToggleBtn.MouseButton1Click:Connect(function()
    WallCheckEnabled = not WallCheckEnabled
    saveConfig()
    updateUI()
end)

TeamToggleBtn.MouseButton1Click:Connect(function()
    TeamCheckEnabled = not TeamCheckEnabled
    saveConfig()
    updateUI()
end)

FriendToggleBtn.MouseButton1Click:Connect(function()
    FriendCheckEnabled = not FriendCheckEnabled
    saveConfig()
    updateUI()
end)

ForceFieldToggleBtn.MouseButton1Click:Connect(function()
    ForceFieldCheckEnabled = not ForceFieldCheckEnabled
    saveConfig()
    updateUI()
end)

FovCircleToggleBtn.MouseButton1Click:Connect(function()
    FovCircleVisible = not FovCircleVisible
    saveConfig()
    updateUI()
end)

local activeShootTarget = nil
local nextShotTime = 0

AutoShootToggleBtn.MouseButton1Click:Connect(function()
    if not AimbotEnabled then
        AutoShootEnabled = false
        updateUI()
        return
    end

    AutoShootEnabled = not AutoShootEnabled

    if not AutoShootEnabled then
        activeShootTarget = nil
    end

    saveConfig()
    updateUI()
end)

BotToggleBtn.MouseButton1Click:Connect(function()
    BotEnabled = not BotEnabled
    saveConfig()
    updateUI()
end)

BotRadiusMinus.MouseButton1Click:Connect(function()
    BotRadius = math.clamp(BotRadius - 25, 50, 1000)
    saveConfig()
    updateUI()
end)

BotRadiusPlus.MouseButton1Click:Connect(function()
    BotRadius = math.clamp(BotRadius + 25, 50, 1000)
    saveConfig()
    updateUI()
end)

BotRadiusInput.FocusLost:Connect(function()
    local value = tonumber(BotRadiusInput.Text)

    if value then
        BotRadius = math.clamp(math.floor(value), 50, 1000)
        BotRadiusInput.Text = ""
        saveConfig()
        updateUI()
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed and input.KeyCode ~= Enum.KeyCode.F3 then
        return
    end

    if input.KeyCode == Enum.KeyCode.F1 then
        MainFrame.Visible = not MainFrame.Visible

    elseif input.KeyCode == Enum.KeyCode.F2 then
        AimbotEnabled = not AimbotEnabled

        if not AimbotEnabled then
		    AutoShootEnabled = false
            CursorMagnetEnabled = false
            FovRadius = SavedFovRadius
        end

        saveConfig()
        updateUI()

    elseif input.KeyCode == Enum.KeyCode.F3 and not isTouchDevice() then
        CursorMagnetEnabled = not CursorMagnetEnabled

        if CursorMagnetEnabled then
            AimbotEnabled = true
            SavedFovRadius = FovRadius
            FovRadius = 90
        else
            FovRadius = SavedFovRadius
        end

        saveConfig()
        updateUI()

    elseif input.KeyCode == Enum.KeyCode.F4 then
        AutoShootEnabled = not AutoShootEnabled

        if not AutoShootEnabled then
            activeShootTarget = nil
        end

        saveConfig()
        updateUI()

    elseif input.KeyCode == Enum.KeyCode.F5 then
        BotEnabled = not BotEnabled
        saveConfig()
        updateUI()
    end
end)

local autoMouseHeld = false
local lastAutoPressTime = 0
local AUTO_PRESS_REFRESH = 0.65

local function releaseAutoShoot()
    -- Отпускаем ЛКМ только если Auto Shoot сам нажал её.
    if not autoMouseHeld then
        return
    end

    autoMouseHeld = false

    if type(mouse1release) == "function" then
        pcall(mouse1release)
    end
end

local function performAutoShot()
    if isTouchDevice() then
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")

        if tool then
            pcall(function()
                tool:Activate()
            end)
        end

        return
    end

    if type(mouse1press) == "function" and type(mouse1release) == "function" then
        local now = os.clock()

        -- Периодически обновляем удержание, чтобы оно не зависало,
        -- если исполнитель или игра потеряли состояние нажатой кнопки.
        if autoMouseHeld and now - lastAutoPressTime >= AUTO_PRESS_REFRESH then
            releaseAutoShoot()
        end

        if not autoMouseHeld then
            local ok = pcall(mouse1press)

            if ok then
                autoMouseHeld = true
                lastAutoPressTime = now
            end
        end
    elseif type(mouse1click) == "function" then
        -- Запасной вариант для среды, где доступны только одиночные клики.
        pcall(mouse1click)
    end
end

local function isShootTargetValid(player)
    if not AutoShootEnabled or not canTarget(player) then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local targetPart = getTargetPart(player)

    if not character or not humanoid or humanoid.Health <= 0 then
        return false
    end

    if not targetPart or not targetPart:IsDescendantOf(character) then
        return false
    end

    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)

    if not onScreen or screenPos.Z <= 0 then
        return false
    end

    local screenCenter

    if not isTouchDevice() and ((AimbotEnabled and CursorMagnetEnabled) or AutoShootEnabled) then
        screenCenter = UserInputService:GetMouseLocation()
    else
        screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end

    local distanceToCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude

    if distanceToCenter > FovRadius then
        return false
    end

    if not isVisible(targetPart, character) then
        return false
    end

    return true
end

local function faceBotTarget(targetPlayer)
    local part = getTargetPart(targetPlayer)

    if not part then
        return
    end

    local currentPos = Camera.CFrame.Position
    local desired = CFrame.new(currentPos, part.Position)
    Camera.CFrame = Camera.CFrame:Lerp(desired, BotTurnSpeed)
end

local renderConnection

CloseButton.MouseButton1Click:Connect(function()
    if renderConnection then
        renderConnection:Disconnect()
    end

    if FOVDrawing then
        FOVDrawing:Remove()
    end

    for _, data in pairs(espBoxes) do
        if data.Highlights then
            for _, highlight in ipairs(data.Highlights) do
                pcall(function()
                    highlight:Destroy()
                end)
            end
        end
    end

    espBoxes = {}

    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end

    script:Destroy()
end)

updateUI()
task.spawn(showLoadNotification)

renderConnection = RunService.RenderStepped:Connect(function()
    if FOVDrawing then
        if not isTouchDevice() and AimbotEnabled and CursorMagnetEnabled then
            FOVDrawing.Position = UserInputService:GetMouseLocation()
        else
            FOVDrawing.Position = Vector2.new(
                Camera.ViewportSize.X / 2,
                Camera.ViewportSize.Y / 2
            )
        end
    end

    updateESP()

    local targetPlayer

    if AimbotEnabled or CursorMagnetEnabled or AutoShootEnabled then
        targetPlayer = getBestTarget()
    end

    local shootTargetValid = AutoShootEnabled
        and targetPlayer ~= nil
        and isShootTargetValid(targetPlayer)

    if shootTargetValid then
        if activeShootTarget ~= targetPlayer then
            -- При смене цели отпускаем старое удержание и начинаем заново.
            releaseAutoShoot()
            activeShootTarget = targetPlayer
            nextShotTime = 0
        end

        if os.clock() >= nextShotTime then
            performAutoShot()
            nextShotTime = os.clock() + 0.12
        end
    else
        -- Нет актуальной цели: сразу отпускаем ЛКМ и очищаем состояние.
        activeShootTarget = nil
        nextShotTime = 0
        releaseAutoShoot()
    end

    if targetPlayer and targetPlayer.Character then
        local targetPartObj = getTargetPart(targetPlayer)

        if targetPartObj then
            if AimbotEnabled and not CursorMagnetEnabled then
                Camera.CFrame = CFrame.new(
                    Camera.CFrame.Position,
                    targetPartObj.Position
                )

            elseif not isTouchDevice() and AimbotEnabled and CursorMagnetEnabled then
                moveCursorToTarget(targetPartObj)
            end
        end
    end

    if BotEnabled then
        local t = getBotTarget()

        if t then
            faceBotTarget(t)
        end
    end
end)
