local player = game:GetService("Players").LocalPlayer
local guiName = "MiniDreyHub"

-- Variáveis
local platformActive = false
local platformPart = nil
local platformSize = 5
local platformSpeed = 0.01
local flyEnabled = false
local flySpeed = 50
local verticalFlyEnabled = false
local verticalFlySpeed = 50
local verticalFlyAxis = "X"
local espEnabled = false
local espObjects = {}

-- Plataforma verde (ativa só enquanto segura)
local function startPlatform()
    if platformActive or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    platformActive = true
    local root = player.Character.HumanoidRootPart
    platformPart = Instance.new("Part")
    platformPart.Size = Vector3.new(platformSize,0.5,platformSize)
    platformPart.Anchored = true
    platformPart.CanCollide = true
    platformPart.Color = Color3.fromRGB(0,255,0)
    platformPart.Material = Enum.Material.Neon
    platformPart.Parent = workspace
    while platformActive and root.Parent do
        platformPart.Position = root.Position - Vector3.new(0,3,0)
        platformPart.Size = Vector3.new(platformSize,0.5,platformSize)
        wait(platformSpeed)
    end
    if platformPart then platformPart:Destroy() platformPart = nil end
end
local function stopPlatform() platformActive = false end

-- Fly normal
local function toggleFly()
    flyEnabled = not flyEnabled
    local humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if humanoid then humanoid.PlatformStand = flyEnabled end
    if flyEnabled then
        spawn(function()
            while flyEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") do
                local root = player.Character.HumanoidRootPart
                local camCF = workspace.CurrentCamera.CFrame
                root.Velocity = camCF.LookVector * flySpeed
                wait()
            end
        end)
    else
        if humanoid then humanoid.PlatformStand = false end
    end
end

-- Fly Vertical (X/Z)
local function toggleVerticalFly()
    verticalFlyEnabled = not verticalFlyEnabled
    local humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if humanoid then humanoid.PlatformStand = verticalFlyEnabled end
    if verticalFlyEnabled and root then
        local gyro = Instance.new("BodyGyro", root)
        gyro.MaxTorque = Vector3.new(400000,400000,400000)
        gyro.P = 4000
        spawn(function()
            while verticalFlyEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") do
                local camCF = workspace.CurrentCamera.CFrame
                root.Velocity = camCF.LookVector * verticalFlySpeed
                if verticalFlyAxis == "X" then
                    gyro.CFrame = root.CFrame * CFrame.Angles(math.rad(verticalFlySpeed),0,0)
                else
                    gyro.CFrame = root.CFrame * CFrame.Angles(0,0,math.rad(verticalFlySpeed))
                end
                wait()
            end
            gyro:Destroy()
        end)
    else
        if humanoid then humanoid.PlatformStand = false end
        if root and root:FindFirstChildOfClass("BodyGyro") then
            root:FindFirstChildOfClass("BodyGyro"):Destroy()
        end
    end
end

-- ESP
local function createESPForPlayer(target)
    if target == player or espObjects[target] then return end
    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "ESP"
    Billboard.Size = UDim2.new(0, 120, 0, 18)
    Billboard.AlwaysOnTop = true
    Billboard.StudsOffset = Vector3.new(0,3,0)
    Billboard.Parent = workspace
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1,0,1,0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = target.Name
    NameLabel.TextColor3 = Color3.fromRGB(0,255,0)
    NameLabel.Font = Enum.Font.SourceSansBold
    NameLabel.TextSize = 14
    NameLabel.Parent = Billboard
    espObjects[target] = Billboard
    local function update()
        if espEnabled and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            Billboard.Adornee = target.Character.HumanoidRootPart
            Billboard.Enabled = true
        else
            Billboard.Enabled = false
        end
    end
    game:GetService("RunService").RenderStepped:Connect(update)
    target.AncestryChanged:Connect(function()
        if not target:IsDescendantOf(game:GetService("Players")) then
            Billboard:Destroy()
            espObjects[target] = nil
        end
    end)
end
for _, p in ipairs(game:GetService("Players"):GetPlayers()) do createESPForPlayer(p) end
game:GetService("Players").PlayerAdded:Connect(createESPForPlayer)

