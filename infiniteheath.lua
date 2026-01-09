--[[
    INFINITE HEALTH SCRIPT + GUI MENU
    Tương thích mọi game Roblox
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Settings
local Settings = {
    InfiniteHealth = false,
    GodMode = false,
    HealthAmount = 999999,
    AutoHeal = true,
    RemoveCollision = false
}

-- Thông báo
local function notify(title, text, duration)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title;
        Text = text;
        Duration = duration or 3;
    })
end

-- CREATE GUI
local function createGUI()
    if CoreGui:FindFirstChild("InfiniteHealthGUI") then
        CoreGui:FindFirstChild("InfiniteHealthGUI"):Destroy()
    end
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "InfiniteHealthGUI"
    ScreenGui.Parent = CoreGui
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Parent = ScreenGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    MainFrame.BorderSizePixel = 0
    MainFrame.Position = UDim2.new(0.02, 0, 0.35, 0)
    MainFrame.Size = UDim2.new(0, 300, 0, 380)
    MainFrame.Active = true
    MainFrame.Draggable = true
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 12)
    UICorner.Parent = MainFrame
    
    -- Header
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Parent = MainFrame
    Header.BackgroundColor3 = Color3.fromRGB(255, 50, 100)
    Header.BorderSizePixel = 0
    Header.Size = UDim2.new(1, 0, 0, 50)
    
    local HeaderCorner = Instance.new("UICorner")
    HeaderCorner.CornerRadius = UDim.new(0, 12)
    HeaderCorner.Parent = Header
    
    local Title = Instance.new("TextLabel")
    Title.Parent = Header
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.Size = UDim2.new(0.7, 0, 1, 0)
    Title.Font = Enum.Font.GothamBold
    Title.Text = "💪 Infinite Health"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 18
    Title.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Close Button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Parent = Header
    CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Position = UDim2.new(1, -40, 0, 10)
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 16
    
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseBtn
    
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)
    
    -- Content
    local Content = Instance.new("Frame")
    Content.Name = "Content"
    Content.Parent = MainFrame
    Content.BackgroundTransparency = 1
    Content.Position = UDim2.new(0, 0, 0, 60)
    Content.Size = UDim2.new(1, 0, 1, -60)
    
    -- Create Toggle Function
    local function createToggle(name, text, yPos, defaultValue, callback)
        local ToggleFrame = Instance.new("Frame")
        ToggleFrame.Name = name
        ToggleFrame.Parent = Content
        ToggleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        ToggleFrame.BorderSizePixel = 0
        ToggleFrame.Position = UDim2.new(0, 15, 0, yPos)
        ToggleFrame.Size = UDim2.new(1, -30, 0, 45)
        
        local ToggleCorner = Instance.new("UICorner")
        ToggleCorner.CornerRadius = UDim.new(0, 8)
        ToggleCorner.Parent = ToggleFrame
        
        local Label = Instance.new("TextLabel")
        Label.Parent = ToggleFrame
        Label.BackgroundTransparency = 1
        Label.Position = UDim2.new(0, 15, 0, 0)
        Label.Size = UDim2.new(0.6, 0, 1, 0)
        Label.Font = Enum.Font.Gotham
        Label.Text = text
        Label.TextColor3 = Color3.fromRGB(255, 255, 255)
        Label.TextSize = 13
        Label.TextXAlignment = Enum.TextXAlignment.Left
        
        local ToggleButton = Instance.new("TextButton")
        ToggleButton.Parent = ToggleFrame
        ToggleButton.BackgroundColor3 = defaultValue and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
        ToggleButton.BorderSizePixel = 0
        ToggleButton.Position = UDim2.new(1, -70, 0.5, -15)
        ToggleButton.Size = UDim2.new(0, 55, 0, 30)
        ToggleButton.Font = Enum.Font.GothamBold
        ToggleButton.Text = defaultValue and "ON" or "OFF"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        ToggleButton.TextSize = 12
        
        local BtnCorner = Instance.new("UICorner")
        BtnCorner.CornerRadius = UDim.new(0, 6)
        BtnCorner.Parent = ToggleButton
        
        local isEnabled = defaultValue
        
        ToggleButton.MouseButton1Click:Connect(function()
            isEnabled = not isEnabled
            ToggleButton.Text = isEnabled and "ON" or "OFF"
            ToggleButton.BackgroundColor3 = isEnabled and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
            callback(isEnabled)
        end)
        
        return ToggleButton
    end
    
    -- Create Slider Function
    local function createSlider(name, text, yPos, min, max, default, callback)
        local SliderFrame = Instance.new("Frame")
        SliderFrame.Name = name
        SliderFrame.Parent = Content
        SliderFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        SliderFrame.BorderSizePixel = 0
        SliderFrame.Position = UDim2.new(0, 15, 0, yPos)
        SliderFrame.Size = UDim2.new(1, -30, 0, 55)
        
        local SliderCorner = Instance.new("UICorner")
        SliderCorner.CornerRadius = UDim.new(0, 8)
        SliderCorner.Parent = SliderFrame
        
        local Label = Instance.new("TextLabel")
        Label.Parent = SliderFrame
        Label.BackgroundTransparency = 1
        Label.Position = UDim2.new(0, 15, 0, 5)
        Label.Size = UDim2.new(1, -30, 0, 20)
        Label.Font = Enum.Font.Gotham
        Label.Text = text .. ": " .. default
        Label.TextColor3 = Color3.fromRGB(255, 255, 255)
        Label.TextSize = 12
        Label.TextXAlignment = Enum.TextXAlignment.Left
        
        local SliderBar = Instance.new("Frame")
        SliderBar.Parent = SliderFrame
        SliderBar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
        SliderBar.BorderSizePixel = 0
        SliderBar.Position = UDim2.new(0, 15, 0, 32)
        SliderBar.Size = UDim2.new(1, -30, 0, 8)
        
        local BarCorner = Instance.new("UICorner")
        BarCorner.CornerRadius = UDim.new(1, 0)
        BarCorner.Parent = SliderBar
        
        local SliderFill = Instance.new("Frame")
        SliderFill.Parent = SliderBar
        SliderFill.BackgroundColor3 = Color3.fromRGB(255, 50, 100)
        SliderFill.BorderSizePixel = 0
        SliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        
        local FillCorner = Instance.new("UICorner")
        FillCorner.CornerRadius = UDim.new(1, 0)
        FillCorner.Parent = SliderFill
        
        local SliderButton = Instance.new("TextButton")
        SliderButton.Parent = SliderBar
        SliderButton.BackgroundTransparency = 1
        SliderButton.Size = UDim2.new(1, 0, 1, 0)
        SliderButton.Text = ""
        
        local dragging = false
        
        SliderButton.MouseButton1Down:Connect(function()
            dragging = true
        end)
        
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local mousePos = UserInputService:GetMouseLocation().X
                local barPos = SliderBar.AbsolutePosition.X
                local barSize = SliderBar.AbsoluteSize.X
                local percent = math.clamp((mousePos - barPos) / barSize, 0, 1)
                local value = math.floor(min + (max - min) * percent)
                
                SliderFill.Size = UDim2.new(percent, 0, 1, 0)
                Label.Text = text .. ": " .. value
                callback(value)
            end
        end)
    end
    
    -- Create UI Elements
    local yOffset = 10
    
    createToggle("InfHealth", "🛡️ Infinite Health", yOffset, Settings.InfiniteHealth, function(val)
        Settings.InfiniteHealth = val
        if val then
            setInfiniteHealth()
            notify("Infinite Health", "Enabled!", 2)
        else
            notify("Infinite Health", "Disabled", 2)
        end
    end)
    yOffset = yOffset + 55
    
    createToggle("GodMode", "⚡ God Mode", yOffset, Settings.GodMode, function(val)
        Settings.GodMode = val
        if val then
            notify("God Mode", "You are now immortal!", 2)
        else
            notify("God Mode", "Disabled", 2)
        end
    end)
    yOffset = yOffset + 55
    
    createToggle("AutoHeal", "💚 Auto Heal", yOffset, Settings.AutoHeal, function(val)
        Settings.AutoHeal = val
    end)
    yOffset = yOffset + 55
    
    createToggle("NoCollision", "👻 No Collision", yOffset, Settings.RemoveCollision, function(val)
        Settings.RemoveCollision = val
        if val then
            removeCollision()
            notify("No Collision", "Walk through walls!", 2)
        end
    end)
    yOffset = yOffset + 65
    
    createSlider("HealthAmount", "Health Amount", yOffset, 1000, 999999, Settings.HealthAmount, function(val)
        Settings.HealthAmount = val
        if Settings.InfiniteHealth then
            setInfiniteHealth()
        end
    end)
    yOffset = yOffset + 65
    
    -- Status
    local StatusFrame = Instance.new("Frame")
    StatusFrame.Parent = Content
    StatusFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    StatusFrame.BorderSizePixel = 0
    StatusFrame.Position = UDim2.new(0, 15, 0, yOffset)
    StatusFrame.Size = UDim2.new(1, -30, 0, 70)
    
    local StatusCorner = Instance.new("UICorner")
    StatusCorner.CornerRadius = UDim.new(0, 8)
    StatusCorner.Parent = StatusFrame
    
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Name = "StatusLabel"
    StatusLabel.Parent = StatusFrame
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Size = UDim2.new(1, -20, 1, -10)
    StatusLabel.Position = UDim2.new(0, 10, 0, 5)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.Text = "💡 Press DELETE to toggle menu\n\nCurrent HP: " .. math.floor(humanoid.Health)
    StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    StatusLabel.TextSize = 11
    StatusLabel.TextWrapped = true
    StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    return ScreenGui, StatusLabel
