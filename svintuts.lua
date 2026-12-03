-- СВИНТУЦ FLY ULTIMATE V8 🐷
-- FLY + NOCLIP + ESP + TOGGLE AIM LOCK + KEYBINDS + PIG GUI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local KEY = "1488228"

local Purple = Color3.fromRGB(155, 80, 255)
local Background = Color3.fromRGB(15, 15, 23)
local Panel = Color3.fromRGB(24, 24, 36)
local TextColor = Color3.fromRGB(245, 242, 255)

local FlyEnabled = false
local NoclipEnabled = false
local ESPEnabled = false
local Speed = 50

-- AIMBOT SETTINGS
local AimbotEnabled = false
local AimActive = false -- Q toggles aiming; no key holding required
local AimKey = Enum.KeyCode.Q
local AimMode = "Camera" -- Camera / Mouse
local AimPart = "Head"
local AimFOV = 120
local AimSmoothness = 8
local AimMaxDistance = 1000
local AimTeamCheck = true
local AimWallCheck = true
local AimPrediction = false
local AimPredictionTime = 0.12
local AimTargetLock = true
local AimShowFOV = true
local AimPriority = "Center" -- Center / Distance
local LockedTarget = nil
local AimCircle = nil
local AimRenderConnection = nil

-- WALK SPEED
local WalkSpeedEnabled = false
local WalkSpeedValue = 32
local DefaultWalkSpeed = 16

local FlyKey = Enum.KeyCode.F
local NoclipKey = Enum.KeyCode.N
local ESPKey = Enum.KeyCode.E

local WaitingForBind = nil

local Character, Humanoid, Root
local FlyConnection, NoclipConnection
local BV, BG
local OldAutoRotate = true
local OldCollisions = {}
local ESPObjects = {}
local ESPConnections = {}

local FlyButton, NoclipButton, ESPButton, WalkSpeedButton
local FlyBindButton, NoclipBindButton, ESPBindButton, AimBindButton

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function tween(obj, props)
    TweenService:Create(
        obj,
        TweenInfo.new(0.2, Enum.EasingStyle.Quart),
        props
    ):Play()
end

local function updateCharacter()
    local character = Player.Character or Player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid", 10)
    local root = character:WaitForChild("HumanoidRootPart", 10)

    -- Некоторые игры создают персонажа с задержкой или используют нестандартный риг.
    if not humanoid then return end

    Character = character
    Humanoid = humanoid
    Root = root
    DefaultWalkSpeed = Humanoid.WalkSpeed

    if WalkSpeedEnabled then
        Humanoid.WalkSpeed = WalkSpeedValue
    end
end

-- Не блокируем создание меню ожиданием полной загрузки персонажа.
task.spawn(updateCharacter)

-- GUI
-- CoreGui недоступен в части executor'ов. Пробуем поддерживаемые контейнеры по очереди.
local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, hui = pcall(function()
            local container = gethui()
            local probe = Instance.new("Folder")
            probe.Parent = container
            probe:Destroy()
            return container
        end)
        if ok and hui then return hui end
    end

    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then
        local okParent = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if okParent then return coreGui end
    end

    local okPlayerGui, playerGui = pcall(function()
        return Player:WaitForChild("PlayerGui", 10)
    end)
    if okPlayerGui and playerGui then return playerGui end

    error("Не удалось найти контейнер для меню (gethui/CoreGui/PlayerGui)")
end

local GuiParent = getGuiParent()
pcall(function()
    local oldGui = GuiParent:FindFirstChild("SvintutsFlyV8")
    if oldGui then oldGui:Destroy() end
end)

local Gui = create("ScreenGui", {
    Name = "SvintutsFlyV8",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, GuiParent)

-- MAIN WINDOW
local Main = create("Frame", {
    Size = UDim2.fromOffset(590, 480),
    Position = UDim2.new(0.5, -295, 0.5, -240),
    BackgroundColor3 = Background,
    BorderSizePixel = 0,
    Active = true,
    Draggable = true,
    ClipsDescendants = true
}, Gui)

round(Main, 16)

create("UIStroke", {
    Color = Purple,
    Thickness = 2
}, Main)

-- PIG BACKGROUND 🐷
create("TextLabel", {
    Name = "PigBackground",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "🐷",
    TextSize = 190,
    TextTransparency = 0.68,
    TextColor3 = Color3.fromRGB(255, 190, 210),
    Font = Enum.Font.GothamBlack,
    ZIndex = 0
}, Main)

-- HEADER
local Top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Panel,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)

