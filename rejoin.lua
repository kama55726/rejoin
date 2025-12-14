-- Modern Movable Server Hopper GUI for Roblox
-- Developed with error handling and clean UI
-- No API calls required - uses Roblox's built-in teleportation

-- Services
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Local player reference
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Error clearing script (run in separate coroutine)
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            game:GetService("GuiService"):ClearError()
        end)
    end
end)

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ServerHopperGUI"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

-- Create main frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 220, 0, 140) -- Slightly wider for better text
MainFrame.Position = UDim2.new(0.5, -110, 0.5, -70)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true

-- Add rounded corners
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

-- Add shadow/drop shadow effect
local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(60, 60, 80)
UIStroke.Thickness = 2
UIStroke.Parent = MainFrame

-- Title bar for dragging
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
TitleBar.BackgroundTransparency = 0.1
TitleBar.BorderSizePixel = 0

local UICorner2 = Instance.new("UICorner")
UICorner2.CornerRadius = UDim.new(0, 10)
UICorner2.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Server Hopper"
TitleLabel.TextColor3 = Color3.fromRGB(220, 220, 255)
TitleLabel.Font = Enum.Font.GothamSemibold
TitleLabel.TextSize = 14
TitleLabel.Parent = TitleBar

TitleBar.Parent = MainFrame

-- Close button
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "×"
CloseButton.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 18
CloseButton.ZIndex = 2
CloseButton.Parent = TitleBar

-- Toggle button
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.new(0.8, 0, 0, 40)
ToggleButton.Position = UDim2.new(0.1, 0, 0.3, 0) -- Adjusted position
ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 120, 200)
ToggleButton.BackgroundTransparency = 0.1
ToggleButton.Text = "Rejoin"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.GothamSemibold
ToggleButton.TextSize = 14
ToggleButton.AutoButtonColor = true

local UICorner3 = Instance.new("UICorner")
UICorner3.CornerRadius = UDim.new(0, 8)
UICorner3.Parent = ToggleButton

local UIStroke2 = Instance.new("UIStroke")
UIStroke2.Color = Color3.fromRGB(80, 160, 255)
UIStroke2.Thickness = 2
UIStroke2.Parent = ToggleButton

ToggleButton.Parent = MainFrame

-- Status label
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0.6, 0) -- Adjusted position
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 220)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

-- Cooldown label
local CooldownLabel = Instance.new("TextLabel")
CooldownLabel.Name = "CooldownLabel"
CooldownLabel.Size = UDim2.new(1, -20, 0, 20)
CooldownLabel.Position = UDim2.new(0, 10, 0.75, 0)
CooldownLabel.BackgroundTransparency = 1
CooldownLabel.Text = "Cooldown: 0s"
CooldownLabel.TextColor3 = Color3.fromRGB(180, 220, 180)
CooldownLabel.Font = Enum.Font.Gotham
CooldownLabel.TextSize = 12
CooldownLabel.TextXAlignment = Enum.TextXAlignment.Left
CooldownLabel.Parent = MainFrame

-- Method label
local MethodLabel = Instance.new("TextLabel")
MethodLabel.Name = "MethodLabel"
MethodLabel.Size = UDim2.new(1, -20, 0, 20)
MethodLabel.Position = UDim2.new(0, 10, 0.9, 0)
MethodLabel.BackgroundTransparency = 1
MethodLabel.Text = "Method: Random Join"
MethodLabel.TextColor3 = Color3.fromRGB(180, 180, 255)
MethodLabel.Font = Enum.Font.GothamMedium
MethodLabel.TextSize = 11
MethodLabel.TextXAlignment = Enum.TextXAlignment.Left
MethodLabel.Parent = MainFrame

MainFrame.Parent = ScreenGui
ScreenGui.Parent = PlayerGui

-- Configuration
local CONFIG = {
    HOP_DELAY = 2, -- Delay between hop attempts (in seconds)
    MIN_DELAY = 1, -- Minimum delay between attempts
    RETRY_DELAY = 3, -- Delay after failed attempts
    MAX_RETRIES = 5, -- Maximum consecutive retries
}

-- State variables
local isHopping = false
local dragging = false
local dragInput, dragStart, startPos
local hopCount = 0
local retryCount = 0
local hoppingThread = nil