end

local GUI, StatusLabel = createGUI()

-- Toggle menu
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Delete then
        if GUI then
            GUI.MainFrame.Visible = not GUI.MainFrame.Visible
        end
    end
end)

-- Set Infinite Health
function setInfiniteHealth()
    if not Settings.InfiniteHealth then return end
    
    pcall(function()
        humanoid.MaxHealth = Settings.HealthAmount
        humanoid.Health = Settings.HealthAmount
    end)
end

-- Remove Collision
function removeCollision()
    if not Settings.RemoveCollision then return end
    
    pcall(function()
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

-- Auto heal connection
local healthConnection
local function setupAutoHeal()
    if healthConnection then
        healthConnection:Disconnect()
    end
    
    healthConnection = humanoid.HealthChanged:Connect(function(health)
        if Settings.AutoHeal and Settings.InfiniteHealth and health < Settings.HealthAmount then
            humanoid.Health = Settings.HealthAmount
        end
    end)
end

-- Character respawn handler
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = character:WaitForChild("Humanoid")
    
    wait(0.5)
    
    if Settings.InfiniteHealth then
        setInfiniteHealth()
        setupAutoHeal()
        notify("Respawned", "Health restored!", 2)
    end
    
    if Settings.RemoveCollision then
        removeCollision()
    end
end)

-- Main Loop
RunService.Heartbeat:Connect(function()
    pcall(function()
        -- Update status
        if StatusLabel then
            StatusLabel.Text = string.format(
                "💡 Press DELETE to toggle menu\n\nCurrent HP: %d / %d\nGod Mode: %s",
                math.floor(humanoid.Health),
                math.floor(humanoid.MaxHealth),
                Settings.GodMode and "✅ ON" or "❌ OFF"
            )
        end
        
        -- Infinite Health
        if Settings.InfiniteHealth then
            if humanoid.Health < Settings.HealthAmount then
                humanoid.Health = Settings.HealthAmount
            end
        end
        
        -- God Mode
        if Settings.GodMode then
            humanoid.Health = math.huge
            humanoid.MaxHealth = math.huge
        end
        
        -- No Collision
        if Settings.RemoveCollision then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end)
end)

-- Initialize
setupAutoHeal()
notify("✅ Script Loaded!", "Press DELETE to open menu", 4)

print("=== Infinite Health + GUI ===")
print("Press DELETE to toggle menu")