round(Top, 12)

create("TextLabel", {
    Position = UDim2.fromOffset(20, 7),
    Size = UDim2.new(0, 400, 0, 30),
    BackgroundTransparency = 1,
    Text = "СВИНТУЦ 🐷",
    TextColor3 = TextColor,
    Font = Enum.Font.GothamBlack,
    TextSize = 23,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3
}, Top)

create("TextLabel", {
    Position = UDim2.fromOffset(21, 37),
    Size = UDim2.new(0, 350, 0, 17),
    BackgroundTransparency = 1,
    Text = "FLY ULTIMATE V8 • AIM + ESP EDITION",
    TextColor3 = Purple,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3
}, Top)

-- SIDEBAR
local Sidebar = create("Frame", {
    Position = UDim2.fromOffset(12, 78),
    Size = UDim2.new(0, 145, 1, -90),
    BackgroundColor3 = Panel,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)

round(Sidebar, 12)

local Content = create("Frame", {
    Position = UDim2.fromOffset(170, 78),
    Size = UDim2.new(1, -182, 1, -90),
    BackgroundColor3 = Panel,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)

round(Content, 12)

local TabButtons = {}

local function label(parent, text, y, size)
    return create("TextLabel", {
        Position = UDim2.fromOffset(16, y),
        Size = UDim2.new(1, -32, 0, size or 28),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, parent)
end

local function button(parent, text, y, callback)
    local b = create("TextButton", {
        Position = UDim2.fromOffset(15, y),
        Size = UDim2.new(1, -30, 0, 43),
        BackgroundColor3 = Color3.fromRGB(42, 38, 58),
        Text = text,
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3
    }, parent)

    round(b, 9)

    b.MouseEnter:Connect(function()
        tween(b, {
            BackgroundColor3 = Color3.fromRGB(90, 50, 130)
        })
    end)

    b.MouseLeave:Connect(function()
        if not (
            (b == FlyButton and FlyEnabled)
            or (b == NoclipButton and NoclipEnabled)
            or (b == ESPButton and ESPEnabled)
            or (b == WalkSpeedButton and WalkSpeedEnabled)
        ) then
            tween(b, {
                BackgroundColor3 = Color3.fromRGB(42, 38, 58)
            })
        end
    end)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function updateButtons()
    if FlyButton then
        FlyButton.Text = FlyEnabled and "FLY • ON" or "FLY • OFF"
        FlyButton.BackgroundColor3 =
            FlyEnabled and Purple or Color3.fromRGB(42, 38, 58)
    end

    if NoclipButton then
        NoclipButton.Text = NoclipEnabled and "NOCLIP • ON" or "NOCLIP • OFF"
        NoclipButton.BackgroundColor3 =
            NoclipEnabled and Purple or Color3.fromRGB(42, 38, 58)
    end

    if ESPButton then
        ESPButton.Text = ESPEnabled and "ESP • ON" or "ESP • OFF"
        ESPButton.BackgroundColor3 =
            ESPEnabled and Purple or Color3.fromRGB(42, 38, 58)
    end

    if WalkSpeedButton then
        WalkSpeedButton.Text = WalkSpeedEnabled and "WALK SPEED • ON" or "WALK SPEED • OFF"
        WalkSpeedButton.BackgroundColor3 =
            WalkSpeedEnabled and Purple or Color3.fromRGB(42, 38, 58)
    end
end

-- WALK SPEED
local function toggleWalkSpeed()
    if not Humanoid then return end

    if WalkSpeedEnabled then
        WalkSpeedEnabled = false
        Humanoid.WalkSpeed = DefaultWalkSpeed
    else
        DefaultWalkSpeed = Humanoid.WalkSpeed
        WalkSpeedEnabled = true
        Humanoid.WalkSpeed = WalkSpeedValue
    end

    updateButtons()
end

-- FLY
local function stopFly()
    FlyEnabled = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if BV then
        BV:Destroy()
        BV = nil
    end

    if BG then
        BG:Destroy()
        BG = nil
    end

    if Humanoid then
        Humanoid.AutoRotate = OldAutoRotate
        Humanoid:ChangeState(
            Enum.HumanoidStateType.GettingUp
        )
    end

    updateButtons()
end

local function startFly()
    if FlyEnabled or not Root or not Humanoid then return end

    FlyEnabled = true
    OldAutoRotate = Humanoid.AutoRotate

    BV = Instance.new("BodyVelocity")
    BV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    BV.Velocity = Vector3.zero
    BV.Parent = Root

    BG = Instance.new("BodyGyro")
    BG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    BG.P = 90000
    BG.Parent = Root

    Humanoid.AutoRotate = false

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not Root or not BV or not BG then
            return
        end

        local camera = workspace.CurrentCamera
        local move = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            move += camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.S) then
            move -= camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.A) then
            move -= camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.D) then
            move += camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.new(0, 1, 0)
        end

        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            move -= Vector3.new(0, 1, 0)
        end

        BV.Velocity = move.Magnitude > 0
            and move.Unit * Speed or Vector3.zero

        BG.CFrame = camera.CFrame
    end)

    updateButtons()
