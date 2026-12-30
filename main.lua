-- StaticHub

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local invisibleActive = false
local InvisibleRealCFrame = nil
local InvisibleAnimationTrack = nil
local InvisibleRenderKey = "StaticHubInv"
local InvisibleOriginalTransparency = {}
local InvisibleOriginalCanCollide = {}

local function loadInvisibleAnimation(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return nil end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return nil end
    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
    local animation = Instance.new("Animation")
    animation.AnimationId = isR15 and "rbxassetid://18665825805" or "rbxassetid://215384594"
    local track = animator:LoadAnimation(animation)
    track.Priority = Enum.AnimationPriority.Action4
    track:Play(0, 0.001, 0)
    animation:Destroy()
    task.delay(0, function()
        track.TimePosition = isR15 and 1.95 or 0.4
    end)
    return track
end

local function stopInvisible()
    pcall(function()
        RunService:UnbindFromRenderStep(InvisibleRenderKey)
    end)
    if InvisibleAnimationTrack then
        InvisibleAnimationTrack:Stop()
        InvisibleAnimationTrack:Destroy()
        InvisibleAnimationTrack = nil
    end
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if rootPart and InvisibleRealCFrame then
        rootPart.CFrame = InvisibleRealCFrame
        local v = rootPart.AssemblyLinearVelocity
        rootPart.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end
    InvisibleRealCFrame = nil
    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part ~= rootPart then
                if InvisibleOriginalTransparency[part] ~= nil then
                    part.Transparency = InvisibleOriginalTransparency[part]
                end
                if InvisibleOriginalCanCollide[part] ~= nil then
                    part.CanCollide = InvisibleOriginalCanCollide[part]
                end
            end
        end
        if rootPart then rootPart.Transparency = 1 end
    end
    table.clear(InvisibleOriginalTransparency)
    table.clear(InvisibleOriginalCanCollide)
end

local function startInvisible()
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    InvisibleAnimationTrack = loadInvisibleAnimation(character)
    InvisibleRealCFrame = nil
    table.clear(InvisibleOriginalTransparency)
    table.clear(InvisibleOriginalCanCollide)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") and part ~= rootPart then
            InvisibleOriginalTransparency[part] = part.Transparency
            InvisibleOriginalCanCollide[part] = part.CanCollide
            part.Transparency = 0.5
            part.CanCollide = false
        end
    end
    rootPart.Transparency = 1
    pcall(function()
        RunService:UnbindFromRenderStep(InvisibleRenderKey)
    end)
    RunService:BindToRenderStep(InvisibleRenderKey, Enum.RenderPriority.Camera.Value - 1, function()
        if invisibleActive and InvisibleRealCFrame and rootPart.Parent then
            rootPart.CFrame = InvisibleRealCFrame
            if InvisibleAnimationTrack then
                InvisibleAnimationTrack:AdjustWeight(0.001)
            end
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if not invisibleActive then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
    local dropOffset = humanoid.HipHeight + (rootPart.Size.Y / 2) - 1
    InvisibleRealCFrame = rootPart.CFrame
    rootPart.CFrame = (rootPart.CFrame - Vector3.new(0, dropOffset, 0))
        * CFrame.Angles(math.rad(isR15 and 180 or 90), 0, 0)
    local v = rootPart.AssemblyLinearVelocity
    rootPart.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    if InvisibleAnimationTrack then
        InvisibleAnimationTrack:AdjustWeight(100)
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    if invisibleActive then
        task.wait(0.5)
        startInvisible()
    end
end)

-- Interface
local SILVER = Color3.fromRGB(205, 209, 218)
local DARK = Color3.fromRGB(18, 19, 23)
local PANEL = Color3.fromRGB(42, 44, 51)

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function silverGradient(parent)
    return make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(150, 156, 168)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 228, 235)),
        }),
    }, parent)
end

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local screenGui = make("ScreenGui", {
    Name = "StaticHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, playerGui)

local mainFrame = make("Frame", {
    Size = UDim2.new(0, 200, 0, 126),
    Position = UDim2.new(0, 20, 0.5, -63),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0,
    Active = true,
    Draggable = true,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, mainFrame)
local stroke = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, mainFrame)
silverGradient(stroke)

local title = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundTransparency = 1,
    Text = "StaticHub",
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    TextColor3 = Color3.new(1, 1, 1),
}, mainFrame)
silverGradient(title)

local toggleBtn = make("TextButton", {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0, 10, 0, 42),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Text = "Invisible: off",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = SILVER,
    AutoButtonColor = false,
}, mainFrame)
make("UICorner", { CornerRadius = UDim.new(0, 7) }, toggleBtn)

local discordBtn = make("TextButton", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.new(0, 10, 0, 86),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Text = "Copy Discord link",
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = SILVER,
    AutoButtonColor = false,
}, mainFrame)
make("UICorner", { CornerRadius = UDim.new(0, 7) }, discordBtn)

local DISCORD_INVITE = "https://discord.gg/X2C8pSx3qV"

discordBtn.MouseButton1Click:Connect(function()
    local copied = false
    if setclipboard then
        copied = pcall(setclipboard, DISCORD_INVITE)
    elseif toclipboard then
        copied = pcall(toclipboard, DISCORD_INVITE)
    end
    discordBtn.Text = copied and "Copied!" or DISCORD_INVITE
    task.delay(1.5, function()
        discordBtn.Text = "Copy Discord link"
    end)
end)

toggleBtn.MouseButton1Click:Connect(function()
    invisibleActive = not invisibleActive
    if invisibleActive then
        startInvisible()
        toggleBtn.Text = "Invisible: on"
        toggleBtn.BackgroundColor3 = SILVER
        toggleBtn.TextColor3 = DARK
    else
        stopInvisible()
        toggleBtn.Text = "Invisible: off"
        toggleBtn.BackgroundColor3 = PANEL
        toggleBtn.TextColor3 = SILVER
    end
end)

local minimized = false
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        minimized = not minimized
        mainFrame.Size = minimized and UDim2.new(0, 200, 0, 36) or UDim2.new(0, 200, 0, 126)
        toggleBtn.Visible = not minimized
        discordBtn.Visible = not minimized
    end
end)
