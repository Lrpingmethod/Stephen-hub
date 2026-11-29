-- Stephen Hub
-- Safe Roblox LocalScript for use in your own Roblox experience.
-- Place in StarterPlayer > StarterPlayerScripts.
-- This script creates a simple hub UI and plays the listed emote animations.
-- It intentionally does not include exploit loaders, remote code execution,
-- or features that manipulate other players.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local EMOTES = {
    8028669437, 2178463446, 10714364213, 14215798544, 13782932458,
    8028694339, 15312473847, 133666867152446, 14215791622, 14215807283,
    15249657798, 5618747341, 2293391158, 5439090599, 5704065738,
    14216002323, 11006145037, 3471311681, 14220954146, 15375772247,
    14920821886, 85267023718407, 5433555683, 14138482621, 99235696431472,
    132451767215326, 3471375145, 13550466835, 5439075558, 137364744353694
}

local oldGui = playerGui:FindFirstChild("StephenHub")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "StephenHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(520, 390)
main.Position = UDim2.new(0.5, -260, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(16, 24, 42)
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 115, 210)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 46)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Text = "Stephen Hub"
title.TextColor3 = Color3.fromRGB(240, 246, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 32)
close.Position = UDim2.new(1, -42, 0, 7)
close.BackgroundColor3 = Color3.fromRGB(150, 55, 65)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 22
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 38)
tabBar.Position = UDim2.fromOffset(12, 52)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -24, 1, -104)
content.Position = UDim2.fromOffset(12, 96)
content.BackgroundColor3 = Color3.fromRGB(23, 34, 57)
content.BorderSizePixel = 0
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9)

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        child:Destroy()
    end
end

local function makeButton(parent, text, position, size)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(38, 75, 130)
    button.TextColor3 = Color3.fromRGB(245, 248, 255)
    button.Text = text
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.AutoButtonColor = true
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    return button
end

local function getAnimator()
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return nil
    end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    return animator
end

local activeTracks = {}

local function stopEmotes()
    for _, track in ipairs(activeTracks) do
        pcall(function()
            track:Stop(0.15)
            track:Destroy()
        end)
    end
    table.clear(activeTracks)
end

local function showEmotes()
    clearContent()

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -20, 0, 28)
    heading.Position = UDim2.fromOffset(10, 6)
    heading.BackgroundTransparency = 1
    heading.Text = "🎭 Emotes"
    heading.TextColor3 = Color3.fromRGB(235, 242, 255)
    heading.Font = Enum.Font.GothamBold
    heading.TextSize = 16
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = content

    local stop = makeButton(content, "Stop All Emotes", UDim2.new(1, -142, 0, 7), UDim2.fromOffset(132, 28))
    stop.BackgroundColor3 = Color3.fromRGB(150, 65, 75)
    stop.MouseButton1Click:Connect(stopEmotes)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -48)
    scroll.Position = UDim2.fromOffset(10, 42)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 5
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Parent = content

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 150, 0, 34)
    grid.CellPadding = UDim2.fromOffset(8, 8)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = scroll

    for index, animationId in ipairs(EMOTES) do
        local button = makeButton(scroll, "Emote " .. index, UDim2.new(), UDim2.fromOffset(150, 34))
        button.LayoutOrder = index
        button.MouseButton1Click:Connect(function()
            local animator = getAnimator()
            if not animator then
                return
            end

            local animation = Instance.new("Animation")
            animation.AnimationId = "rbxassetid://" .. tostring(animationId)

            local ok, track = pcall(function()
                return animator:LoadAnimation(animation)
            end)
            animation:Destroy()

            if ok and track then
                track.Priority = Enum.AnimationPriority.Action
                track:Play(0.15)
                table.insert(activeTracks, track)
            end
        end)
    end

    task.defer(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, grid.AbsoluteContentSize.Y + 8)
    end)
end

local function showInfo(titleText, bodyText)
    clearContent()

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -24, 0, 34)
    heading.Position = UDim2.fromOffset(12, 10)
    heading.BackgroundTransparency = 1
    heading.Text = titleText
    heading.TextColor3 = Color3.fromRGB(235, 242, 255)
    heading.Font = Enum.Font.GothamBold
    heading.TextSize = 17
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = content

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -24, 1, -56)
    body.Position = UDim2.fromOffset(12, 48)
    body.BackgroundTransparency = 1
    body.Text = bodyText
    body.TextColor3 = Color3.fromRGB(190, 205, 228)
    body.Font = Enum.Font.Gotham
    body.TextSize = 14
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.Parent = content
end

local tabs = {
    {name = "🎭 Emotes", action = showEmotes},
    {name = "🏀 Ball", action = function()
        showInfo("🏀 Ball", "This tab is reserved for ball features in your own Roblox experience.")
    end},
    {name = "⚙️ CW Scripts", action = function()
        showInfo("⚙️ CW Scripts", "External script loaders and player-targeting automation are not included.")
    end},
    {name = "🔥 Sauce", action = function()
        showInfo("🔥 Sauce", "No remote Pastebin code is executed by this hub.")
    end},
    {name = "No Ball Outline", action = function()
        showInfo("No Ball Outline", "This tab is a placeholder. Add game-specific visual settings in your own experience.")
    end},
}

for index, tab in ipairs(tabs) do
    local button = makeButton(tabBar, tab.name, UDim2.new(), UDim2.fromOffset(94, 34))
    button.LayoutOrder = index
    button.TextSize = 11
    button.MouseButton1Click:Connect(tab.action)
end

showEmotes()

-- Make the hub draggable on desktop and touch devices.
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        input.Changed:Connect(function()
            if dragging and input.UserInputState == Enum.UserInputState.Change then
                local delta = input.Position - dragStart
                main.Position = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
            end
        end)
    end
end)

title.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