end

local function toggleFly()
    if FlyEnabled then
        stopFly()
    else
        startFly()
    end
end

-- NOCLIP
local function stopNoclip()
    NoclipEnabled = false

    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end

    for part, oldValue in pairs(OldCollisions) do
        if part and part.Parent then
            part.CanCollide = oldValue
        end
    end

    table.clear(OldCollisions)
    updateButtons()
end

local function toggleNoclip()
    if NoclipEnabled then
        stopNoclip()
    else
        NoclipEnabled = true

        NoclipConnection = RunService.Stepped:Connect(function()
            if Character then
                for _, part in ipairs(Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if OldCollisions[part] == nil then
                            OldCollisions[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
        end)

        updateButtons()
    end
end

-- PLAYER ESP 🐷
local function removeESP(player)
    local data = ESPObjects[player]

    if data then
        if data.Highlight then
            data.Highlight:Destroy()
        end

        if data.Billboard then
            data.Billboard:Destroy()
        end

        ESPObjects[player] = nil
    end
end

local function createESP(player)
    if player == Player or not ESPEnabled then
        return
    end

    removeESP(player)

    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local head = character:FindFirstChild("Head")

    if not humanoid or not head or humanoid.Health <= 0 then
        return
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SvintutsESP"
    highlight.Adornee = character
    highlight.FillColor = Purple
    highlight.OutlineColor = Color3.fromRGB(255, 190, 220)
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SvintutsESPName"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(200, 35)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.fromScale(1, 1)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255, 220, 255)
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 13
    nameLabel.Parent = billboard

    ESPObjects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        Label = nameLabel
    }
end

local function refreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Player then
            createESP(player)
        end
    end
end

local function stopESP()
    ESPEnabled = false

    for player in pairs(ESPObjects) do
        removeESP(player)
    end

    updateButtons()
end

local function toggleESP()
    if ESPEnabled then
        stopESP()
    else
        ESPEnabled = true
        refreshESP()
        updateButtons()
    end
end

-- TRACK NEW PLAYERS AND RESPAWNS
local function trackPlayer(player)
    if player == Player then return end

    if ESPConnections[player] then
        ESPConnections[player]:Disconnect()
    end

    ESPConnections[player] = player.CharacterAdded:Connect(function()
        task.wait(1)

        if ESPEnabled then
            createESP(player)
        end
    end)

    if ESPEnabled then
        createESP(player)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    trackPlayer(player)
end

Players.PlayerAdded:Connect(trackPlayer)

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)

    if ESPConnections[player] then
        ESPConnections[player]:Disconnect()
        ESPConnections[player] = nil
    end
end)

RunService.Heartbeat:Connect(function()
    if not ESPEnabled then return end

    local myCharacter = Player.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

    if not myRoot then return end

    for player, data in pairs(ESPObjects) do
        local character = player.Character
        local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if targetRoot and humanoid and humanoid.Health > 0 and data.Label then
            local distance = (myRoot.Position - targetRoot.Position).Magnitude

            data.Label.Text = player.Name .. " • " ..
                math.floor(distance) .. "m"
        end
    end
end)

-- AIMBOT
local function getAimPart(character)
    if not character then return nil end
    return character:FindFirstChild(AimPart)
        or character:FindFirstChild("HumanoidRootPart")
end

local function isVisible(targetCharacter, targetPart)
    if not AimWallCheck then return true end
    local camera = workspace.CurrentCamera
    if not camera or not targetPart then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {Character}
    local direction = targetPart.Position - camera.CFrame.Position
    local result = workspace:Raycast(camera.CFrame.Position, direction, params)
    return result == nil or result.Instance:IsDescendantOf(targetCharacter)
