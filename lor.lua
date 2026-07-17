-- =============================================
-- ОБНОВЛЁННЫЙ ВИЗУАЛЬНЫЙ ХАБ (с учётом твоей фотки)
-- Крылья прозрачные, звёздочки как на скрине (много, плавно падают)
-- Скопируй ВЕСЬ код ниже
-- =============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

local isHubOpen = false

-- Настройки
local settings = {
    wings = false,
    wingsTransparency = 0.35,
    chineseHat = false,
    hatTransparency = 0.1,
    starParticles = false,
    starAmount = 4,          -- количество звёздочек за тик
    starTransparency = 0.15,
    starColor = Color3.fromRGB(255, 220, 100)
}

local hat = nil
local wingsModel = nil
local starConnection = nil

-- ==================== GUI ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VisualHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 520)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 60)
title.BackgroundTransparency = 1
title.Text = "🌟 VISUAL HUB 🌟"
title.TextColor3 = Color3.fromRGB(255, 215, 0)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -48, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextScaled = true
closeBtn.Parent = mainFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 10)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -80)
scroll.Position = UDim2.new(0, 10, 0, 70)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 12)
listLayout.Parent = scroll

local function createToggle(name, key)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.Parent = scroll
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "   " .. name
    label.TextColor3 = Color3.new(1,1,1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextScaled = true
    label.Parent = frame

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.new(0, 80, 0, 36)
    switch.Position = UDim2.new(1, -90, 0.5, -18)
    switch.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
    switch.Text = "OFF"
    switch.TextColor3 = Color3.new(1,1,1)
    switch.TextScaled = true
    switch.Parent = frame
    Instance.new("UICorner", switch).CornerRadius = UDim.new(0, 8)

    switch.MouseButton1Click:Connect(function()
        settings[key] = not settings[key]
        if settings[key] then
            switch.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
            switch.Text = "ON"
        else
            switch.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
            switch.Text = "OFF"
        end
    end)
end

local function createSlider(name, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 70)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.Parent = scroll
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 25)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true
    label.Parent = frame

    local sliderBar = Instance.new("Frame")
    sliderBar.Size = UDim2.new(1, -30, 0, 8)
    sliderBar.Position = UDim2.new(0, 15, 0, 45)
    sliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    sliderBar.Parent = frame
    Instance.new("UICorner", sliderBar).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0.5, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.Parent = sliderBar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 40, 0, 20)
    valueLabel.Position = UDim2.new(1, -35, 0, 38)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.new(1,1,1)
    valueLabel.Parent = frame

    -- Логика слайдера
    local dragging = false
    fill.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function() dragging = false end)

    RunService.RenderStepped:Connect(function()
        if dragging then
            local mouseX = UserInputService:GetMouseLocation().X
            local barPos = sliderBar.AbsolutePosition.X
            local barSize = sliderBar.AbsoluteSize.X
            local percent = math.clamp((mouseX - barPos) / barSize, 0, 1)
            fill.Size = UDim2.new(percent, 0, 1, 0)
            local val = math.floor(min + (max - min) * percent)
            valueLabel.Text = tostring(val)
            callback(val)
        end
    end)

    callback(default)
end

createToggle("Крылья (прозрачные)", "wings")
createSlider("Прозрачность крыльев", 0, 100, 35, function(v) settings.wingsTransparency = v/100 end)

createToggle("Китайская шляпа", "chineseHat")
createSlider("Прозрачность шляпы", 0, 100, 10, function(v) settings.hatTransparency = v/100 end)

createToggle("Звёздочки (как на фото)", "starParticles")
createSlider("Количество звёзд", 1, 12, 4, function(v) settings.starAmount = v end)
createSlider("Прозрачность звёзд", 0, 100, 15, function(v) settings.starTransparency = v/100 end)

-- ==================== ВИЗУАЛЫ ====================

local function updateWings()
    if not wingsModel then return end
    for _, part in pairs(wingsModel:GetChildren()) do
        if part:IsA("Part") then
            part.Transparency = settings.wingsTransparency
        end
    end
end

