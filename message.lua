
-- SNOW XENO | Private Test Place
-- LocalScript in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- SETTINGS
local AIM_ENABLED = false
local ESP_ENABLED = false
local FOV_RADIUS = 150
local SMOOTHNESS = 0.75
local AIM_PART = "Head"

-- UI HELPER
local function make(class, props, parent)
    local obj = Instance.new(class)

    for k, v in pairs(props) do
        obj[k] = v
    end

    obj.Parent = parent
    return obj
end

-- GUI
local gui = make("ScreenGui", {
    Name = "SnowXeno",
    ResetOnSpawn = false,
    IgnoreGuiInset = true
}, playerGui)

-- FOV CIRCLE
local circle = make("Frame", {
    Name = "FOVCircle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(FOV_RADIUS * 2, FOV_RADIUS * 2),
    BackgroundTransparency = 1,
    Visible = false
}, gui)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, circle)

make("UIStroke", {
    Color = Color3.fromRGB(125, 205, 255),
    Thickness = 2,
    Transparency = 0.15
}, circle)

-- MAIN WINDOW
local window = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(270, 300),
    Position = UDim2.new(0, 30, 0.3, 0),
    BackgroundColor3 = Color3.fromRGB(13, 25, 42),
    BorderSizePixel = 0
}, gui)

make("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, window)

make("UIStroke", {
    Color = Color3.fromRGB(90, 175, 230),
    Thickness = 1.5
}, window)

local title = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundTransparency = 1,
    Text = "❄ SNOW XENO",
    TextColor3 = Color3.fromRGB(180, 225, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    Active = true
}, window)

local function label(text, y)
    return make("TextLabel", {
        Position = UDim2.fromOffset(15, y),
        Size = UDim2.new(1, -30, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 240, 255),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, window)
end

local function button(text, y, callback)
    local b = make("TextButton", {
        Position = UDim2.fromOffset(15, y),
        Size = UDim2.new(1, -30, 0, 32),
        BackgroundColor3 = Color3.fromRGB(28, 65, 95),
        Text = text,
        TextColor3 = Color3.fromRGB(225, 245, 255),
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        BorderSizePixel = 0
    }, window)

    make("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, b)

    b.MouseButton1Click:Connect(callback)
    return b
end

-- FORWARD DECLARATION
local updateESP

-- AIM BUTTON
local aimButton

aimButton = button("Aim Assist: OFF", 52, function()
    AIM_ENABLED = not AIM_ENABLED
    aimButton.Text = "Aim Assist: " ..
        (AIM_ENABLED and "ON" or "OFF")

    circle.Visible = AIM_ENABLED
end)

-- ESP BUTTON
local espButton

espButton = button("ESP: OFF", 92, function()
    ESP_ENABLED = not ESP_ENABLED
    espButton.Text = "ESP: " ..
        (ESP_ENABLED and "ON" or "OFF")

    if updateESP then
        updateESP()
    end
end)

-- RADIUS SLIDER
local radiusLabel = label("FOV Radius: " .. FOV_RADIUS, 137)

local radiusSlider = make("TextButton", {
    Position = UDim2.fromOffset(15, 162),
    Size = UDim2.new(1, -30, 0, 12),
    BackgroundColor3 = Color3.fromRGB(45, 80, 110),
    Text = "",
    BorderSizePixel = 0
}, window)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, radiusSlider)

local radiusFill = make("Frame", {
    Size = UDim2.fromScale((FOV_RADIUS - 50) / 450, 1),
    BackgroundColor3 = Color3.fromRGB(100, 195, 255),
    BorderSizePixel = 0
}, radiusSlider)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, radiusFill)

-- SMOOTHNESS SLIDER
local smoothLabel = label(
    "Smoothness: " .. math.floor(SMOOTHNESS * 100) .. "%",
    188
)

local smoothSlider = make("TextButton", {
    Position = UDim2.fromOffset(15, 213),
    Size = UDim2.new(1, -30, 0, 12),
    BackgroundColor3 = Color3.fromRGB(45, 80, 110),
    Text = "",
    BorderSizePixel = 0
}, window)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, smoothSlider)

local smoothFill = make("Frame", {
    Size = UDim2.fromScale(SMOOTHNESS, 1),
    BackgroundColor3 = Color3.fromRGB(100, 195, 255),
    BorderSizePixel = 0
}, smoothSlider)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, smoothFill)

-- TARGET PART BUTTON
local partButton

partButton = button("Target Part: Head", 242, function()
    AIM_PART = AIM_PART == "Head" and
        "HumanoidRootPart" or "Head"

    partButton.Text = "Target Part: " ..
        (AIM_PART == "Head" and "Head" or "Body")
end)