end

local function isValidAimTarget(player)
    if player == Player then return false end
    if AimTeamCheck and Player.Team ~= nil and player.Team == Player.Team then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local part = getAimPart(character)
    if not character or not humanoid or humanoid.Health <= 0 or not part then
        return false
    end

    if Root and (part.Position - Root.Position).Magnitude > AimMaxDistance then
        return false
    end

    return isVisible(character, part)
end

local function getAimTarget()
    local camera = workspace.CurrentCamera
    if not camera then return nil end

    local viewport = camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local bestPlayer, bestScore = nil, math.huge

    -- Keep the selected target locked even if it moves outside the FOV.
    -- A new target is selected only after the current one becomes invalid.
    if AimTargetLock and LockedTarget and isValidAimTarget(LockedTarget) then
        return LockedTarget
    end

    for _, candidate in ipairs(Players:GetPlayers()) do
        if isValidAimTarget(candidate) then
            local part = getAimPart(candidate.Character)
            local screen, onScreen = camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local screenDistance = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                if screenDistance <= AimFOV then
                    local score = AimPriority == "Distance"
                        and (part.Position - Root.Position).Magnitude
                        or screenDistance
                    if score < bestScore then
                        bestScore = score
                        bestPlayer = candidate
                    end
                end
            end
        end
    end

    if bestPlayer then
        LockedTarget = bestPlayer
    elseif not AimTargetLock then
        LockedTarget = nil
    end
    return bestPlayer
end

local function setAimbotEnabled(value)
    AimbotEnabled = value
    AimActive = value
    if not value then
        LockedTarget = nil
    end
end

local function updateAimCircle()
    if not AimCircle then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    AimCircle.Position = Vector2.new(viewport.X / 2, viewport.Y / 2)
    AimCircle.Radius = AimFOV
    AimCircle.Visible = AimbotEnabled and AimShowFOV
end

pcall(function()
    if Drawing and Drawing.new then
        AimCircle = Drawing.new("Circle")
        AimCircle.Thickness = 1.5
        AimCircle.NumSides = 64
        AimCircle.Filled = false
        AimCircle.Color = Purple
        AimCircle.Transparency = 1
        AimCircle.Visible = false
    end
end)

AimRenderConnection = RunService.RenderStepped:Connect(function(dt)
    updateAimCircle()
    if not AimbotEnabled or not AimActive then return end

    local camera = workspace.CurrentCamera
    local target = getAimTarget()
    if not camera or not target then return end

    local targetPart = getAimPart(target.Character)
    if not targetPart then return end

    local targetPosition = targetPart.Position
    if AimPrediction then
        targetPosition += targetPart.AssemblyLinearVelocity * AimPredictionTime
    end

    if AimMode == "Camera" then
        -- Instant snap aim: no interpolation or key-hold requirement.
        camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetPosition)
    elseif AimMode == "Mouse" then
        if type(mousemoverel) == "function" then
            local screen, onScreen = camera:WorldToViewportPoint(targetPosition)
            if onScreen then
                local mouse = UIS:GetMouseLocation()
                local delta = Vector2.new(screen.X, screen.Y) - mouse
                -- Move directly to the target in one update.
                pcall(mousemoverel, delta.X, delta.Y)
            end
        end
    end
end)

local function makeSettingBox(parent, text, x, y, width, value, callback)
    label(parent, text, y, 18).Position = UDim2.fromOffset(x, y)
    local box = create("TextBox", {
        Position = UDim2.fromOffset(x, y + 20),
        Size = UDim2.fromOffset(width, 30),
        BackgroundColor3 = Color3.fromRGB(42, 38, 58),
        Text = tostring(value),
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        ClearTextOnFocus = false,
        ZIndex = 3
    }, parent)
    round(box, 7)
    box.FocusLost:Connect(function()
        callback(box.Text)
    end)
    return box
end

local function makeAimToggle(parent, text, x, y, getter, setter)
    local b = create("TextButton", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(190, 31),
        BackgroundColor3 = getter() and Purple or Color3.fromRGB(42, 38, 58),
        Text = text .. (getter() and " • ON" or " • OFF"),
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 3
    }, parent)
    round(b, 7)
    b.MouseButton1Click:Connect(function()
        setter(not getter())
        b.Text = text .. (getter() and " • ON" or " • OFF")
        b.BackgroundColor3 = getter() and Purple or Color3.fromRGB(42, 38, 58)
    end)
    return b