-- Make window draggable
local function UpdateInput(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        UpdateInput(input)
    end
end)

-- Close button functionality
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

CloseButton.MouseEnter:Connect(function()
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 150, 150)}):Play()
end)

CloseButton.MouseLeave:Connect(function()
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 100, 100)}):Play()
end)

-- Update cooldown display
local function updateCooldownDisplay(seconds)
    CooldownLabel.Text = string.format("Next hop: %.1fs", seconds)
    if seconds > CONFIG.MIN_DELAY then
        CooldownLabel.TextColor3 = Color3.fromRGB(255, 200, 100) -- Yellow for longer delay
    else
        CooldownLabel.TextColor3 = Color3.fromRGB(180, 220, 180) -- Green for minimal delay
    end
end

-- Countdown timer for cooldown display
local function startCooldownTimer(duration)
    local startTime = tick()
    
    while isHopping and tick() - startTime < duration do
        local remaining = duration - (tick() - startTime)
        updateCooldownDisplay(remaining)
        task.wait(0.1)
    end
    
    if isHopping then
        updateCooldownDisplay(0)
    end
end

-- Method 1: Direct random server join (simplest, no API)
local function randomServerHop()
    StatusLabel.Text = "Status: Finding random server..."
    TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 200, 100)}):Play()
    MethodLabel.Text = "Method: Random Join"
    
    task.spawn(function()
        -- Simply use TeleportService to join a random server
        local success, errorMessage = pcall(function()
            TeleportService:Teleport(game.PlaceId)
        end)
        
        if success then
            StatusLabel.Text = "Status: Teleporting..."
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 255, 100)}):Play()
            hopCount = hopCount + 1
            retryCount = 0
        else
            StatusLabel.Text = "Status: Teleport failed"
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 100, 100)}):Play()
            retryCount = retryCount + 1
        end
    end)
end

-- Method 2: Rejoin current game (different instance)
local function rejoinGame()
    StatusLabel.Text = "Status: Rejoining game..."
    TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 200, 100)}):Play()
    MethodLabel.Text = "Method: Rejoin Game"
    
    task.spawn(function()
        local success, errorMessage = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId)
        end)
        
        if success then
            StatusLabel.Text = "Status: Rejoining..."
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 255, 100)}):Play()
            hopCount = hopCount + 1
            retryCount = 0
        else
            StatusLabel.Text = "Status: Rejoin failed"
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 100, 100)}):Play()
            retryCount = retryCount + 1
        end
    end)
end

-- Method 3: Use reserved server code (if available)
local function reservedServerHop()
    StatusLabel.Text = "Status: Trying reserved server..."
    TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 200, 100)}):Play()
    MethodLabel.Text = "Method: Reserved Server"
    
    task.spawn(function()
        -- Try to join via reserved server code (random 6-digit number)
        local randomCode = tostring(math.random(100000, 999999))
        local success, errorMessage = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, randomCode)
        end)
        
        if success then
            StatusLabel.Text = "Status: Joining reserved..."
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 255, 100)}):Play()
            hopCount = hopCount + 1
            retryCount = 0
        else
            StatusLabel.Text = "Status: Invalid code"
            TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 100, 100)}):Play()
            retryCount = retryCount + 1
        end
    end)
end

-- Main hopping function with multiple methods
local function performServerHop()
    -- Cycle through different methods
    local methodIndex = (hopCount % 3) + 1
    
    if methodIndex == 1 then
        randomServerHop()
    elseif methodIndex == 2 then
        rejoinGame()
    else
        reservedServerHop()
    end
    
    hopCount = hopCount + 1
end

-- Hopping loop
local function startHoppingLoop()
    if hoppingThread then
        task.cancel(hoppingThread)
    end
    
    hoppingThread = task.spawn(function()
        while isHopping do
            performServerHop()
            
            -- Calculate delay based on retry count
            local delay = CONFIG.HOP_DELAY
            if retryCount > 0 then
                delay = CONFIG.RETRY_DELAY + (retryCount * 0.5)
                if retryCount >= CONFIG.MAX_RETRIES then
                    StatusLabel.Text = "Status: Too many failures"
                    TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 100, 100)}):Play()
                    retryCount = 0
                end
            end
            
            -- Start cooldown timer
            startCooldownTimer(delay)
            
            -- Apply the delay
            task.wait(delay)
        end
    end)
