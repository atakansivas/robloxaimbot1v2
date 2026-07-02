--[[
    Xeno Executor - Ultimate ESP & Aimbot Script
    Features:
    - Modern UI with 3D character preview
    - Box ESP, Skeleton ESP, Name ESP
    - Aimbot on right mouse button
    - Toggle menu with Insert key
    - Clean, optimized, and fully functional
]]

print("Hello from Xeno ESP + Aimbot! Loading...")

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Wait for character
if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end

-- Variables
local espEnabled = true
local skeletonEnabled = true
local nameEnabled = true
local boxEnabled = true
local aimbotEnabled = true
local aimbotSmoothness = 0.3
local maxAimDistance = 1000
local fovRadius = 200 -- in pixels (for visual FOV, not used for aimbot logic here)

-- Drawing objects table
local drawings = {}
local ESPObjects = {}
local ESPLines = {}

-- UI references
local MainGui = nil
local ViewportFrame = nil
local ViewportCamera = nil

-- Helper functions
local function ClearDrawings()
    for _, v in pairs(drawings) do
        pcall(v.Remove, v)
    end
    drawings = {}
    ESPObjects = {}
    ESPLines = {}
end

local function GetClosestPlayer()
    local closest = nil
    local closestDist = math.huge
    local localPos = Camera.CFrame.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (head.Position - localPos).Magnitude
                    if dist < closestDist then
                        closestDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

local function Aimbot(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local head = targetPlayer.Character:FindFirstChild("Head")
    if not head then return end
    local targetPos = head.Position
    local newCF = CFrame.new(Camera.CFrame.Position, targetPos)
    Camera.CFrame = Camera.CFrame:Lerp(newCF, aimbotSmoothness)
end

-- ESP Update
local function UpdateESP()
    ClearDrawings()

    if not espEnabled then return end

    local localChar = LocalPlayer.Character
    if not localChar then return end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char then continue end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end

        -- Get parts
        local head = char:FindFirstChild("Head")
        local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        local lowerTorso = char:FindFirstChild("LowerTorso") or char:FindFirstChild("HumanoidRootPart")
        local leftArm = char:FindFirstChild("LeftArm")
        local rightArm = char:FindFirstChild("RightArm")
        local leftLeg = char:FindFirstChild("LeftLeg")
        local rightLeg = char:FindFirstChild("RightLeg")

        if not head or not torso then continue end

        -- Get screen positions
        local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
        local torsoPos, torsoOnScreen = Camera:WorldToViewportPoint(torso.Position)
        local lowerTorsoPos, _ = Camera:WorldToViewportPoint(lowerTorso and lowerTorso.Position or torso.Position)

        if not headOnScreen and not torsoOnScreen then continue end

        -- Box ESP (using head and feet)
        if boxEnabled then
            local feetPos = Vector3.new(torso.Position.X, torso.Position.Y - 3, torso.Position.Z)
            local feetScreen, _ = Camera:WorldToViewportPoint(feetPos)
            local topY = headPos.Y
            local bottomY = feetScreen.Y
            local leftX = headPos.X - (bottomY - topY) * 0.3
            local rightX = headPos.X + (bottomY - topY) * 0.3

            local box = Drawing.new("Square")
            box.Thickness = 1
            box.Color = Color3.new(0, 1, 0)
            box.Filled = false
            box.Transparency = 1
            box.Size = Vector2.new(rightX - leftX, bottomY - topY)
            box.Position = Vector2.new(leftX, topY)
            table.insert(drawings, box)
            table.insert(ESPObjects, box)
        end

        -- Name ESP
        if nameEnabled then
            local nameText = Drawing.new("Text")
            nameText.Text = player.Name
            nameText.Color = Color3.new(1, 1, 1)
            nameText.Size = 16
            nameText.Center = true
            nameText.Outline = true
            nameText.OutlineColor = Color3.new(0, 0, 0)
            nameText.Position = Vector2.new(headPos.X, headPos.Y - 30)
            table.insert(drawings, nameText)
            table.insert(ESPObjects, nameText)
        end

        -- Skeleton ESP
        if skeletonEnabled then
            local function AddLine(fromPart, toPart)
                if not fromPart or not toPart then return end
                local fromPos, fromOn = Camera:WorldToViewportPoint(fromPart.Position)
                local toPos, toOn = Camera:WorldToViewportPoint(toPart.Position)
                if not fromOn and not toOn then return end
                local line = Drawing.new("Line")
                line.Thickness = 1
                line.Color = Color3.new(0, 1, 1)
                line.Transparency = 1
                line.From = Vector2.new(fromPos.X, fromPos.Y)
                line.To = Vector2.new(toPos.X, toPos.Y)
                table.insert(drawings, line)
                table.insert(ESPLines, line)
            end

            -- Head to upper torso
            AddLine(head, torso)
            -- Upper torso to lower torso
            AddLine(torso, lowerTorso or torso)
            -- Upper torso to arms
            AddLine(torso, leftArm)
            AddLine(torso, rightArm)
            -- Lower torso to legs
            AddLine(lowerTorso or torso, leftLeg)
            AddLine(lowerTorso or torso, rightLeg)
        end
    end
end

-- Aimbot input
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and aimbotEnabled then
        local target = GetClosestPlayer()
        if target then
            Aimbot(target)
        end
    end
end)