end

local function makeAimCycle(parent, text, x, y, values, getter, setter)
    local b = create("TextButton", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(190, 31),
        BackgroundColor3 = Color3.fromRGB(42, 38, 58),
        Text = text .. ": " .. getter(),
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 3
    }, parent)
    round(b, 7)
    b.MouseButton1Click:Connect(function()
        local current = getter()
        local index = table.find(values, current) or 1
        index = index % #values + 1
        setter(values[index])
        b.Text = text .. ": " .. getter()
    end)
    return b
end

-- CONTENT TABS
local function clearContent()
    for _, v in pairs(Content:GetChildren()) do
        v:Destroy()
    end
end

local function showTab(tab)
    clearContent()

    for name, b in pairs(TabButtons) do
        b.BackgroundColor3 = name == tab and Purple or Panel
    end

    if tab == "MAIN" then
        label(Content, "MAIN CONTROL", 15)
        label(Content, "Movement features", 48, 18)

        FlyButton = button(Content, "FLY • OFF", 82, toggleFly)
        NoclipButton = button(Content, "NOCLIP • OFF", 135, toggleNoclip)
        ESPButton = button(Content, "ESP • OFF", 188, toggleESP)

        label(Content, "PIG STATUS 🐷", 245, 18)
        label(Content, "Ready • " .. Player.Name, 270, 20)

        updateButtons()

    elseif tab == "MOVEMENT" then
        label(Content, "MOVEMENT SETTINGS", 15)

        local flySpeedLabel = label(
            Content,
            "FLY SPEED: " .. Speed,
            48,
            22
        )

        local flySpeedBox = create("TextBox", {
            Position = UDim2.fromOffset(16, 78),
            Size = UDim2.new(1, -32, 0, 34),
            BackgroundColor3 = Color3.fromRGB(42, 38, 58),
            Text = tostring(Speed),
            TextColor3 = TextColor,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            ClearTextOnFocus = false,
            ZIndex = 3
        }, Content)

        round(flySpeedBox, 8)

        flySpeedBox.FocusLost:Connect(function()
            local value = tonumber(flySpeedBox.Text)

            if value then
                Speed = math.clamp(math.floor(value), 10, 500)
            end

            flySpeedBox.Text = tostring(Speed)
            flySpeedLabel.Text = "FLY SPEED: " .. Speed
        end)

        local walkSpeedLabel = label(
            Content,
            "WALK SPEED: " .. WalkSpeedValue,
            125,
            22
        )

        local walkSpeedBox = create("TextBox", {
            Position = UDim2.fromOffset(16, 155),
            Size = UDim2.new(1, -32, 0, 34),
            BackgroundColor3 = Color3.fromRGB(42, 38, 58),
            Text = tostring(WalkSpeedValue),
            TextColor3 = TextColor,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            ClearTextOnFocus = false,
            ZIndex = 3
        }, Content)

        round(walkSpeedBox, 8)

        walkSpeedBox.FocusLost:Connect(function()
            local value = tonumber(walkSpeedBox.Text)

            if value then
                WalkSpeedValue = math.clamp(math.floor(value), 16, 300)
            end

            walkSpeedBox.Text = tostring(WalkSpeedValue)
            walkSpeedLabel.Text = "WALK SPEED: " .. WalkSpeedValue

            if WalkSpeedEnabled and Humanoid then
                Humanoid.WalkSpeed = WalkSpeedValue
            end
        end)

        WalkSpeedButton = button(
            Content,
            WalkSpeedEnabled and "WALK SPEED • ON" or "WALK SPEED • OFF",
            205,
            toggleWalkSpeed
        )

        label(Content, "FLY: WASD • SPACE UP • LEFT CTRL DOWN", 260, 12)
        updateButtons()

    elseif tab == "AIMBOT" then
        label(Content, "AIMBOT CONFIGURATION", 8, 20)

        makeAimToggle(Content, "AIMBOT ENABLE", 12, 32,
            function() return AimbotEnabled end, setAimbotEnabled)

        makeAimCycle(Content, "MODE", 210, 32, {"Camera", "Mouse"},
            function() return AimMode end, function(v) AimMode = v end)

        makeAimCycle(Content, "AIM PART", 12, 70,
            {"Head", "UpperTorso", "HumanoidRootPart"},
            function() return AimPart end, function(v) AimPart = v end)

        makeAimCycle(Content, "PRIORITY", 210, 70, {"Center", "Distance"},
            function() return AimPriority end, function(v) AimPriority = v end)

        makeSettingBox(Content, "FOV (pixels)", 12, 108, 190, AimFOV, function(v)
            local n = tonumber(v)
            if n then AimFOV = math.clamp(math.floor(n), 20, 600) end
        end)

        makeSettingBox(Content, "SMOOTHNESS", 210, 108, 190, AimSmoothness, function(v)
            local n = tonumber(v)
            if n then AimSmoothness = math.clamp(n, 1, 30) end
        end)

        makeSettingBox(Content, "MAX DISTANCE", 12, 160, 190, AimMaxDistance, function(v)
            local n = tonumber(v)
            if n then AimMaxDistance = math.clamp(math.floor(n), 50, 5000) end
        end)

        makeSettingBox(Content, "PREDICTION TIME", 210, 160, 190, AimPredictionTime, function(v)
            local n = tonumber(v)
            if n then AimPredictionTime = math.clamp(n, 0, 1) end
        end)

        makeAimToggle(Content, "TEAM CHECK", 12, 215,
            function() return AimTeamCheck end, function(v) AimTeamCheck = v end)
        makeAimToggle(Content, "WALL CHECK", 210, 215,
            function() return AimWallCheck end, function(v) AimWallCheck = v end)
        makeAimToggle(Content, "PREDICTION", 12, 252,
            function() return AimPrediction end, function(v) AimPrediction = v end)
        makeAimToggle(Content, "SHOW FOV", 210, 252,
            function() return AimShowFOV end, function(v) AimShowFOV = v end)

        makeAimToggle(Content, "TARGET LOCK", 12, 289,
            function() return AimTargetLock end, function(v)
                AimTargetLock = v
                if not v then LockedTarget = nil end
            end)

        local aimKeyButton
        aimKeyButton = button(Content, "AIM KEY: " .. AimKey.Name, 326, function()
            WaitingForBind = "Aim"
            aimKeyButton.Text = "PRESS A KEY..."
        end)
        AimBindButton = aimKeyButton

    elseif tab == "SETTINGS" then
        label(Content, "KEYBIND SETTINGS", 15)
        label(Content, "Choose a button and press a key", 48, 12)

        FlyBindButton = button(
            Content,
            "FLY KEY: " .. FlyKey.Name,
            83,
            function()
                WaitingForBind = "Fly"
                FlyBindButton.Text = "PRESS A KEY..."
            end
        )

        NoclipBindButton = button(
            Content,
            "NOCLIP KEY: " .. NoclipKey.Name,
            136,
            function()
                WaitingForBind = "Noclip"
                NoclipBindButton.Text = "PRESS A KEY..."
            end
        )

        ESPBindButton = button(
            Content,
            "ESP KEY: " .. ESPKey.Name,
            189,
            function()
                WaitingForBind = "ESP"
                ESPBindButton.Text = "PRESS A KEY..."
            end
        )

        AimBindButton = button(Content, "AIM KEY: " .. AimKey.Name, 242, function()
            WaitingForBind = "Aim"
            AimBindButton.Text = "PRESS A KEY..."
        end)

        label(Content, "ESC • CANCEL", 294, 12)
    end