-- SLIDER INPUT
local function connectSlider(slider, callback)
    local dragging = false

    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            callback(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            callback(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false
        end
    end)
end

connectSlider(radiusSlider, function(x)
    local alpha = math.clamp(
        (x - radiusSlider.AbsolutePosition.X) /
        radiusSlider.AbsoluteSize.X,
        0,
        1
    )

    FOV_RADIUS = math.floor(50 + alpha * 450)

    radiusFill.Size = UDim2.fromScale(alpha, 1)
    circle.Size = UDim2.fromOffset(
        FOV_RADIUS * 2,
        FOV_RADIUS * 2
    )

    radiusLabel.Text = "FOV Radius: " .. FOV_RADIUS
end)

connectSlider(smoothSlider, function(x)
    local alpha = math.clamp(
        (x - smoothSlider.AbsolutePosition.X) /
        smoothSlider.AbsoluteSize.X,
        0,
        1
    )

    SMOOTHNESS = alpha
    smoothFill.Size = UDim2.fromScale(alpha, 1)

    smoothLabel.Text =
        "Smoothness: " .. math.floor(alpha * 100) .. "%"
end)

-- WINDOW DRAG
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        window.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

-- LINE OF SIGHT
local function canSee(character, targetPart)
    if not character or not targetPart or not camera then
        return false
    end

    local origin = camera.CFrame.Position
    local direction = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {
        player.Character
    }
    params.IgnoreWater = true

    local result = Workspace:Raycast(
        origin,
        direction,
        params
    )

    return result ~= nil
        and result.Instance:IsDescendantOf(character)
end

-- PLAYER TARGET SELECTION
local function getTarget()
    if not camera then
        return nil
    end

    local viewport = camera.ViewportSize

    local center = Vector2.new(
        viewport.X / 2,
        viewport.Y / 2
    )

    local bestTarget = nil
    local bestDistance = FOV_RADIUS

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local character = other.Character

            local humanoid = character and
                character:FindFirstChildOfClass("Humanoid")

            local part = character and
                character:FindFirstChild(AIM_PART)

            if humanoid and humanoid.Health > 0 and part then
                local screenPos, onScreen =
                    camera:WorldToViewportPoint(part.Position)

                if onScreen and screenPos.Z > 0 then
                    local distance = (
                        Vector2.new(screenPos.X, screenPos.Y)
                        - center
                    ).Magnitude

                    if distance < bestDistance
                        and canSee(character, part) then

                        bestDistance = distance
                        bestTarget = part
                    end
                end
            end
        end
    end

    return bestTarget
end

-- ESP FOR PLAYERS
local highlights = {}

local function removeHighlight(other)
    local highlight = highlights[other]

    if highlight then
        highlight:Destroy()
        highlights[other] = nil
    end
end

updateESP = function()
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local character = other.Character

            local humanoid = character and
                character:FindFirstChildOfClass("Humanoid")

            if ESP_ENABLED and character
                and humanoid and humanoid.Health > 0 then

                local highlight = highlights[other]

                if not highlight or highlight.Adornee ~= character then
                    removeHighlight(other)

                    highlight = Instance.new("Highlight")
                    highlight.Name = "SnowXenoESP"
                    highlight.Adornee = character

                    highlight.FillColor =
                        Color3.fromRGB(95, 190, 255)

                    highlight.OutlineColor =
                        Color3.fromRGB(220, 245, 255)

                    highlight.FillTransparency = 0.45
                    highlight.OutlineTransparency = 0
                    highlight.DepthMode =
                        Enum.HighlightDepthMode.AlwaysOnTop

                    highlight.Parent = character
                    highlights[other] = highlight
                end
            else
                removeHighlight(other)
            end
        end
    end
end

-- PLAYER CLEANUP
Players.PlayerRemoving:Connect(function(other)
    removeHighlight(other)
end)

Players.PlayerAdded:Connect(function(other)
    other.CharacterAdded:Connect(function()
        removeHighlight(other)
    end)
end)

for _, other in ipairs(Players:GetPlayers()) do
    other.CharacterAdded:Connect(function()
        removeHighlight(other)
    end)
end

-- MAIN UPDATE
local espTimer = 0

RunService.RenderStepped:Connect(function(dt)
    camera = Workspace.CurrentCamera

    espTimer += dt

    if espTimer >= 0.1 then
        espTimer = 0
        updateESP()
    end

    if AIM_ENABLED and camera then
        local target = getTarget()

        if target then
            local desired = CFrame.lookAt(
                camera.CFrame.Position,
                target.Position
            )

            local factor = math.clamp(
                1 - SMOOTHNESS,
                0.01,
                1
            )

            camera.CFrame = camera.CFrame:Lerp(
                desired,
                factor
            )
        end
    end
end)