-- GUI compacto com minimizar que realmente oculta tudo menos topo!
local function createGui()
    local oldGui = player.PlayerGui:FindFirstChild(guiName)
    if oldGui then oldGui:Destroy() end

    local width = 320
    local height = 170
    local minimizedHeight = 28

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = guiName
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = player:WaitForChild("PlayerGui")

    local Frame = Instance.new("Frame")
    Frame.Parent = ScreenGui
    Frame.Size = UDim2.new(0,width,0,height)
    Frame.Position = UDim2.new(0.5,-width/2,0.5,-height/2)
    Frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
    Frame.BackgroundTransparency = 0.2
    Frame.Active = true
    Frame.Draggable = true

    local UICorner = Instance.new("UICorner", Frame)
    UICorner.CornerRadius = UDim.new(0,16)
    local UIStroke = Instance.new("UIStroke", Frame)
    UIStroke.Thickness = 3
    UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local gradient = Instance.new("UIGradient", UIStroke)
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0,255,0)),
        ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0,0,255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255,0,255))
    }
    gradient.Rotation = 45

    local Title = Instance.new("TextLabel", Frame)
    Title.Name = "Title"
    Title.Size = UDim2.new(1,0,0,22)
    Title.Position = UDim2.new(0,0,0,0)
    Title.BackgroundTransparency = 1
    Title.Text = "MiniDreyHub"
    Title.TextColor3 = Color3.fromRGB(255,255,255)
    Title.Font = Enum.Font.SourceSansBold
    Title.TextSize = 17

    local MinimizeButton = Instance.new("TextButton", Frame)
    MinimizeButton.Name = "MinimizeButton"
    MinimizeButton.Text = "_"
    MinimizeButton.Size = UDim2.new(0,28,0,22)
    MinimizeButton.Position = UDim2.new(1,-56,0,0)
    MinimizeButton.BackgroundTransparency = 1
    MinimizeButton.TextColor3 = Color3.fromRGB(200,200,255)
    MinimizeButton.Font = Enum.Font.SourceSansBold
    MinimizeButton.TextSize = 21

    local CloseButton = Instance.new("TextButton",Frame)
    CloseButton.Name = "CloseButton"
    CloseButton.Text = "X"
    CloseButton.Size = UDim2.new(0,28,0,22)
    CloseButton.Position = UDim2.new(1,-28,0,0)
    CloseButton.BackgroundTransparency = 1
    CloseButton.TextColor3 = Color3.fromRGB(255,100,100)
    CloseButton.Font = Enum.Font.SourceSansBold
    CloseButton.TextSize = 17
    CloseButton.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
        stopPlatform()
        flyEnabled = false
        verticalFlyEnabled = false
    end)

    -- Listagem para controles, para ocultar/restaurar
    local controls = {}

    local function makeButton(name, posY, callback)
        local btn = Instance.new("TextButton",Frame)
        btn.Size = UDim2.new(0,145,0,24)
        btn.Position = UDim2.new(0,15,0,posY)
        btn.BackgroundColor3 = Color3.fromRGB(35,35,35)
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 14
        btn.Text = name
        btn.Name = "FuncBtn_"..name
        local corner = Instance.new("UICorner", btn)
        corner.CornerRadius = UDim.new(0,12)
        btn.MouseButton1Click:Connect(callback)
        table.insert(controls, btn)
        return btn
    end

    local PlatformButton = makeButton("Plataforma Verde (segure)",30,function() end)
    PlatformButton.MouseButton1Down:Connect(startPlatform)
    PlatformButton.MouseButton1Up:Connect(stopPlatform)
    PlatformButton.MouseLeave:Connect(stopPlatform)

    makeButton("Fly Normal",60,toggleFly)
    makeButton("Fly Vertical",90,toggleVerticalFly)
    local AxisBtn = makeButton("Trocar eixo ("..verticalFlyAxis..")",120,function()
        verticalFlyAxis = (verticalFlyAxis == "X") and "Z" or "X"
        AxisBtn.Text = "Trocar eixo ("..verticalFlyAxis..")"
    end)

    local ESPBtn = Instance.new("TextButton",Frame)
    ESPBtn.Name = "ESPBtn"
    ESPBtn.Size = UDim2.new(0,145,0,20)
    ESPBtn.Position = UDim2.new(0,15,0,150)
    ESPBtn.BackgroundColor3 = Color3.fromRGB(35,35,35)
    ESPBtn.TextColor3 = Color3.fromRGB(255,255,255)
    ESPBtn.Font = Enum.Font.SourceSansBold
    ESPBtn.TextSize = 13
    ESPBtn.Text = "Ativar ESP"
    local espCorner = Instance.new("UICorner", ESPBtn)
    espCorner.CornerRadius = UDim.new(0,12)
    ESPBtn.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        ESPBtn.Text = espEnabled and "Desativar ESP" or "Ativar ESP"
    end)
    table.insert(controls, ESPBtn)

    local function makeLabelBox(label,posY,default,onChange)
        local lbl = Instance.new("TextLabel",Frame)
        lbl.Name = "RegLbl_"..label
        lbl.Text = label
        lbl.Size = UDim2.new(0,110,0,18)
        lbl.Position = UDim2.new(0,170,0,posY)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(255,255,255)
        lbl.Font = Enum.Font.SourceSansBold
        lbl.TextSize = 13
        table.insert(controls, lbl)
        local box = Instance.new("TextBox",Frame)
        box.Name = "RegBox_"..label
        box.Size = UDim2.new(0,45,0,18)
        box.Position = UDim2.new(0,265,0,posY)
        box.BackgroundColor3 = Color3.fromRGB(40,40,40)
        box.Text = tostring(default)
        box.TextColor3 = Color3.fromRGB(0,255,0)
        box.Font = Enum.Font.SourceSansBold
        box.TextSize = 13
        local corner = Instance.new("UICorner", box)
        corner.CornerRadius = UDim.new(0,12)
        box.FocusLost:Connect(function()
            local val = tonumber(box.Text)
            if val then onChange(val) else box.Text = tostring(default) end
        end)
        table.insert(controls, box)
        return box
    end

    makeLabelBox("Vel. Fly:",30,flySpeed,function(v) flySpeed = v end)
    makeLabelBox("Vel. Fly Vert:",60,verticalFlySpeed,function(v) verticalFlySpeed = v end)
    makeLabelBox("Tam. Plataforma:",90,platformSize,function(v) platformSize = v end)
    makeLabelBox("Vel. Plataforma:",120,platformSpeed,function(v) platformSpeed = v end)

    -- Minimizar: oculta todos controles extras, só mostra topo (título, minimizar, fechar)
    local minimized = false
    MinimizeButton.MouseButton1Click:Connect(function()
        minimized = not minimized
        Frame.Size = minimized and UDim2.new(0,width,0,minimizedHeight) or UDim2.new(0,width,0,height)
        for _, v in ipairs(controls) do
            v.Visible = not minimized
        end
    end)
end

createGui()