end

-- Stop hopping loop
local function stopHoppingLoop()
    if hoppingThread then
        task.cancel(hoppingThread)
        hoppingThread = nil
    end
end

-- Toggle button functionality
ToggleButton.MouseButton1Click:Connect(function()
    isHopping = not isHopping
    
    if isHopping then
        ToggleButton.Text = "STOP HOPPING"
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(200, 80, 80)}):Play()
        TweenService:Create(UIStroke2, TweenInfo.new(0.2), {Color = Color3.fromRGB(255, 120, 120)}):Play()
        StatusLabel.Text = "Status: Hopping active"
        TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 255, 100)}):Play()
        updateCooldownDisplay(0)
        MethodLabel.TextColor3 = Color3.fromRGB(180, 180, 255)
        
        -- Start hopping loop immediately
        startHoppingLoop()
    else
        ToggleButton.Text = "START HOPPING"
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 120, 200)}):Play()
        TweenService:Create(UIStroke2, TweenInfo.new(0.2), {Color = Color3.fromRGB(80, 160, 255)}):Play()
        StatusLabel.Text = "Status: Stopped"
        TweenService:Create(StatusLabel, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(180, 180, 220)}):Play()
        CooldownLabel.Text = "Next hop: 0s"
        CooldownLabel.TextColor3 = Color3.fromRGB(180, 220, 180)
        MethodLabel.Text = "Method: Ready"
        
        -- Stop hopping thread
        stopHoppingLoop()
    end
end)

-- Button hover effects
ToggleButton.MouseEnter:Connect(function()
    if isHopping then
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(220, 100, 100)}):Play()
    else
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(80, 140, 220)}):Play()
    end
end)

ToggleButton.MouseLeave:Connect(function()
    if isHopping then
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(200, 80, 80)}):Play()
    else
        TweenService:Create(ToggleButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 120, 200)}):Play()
    end
end)

-- Make GUI visible with fade-in effect
MainFrame.BackgroundTransparency = 1
TitleBar.BackgroundTransparency = 1
ToggleButton.BackgroundTransparency = 1
StatusLabel.TextTransparency = 1
CooldownLabel.TextTransparency = 1
MethodLabel.TextTransparency = 1
TitleLabel.TextTransparency = 1
CloseButton.TextTransparency = 1

task.wait(0.1)

TweenService:Create(MainFrame, TweenInfo.new(0.3), {BackgroundTransparency = 0.1}):Play()
TweenService:Create(TitleBar, TweenInfo.new(0.3), {BackgroundTransparency = 0.1}):Play()
TweenService:Create(ToggleButton, TweenInfo.new(0.3), {BackgroundTransparency = 0.1}):Play()
TweenService:Create(StatusLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
TweenService:Create(CooldownLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
TweenService:Create(MethodLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
TweenService:Create(TitleLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
TweenService:Create(CloseButton, TweenInfo.new(0.3), {TextTransparency = 0}):Play()

-- Add minimize/maximize functionality (double-click title bar)
local lastClickTime = 0
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local currentTime = tick()
        if currentTime - lastClickTime < 0.3 then -- Double click detected
            if MainFrame.Size.Y.Offset == 140 then
                -- Minimize
                TweenService:Create(MainFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 220, 0, 30)}):Play()
                ToggleButton.Visible = false
                StatusLabel.Visible = false
                CooldownLabel.Visible = false
                MethodLabel.Visible = false
            else
                -- Maximize
                TweenService:Create(MainFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 220, 0, 140)}):Play()
                task.wait(0.2)
                ToggleButton.Visible = true
                StatusLabel.Visible = true
                CooldownLabel.Visible = true
                MethodLabel.Visible = true
            end
        end
        lastClickTime = currentTime
    end
end)

print("Server Hopper GUI loaded! (No API Version)")
print("Drag the title bar to move.")
print("Config: Hop delay = " .. CONFIG.HOP_DELAY .. "s")
print("Methods: Random Join, Rejoin, Reserved Server")