local function toggleWings(enabled)
    if enabled then
        if wingsModel then wingsModel:Destroy() end
        wingsModel = Instance.new("Model")
        wingsModel.Name = "Wings"
        wingsModel.Parent = character

        for side = -1, 1, 2 do
            local wing = Instance.new("Part")
            wing.Size = Vector3.new(0.35, 5.5, 3)
            wing.Color = Color3.fromRGB(180, 220, 255)
            wing.Transparency = settings.wingsTransparency
            wing.CanCollide = false
            wing.Parent = wingsModel

            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = "rbxassetid://241137351"
            mesh.Scale = Vector3.new(1.2, 1.2, 1.2)
            mesh.Parent = wing

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
            weld.Part1 = wing
            weld.Parent = wing
            wing.Position += Vector3.new(2 * side, 0.8, -0.6)
        end
    else
        if wingsModel then wingsModel:Destroy() wingsModel = nil end
    end
end

local function toggleHat(enabled)
    if enabled then
        if hat then hat:Destroy() end
        hat = Instance.new("Part")
        hat.Size = Vector3.new(3.8, 1.6, 3.8)
        hat.Transparency = settings.hatTransparency
        hat.Color = Color3.fromRGB(255, 210, 90)
        hat.CanCollide = false
        hat.Parent = character

        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://607472198"
        mesh.Scale = Vector3.new(1.7, 1.7, 1.7)
        mesh.Parent = hat

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = character:FindFirstChild("Head")
        weld.Part1 = hat
        weld.Parent = hat
    else
        if hat then hat:Destroy() hat = nil end
    end
end

local function createStar()
    local star = Instance.new("Part")
    star.Size = Vector3.new(0.7, 0.7, 0.7)
    star.Shape = Enum.PartType.Ball
    star.Color = settings.starColor
    star.Transparency = settings.starTransparency
    star.CanCollide = false
    star.Anchored = false
    star.Parent = workspace

    local bg = Instance.new("BillboardGui", star)
    bg.Size = UDim2.new(4,0,4,0)
    bg.AlwaysOnTop = true
    local img = Instance.new("ImageLabel", bg)
    img.Size = UDim2.new(1,0,1,0)
    img.BackgroundTransparency = 1
    img.Image = "rbxassetid://6031097225"
    img.ImageColor3 = settings.starColor

    return star
end

local function toggleStars(enabled)
    if enabled then
        if starConnection then starConnection:Disconnect() end
        starConnection = RunService.Heartbeat:Connect(function()
            if not settings.starParticles or not root then return end

            for i = 1, settings.starAmount do
                local star = createStar()
                local offset = Vector3.new(math.random(-8,8), math.random(3,9), math.random(-8,8))
                star.Position = root.Position + offset

                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(2000, 800, 2000)
                bv.Velocity = Vector3.new(math.random(-6,6), -math.random(4,9), math.random(-6,6))
                bv.Parent = star

                spawn(function()
                    wait(1.2 + math.random()*0.8)
                    TweenService:Create(star, TweenInfo.new(1.6, Enum.EasingStyle.Sine), {Transparency = 1}):Play()
                    wait(1.8)
                    if star and star.Parent then star:Destroy() end
                end)
            end
        end)
    else
        if starConnection then starConnection:Disconnect() starConnection = nil end
    end
end

-- Обновление настроек в реальном времени
RunService.Heartbeat:Connect(function()
    if wingsModel then updateWings() end
    if hat then hat.Transparency = settings.hatTransparency end
end)

-- Переключение тогглов
RunService.RenderStepped:Connect(function()
    if settings.wings and not wingsModel then toggleWings(true)
    elseif not settings.wings and wingsModel then toggleWings(false) end

    if settings.chineseHat and not hat then toggleHat(true)
    elseif not settings.chineseHat and hat then toggleHat(false) end
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    wait(1.5)
    root = character:WaitForChild("HumanoidRootPart")
    if settings.wings then toggleWings(true) end
    if settings.chineseHat then toggleHat(true) end
end)

-- Открытие хаба
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        isHubOpen = not isHubOpen
        mainFrame.Visible = isHubOpen
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    isHubOpen = false
    mainFrame.Visible = false
end)

print("✅ Обновлённый Visual Hub загружен!")
print("Right Shift — открыть меню")
print("Звёздочки теперь падают как на твоей фотке")