end

-- SIDEBAR BUTTONS
for i, tab in ipairs({"MAIN", "MOVEMENT", "AIMBOT", "SETTINGS"}) do
    local b = create("TextButton", {
        Position = UDim2.fromOffset(8, 8 + (i - 1) * 48),
        Size = UDim2.new(1, -16, 0, 40),
        BackgroundColor3 = tab == "MAIN" and Purple or Panel,
        Text = tab,
        TextColor3 = TextColor,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        ZIndex = 3
    }, Sidebar)

    round(b, 8)
    TabButtons[tab] = b

    b.MouseButton1Click:Connect(function()
        showTab(tab)
    end)
end

-- PIG OPEN/CLOSE BUTTON
local PigButton = create("TextButton", {
    Name = "PigOpenButton",
    Size = UDim2.fromOffset(85, 85),
    Position = UDim2.new(0, 20, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(90, 40, 100),
    Text = "🐷",
    TextColor3 = TextColor,
    TextSize = 48,
    Font = Enum.Font.GothamBlack,
    Active = true,
    Draggable = true,
    Visible = false,
    ZIndex = 10
}, Gui)

round(PigButton, 100)

create("UIStroke", {
    Color = Color3.fromRGB(190, 100, 255),
    Thickness = 2
}, PigButton)

PigButton.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- KEY SYSTEM
Main.Visible = false

local KeyFrame = create("Frame", {
    Size = UDim2.fromOffset(350, 220),
    Position = UDim2.new(0.5, -175, 0.5, -110),
    BackgroundColor3 = Background,
    Active = true,
    Draggable = true
}, Gui)

round(KeyFrame, 16)

create("UIStroke", {
    Color = Purple,
    Thickness = 2
}, KeyFrame)

create("TextLabel", {
    Position = UDim2.fromOffset(15, 15),
    Size = UDim2.new(1, -30, 0, 35),
    BackgroundTransparency = 1,
    Text = "СВИНТУЦ • ACCESS 🐷",
    TextColor3 = TextColor,
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    ZIndex = 2
}, KeyFrame)

local KeyBox = create("TextBox", {
    Position = UDim2.fromOffset(20, 75),
    Size = UDim2.new(1, -40, 0, 40),
    BackgroundColor3 = Panel,
    PlaceholderText = "Enter key...",
    Text = "",
    TextColor3 = TextColor,
    Font = Enum.Font.Gotham,
    TextSize = 14,
    ClearTextOnFocus = false,
    ZIndex = 2
}, KeyFrame)

round(KeyBox, 8)

local Unlock = create("TextButton", {
    Position = UDim2.fromOffset(20, 135),
    Size = UDim2.new(1, -40, 0, 42),
    BackgroundColor3 = Purple,
    Text = "UNLOCK PANEL",
    TextColor3 = TextColor,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    ZIndex = 2
}, KeyFrame)

round(Unlock, 8)

Unlock.MouseButton1Click:Connect(function()
    if KeyBox.Text == KEY then
        KeyFrame:Destroy()
        Main.Visible = true
        PigButton.Visible = true
        showTab("MAIN")
    else
        KeyBox.Text = ""
        KeyBox.PlaceholderText = "WRONG KEY!"
    end
end)

-- KEYBINDS
UIS.InputBegan:Connect(function(input, processed)
    if WaitingForBind then
        if input.KeyCode == Enum.KeyCode.Escape then
            WaitingForBind = nil

            if FlyBindButton then
                FlyBindButton.Text = "FLY KEY: " .. FlyKey.Name
            end

            if NoclipBindButton then
                NoclipBindButton.Text = "NOCLIP KEY: " .. NoclipKey.Name
            end

            if ESPBindButton then
                ESPBindButton.Text = "ESP KEY: " .. ESPKey.Name
            end
            if AimBindButton then
                AimBindButton.Text = "AIM KEY: " .. AimKey.Name
            end

            return
        end

        if input.KeyCode == Enum.KeyCode.Unknown then return end

        if WaitingForBind == "Fly" then
            FlyKey = input.KeyCode
        elseif WaitingForBind == "Noclip" then
            NoclipKey = input.KeyCode
        elseif WaitingForBind == "ESP" then
            ESPKey = input.KeyCode
        elseif WaitingForBind == "Aim" then
            AimKey = input.KeyCode
        end

        if FlyBindButton then
            FlyBindButton.Text = "FLY KEY: " .. FlyKey.Name
        end

        if NoclipBindButton then
            NoclipBindButton.Text = "NOCLIP KEY: " .. NoclipKey.Name
        end

        if ESPBindButton then
            ESPBindButton.Text = "ESP KEY: " .. ESPKey.Name
        end
        if AimBindButton then
            AimBindButton.Text = "AIM KEY: " .. AimKey.Name
        end

        WaitingForBind = nil
        return
    end

    if processed then return end

    if input.KeyCode == FlyKey then
        toggleFly()
    elseif input.KeyCode == NoclipKey then
        toggleNoclip()
    elseif input.KeyCode == ESPKey then
        toggleESP()
    elseif input.KeyCode == AimKey then
        -- Press Q once to enable; press Q again to disable.
        setAimbotEnabled(not AimbotEnabled)
    end
end)

-- RESPAWN
Player.CharacterAdded:Connect(function()
    stopFly()
    stopNoclip()

    task.wait(0.5)
    task.spawn(updateCharacter)
    updateButtons()
end)

showTab("MAIN")