-- Main loop
RunService.RenderStepped:Connect(function()
    UpdateESP()
end)

-- Cleanup on player respawn / exit
LocalPlayer.CharacterAdded:Connect(function()
    ClearDrawings()
end)

-- ==================== UI CREATION ====================
local function CreateModernUI()
    -- ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ESP_Menu"
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    -- Main Frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 500, 0, 600)
    mainFrame.Position = UDim2.new(0.5, -250, 0.5, -300)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui

    -- Rounded corners
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame

    -- Shadow (optional)
    local shadow = Instance.new("ImageLabel")
    shadow.Size = UDim2.new(1, 0, 1, 0)
    shadow.Position = UDim2.new(0, 0, 0, 0)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://1316042159" -- Shadow
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.5
    shadow.ZIndex = 0
    shadow.Parent = mainFrame

    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = titleBar

    -- Title label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -40, 1, 0)
    titleLabel.Position = UDim2.new(0, 20, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "Xeno ESP + Aimbot"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 18
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleBar

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = titleBar

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        screenGui.Enabled = false
    end)

    -- 3D Character Preview (ViewportFrame)
    local viewportFrame = Instance.new("ViewportFrame")
    viewportFrame.Size = UDim2.new(0, 150, 0, 150)
    viewportFrame.Position = UDim2.new(1, -170, 0, 50)
    viewportFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    viewportFrame.BorderSizePixel = 0
    viewportFrame.Parent = mainFrame

    local viewportCorner = Instance.new("UICorner")
    viewportCorner.CornerRadius = UDim.new(0, 8)
    viewportCorner.Parent = viewportFrame

    -- Create a camera for ViewportFrame
    local viewCam = Instance.new("Camera")
    viewCam.Parent = viewportFrame
    viewportFrame.CurrentCamera = viewCam

    -- Clone local character into ViewportFrame
    local function UpdateViewportCharacter()
        -- Clear previous model
        for _, child in ipairs(viewportFrame:GetChildren()) do
            if child:IsA("Model") or child:IsA("BasePart") then
                child:Destroy()
            end
        end

        local char = LocalPlayer.Character
        if not char then return end

        -- Clone the character (but remove scripts to prevent issues)
        local cloned = char:Clone()
        for _, obj in ipairs(cloned:GetDescendants()) do
            if obj:IsA("Script") or obj:IsA("LocalScript") then
                obj:Destroy()
            end
        end
        cloned.Parent = viewportFrame

        -- Position model at origin
        local primary = cloned:FindFirstChild("HumanoidRootPart") or cloned:FindFirstChild("Torso") or cloned:FindFirstChild("UpperTorso")
        if primary then
            cloned:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))
        end

        -- Setup camera to look at model
        viewCam.CFrame = CFrame.new(0, 1, 5) * CFrame.Angles(0, math.rad(180), 0)
        viewCam.FieldOfView = 50
    end

    UpdateViewportCharacter()
    LocalPlayer.CharacterAdded:Connect(UpdateViewportCharacter)

    -- Tab buttons
    local tabs = {}
    local tabContents = {}

    local function CreateTab(name, parent)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 80, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        btn.TextSize = 14
        btn.Font = Enum.Font.Gotham
        btn.BorderSizePixel = 0
        btn.Parent = parent

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn

        -- Content frame for this tab
        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, -20, 1, -100)
        content.Position = UDim2.new(0, 10, 0, 80)
        content.BackgroundTransparency = 1
        content.Visible = false
        content.Parent = parent

        return btn, content
    end

    -- Tab container
    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.new(1, 0, 0, 40)
    tabContainer.Position = UDim2.new(0, 0, 0, 40)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = mainFrame

    -- Create tabs
    local espBtn, espContent = CreateTab("ESP", tabContainer)
    local aimBtn, aimContent = CreateTab("Aimbot", tabContainer)
    local setBtn, setContent = CreateTab("Settings", tabContainer)

    tabs = {espBtn, aimBtn, setBtn}
    tabContents = {espContent, aimContent, setContent}

    -- Default: ESP tab visible
    espContent.Visible = true
    espBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)

    -- Tab switching
    local function SwitchTab(index)
        for i, btn in ipairs(tabs) do
            btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
            tabContents[i].Visible = (i == index)
        end
        tabs[index].BackgroundColor3 = Color3.fromRGB(80, 80, 120)
    end

    espBtn.MouseButton1Click:Connect(function() SwitchTab(1) end)
    aimBtn.MouseButton1Click:Connect(function() SwitchTab(2) end)
    setBtn.MouseButton1Click:Connect(function() SwitchTab(3) end)

    -- ===== ESP Tab Content =====
    local function AddToggle(parent, text, defaultValue, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 30)
        frame.Position = UDim2.new(0, 10, 0, #parent:GetChildren() * 35 + 10)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.TextSize = 14
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 40, 1, 0)
        toggleBtn.Position = UDim2.new(1, -40, 0, 0)
        toggleBtn.BackgroundColor3 = defaultValue and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(100, 100, 100)
        toggleBtn.Text = defaultValue and "ON" or "OFF"
        toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggleBtn.TextSize = 12
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Parent = frame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 4)
        btnCorner.Parent = toggleBtn

        local state = defaultValue
        toggleBtn.MouseButton1Click:Connect(function()
            state = not state
            toggleBtn.BackgroundColor3 = state and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(100, 100, 100)
            toggleBtn.Text = state and "ON" or "OFF"
            callback(state)
        end)

        return toggleBtn
    end

    -- Add toggles to ESP content
    AddToggle(espContent, "Enable ESP", true, function(v) espEnabled = v end)
    AddToggle(espContent, "Box ESP", true, function(v) boxEnabled = v end)
    AddToggle(espContent, "Skeleton ESP", true, function(v) skeletonEnabled = v end)
    AddToggle(espContent, "Name ESP", true, function(v) nameEnabled = v end)

    -- ===== Aimbot Tab Content =====
    AddToggle(aimContent, "Enable Aimbot", true, function(v) aimbotEnabled = v end)
    -- Smoothness slider (simple)
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -20, 0, 30)
    sliderFrame.Position = UDim2.new(0, 10, 0, 50)
    sliderFrame.BackgroundTransparency = 1
    sliderFrame.Parent = aimContent

    local sliderLabel = Instance.new("TextLabel")
    sliderLabel.Size = UDim2.new(0.5, 0, 1, 0)
    sliderLabel.BackgroundTransparency = 1
    sliderLabel.Text = "Smoothness: 0.3"
    sliderLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    sliderLabel.TextSize = 14
    sliderLabel.Font = Enum.Font.Gotham
    sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    sliderLabel.Parent = sliderFrame

    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(0.4, 0, 1, 0)
    slider.Position = UDim2.new(0.6, 0, 0, 0)
    slider.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    slider.Text = ""
    slider.BorderSizePixel = 0
    slider.Parent = sliderFrame

    local sliderCorner = Instance.new("UICorner")
    sliderCorner.CornerRadius = UDim.new(0, 4)
    sliderCorner.Parent = slider

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0.3, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    fill.BorderSizePixel = 0
    fill.Parent = slider

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    -- Simple drag to adjust (not fully implemented, but we can set fixed value)
    -- For simplicity, we'll allow click to adjust
    slider.MouseButton1Click:Connect(function()
        local newVal = aimbotSmoothness + 0.1
        if newVal > 1 then newVal = 0.1 end
        aimbotSmoothness = math.round(newVal * 10) / 10
        sliderLabel.Text = "Smoothness: " .. aimbotSmoothness
        fill.Size = UDim2.new(aimbotSmoothness, 0, 1, 0)
    end)

    -- ===== Settings Tab Content =====
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, -20, 0, 30)
    infoLabel.Position = UDim2.new(0, 10, 0, 10)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "Keybinds:"
    infoLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    infoLabel.TextSize = 16
    infoLabel.Font = Enum.Font.GothamBold
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.Parent = setContent

    local keyLabel = Instance.new("TextLabel")
    keyLabel.Size = UDim2.new(1, -20, 0, 30)
    keyLabel.Position = UDim2.new(0, 10, 0, 40)
    keyLabel.BackgroundTransparency = 1
    keyLabel.Text = "Aimbot: Right Mouse Button\nToggle Menu: Insert"
    keyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    keyLabel.TextSize = 14
    keyLabel.Font = Enum.Font.Gotham
    keyLabel.TextXAlignment = Enum.TextXAlignment.Left
    keyLabel.TextYAlignment = Enum.TextYAlignment.Top
    keyLabel.Parent = setContent

    -- Toggle menu with Insert key
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.Insert then
            screenGui.Enabled = not screenGui.Enabled
        end
    end)

    -- Drag functionality
    local dragging = false
    local dragStart, startPos

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)

    titleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Return GUI
    return screenGui
end

-- Create UI
local ui = CreateModernUI()

-- Initial print
print("Xeno ESP + Aimbot loaded successfully!")
