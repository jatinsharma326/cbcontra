local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constants"))
local WeaponConfigs = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfigs"))

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local remotes = ReplicatedStorage:WaitForChild(Constants.REMOTES_FOLDER)

local firing = false
local aimY = 0
local aimX = 1
local movingLeft = false
local movingRight = false
local lastLocalShot = 0
local shakeIntensity = 0
local currentWeapon = "Rifle"
local isGameOver = false

local function getRoot()
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

-- UI
local function createHud()
    local gui = Instance.new("ScreenGui")
    gui.Name = "CommandoHud"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = player:WaitForChild("PlayerGui")

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
    panel.BackgroundTransparency = 0.12
    panel.BorderSizePixel = 0
    panel.Position = UDim2.fromOffset(18, 18)
    panel.Size = UDim2.fromOffset(360, 110)
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 200, 255)
    stroke.Thickness = 2
    stroke.Parent = panel

    local stats = Instance.new("TextLabel")
    stats.Name = "Stats"
    stats.BackgroundTransparency = 1
    stats.Font = Enum.Font.GothamBold
    stats.TextColor3 = Color3.fromRGB(235, 255, 255)
    stats.TextSize = 20
    stats.TextXAlignment = Enum.TextXAlignment.Left
    stats.Position = UDim2.fromOffset(14, 10)
    stats.Size = UDim2.fromOffset(330, 30)
    stats.Text = "HP 100   Lives 4   Score 0   Rifle"
    stats.Parent = panel

    local objective = Instance.new("TextLabel")
    objective.Name = "Objective"
    objective.BackgroundTransparency = 1
    objective.Font = Enum.Font.GothamBold
    objective.TextColor3 = Color3.fromRGB(80, 200, 255)
    objective.TextSize = 16
    objective.TextXAlignment = Enum.TextXAlignment.Left
    objective.Position = UDim2.fromOffset(14, 42)
    objective.Size = UDim2.fromOffset(330, 24)
    objective.Text = "REACH CITY HALL"
    objective.Parent = panel

    local wave = Instance.new("TextLabel")
    wave.Name = "Wave"
    wave.BackgroundTransparency = 1
    wave.Font = Enum.Font.Gotham
    wave.TextColor3 = Color3.fromRGB(180, 220, 255)
    wave.TextSize = 15
    wave.TextXAlignment = Enum.TextXAlignment.Left
    wave.Position = UDim2.fromOffset(14, 68)
    wave.Size = UDim2.fromOffset(330, 22)
    wave.Text = "Sprint through the city. Hold fire to fight!"
    wave.Parent = panel

    local timer = Instance.new("TextLabel")
    timer.Name = "Timer"
    timer.BackgroundTransparency = 1
    timer.Font = Enum.Font.GothamBold
    timer.TextColor3 = Color3.fromRGB(255, 80, 80)
    timer.TextSize = 22
    timer.TextXAlignment = Enum.TextXAlignment.Right
    timer.Position = UDim2.new(1, -120, 0, 10)
    timer.Size = UDim2.fromOffset(100, 30)
    timer.Text = "240"
    timer.Parent = panel

    -- Big message overlay
    local overlay = Instance.new("TextLabel")
    overlay.Name = "Overlay"
    overlay.BackgroundTransparency = 1
    overlay.Font = Enum.Font.GothamBlack
    overlay.TextColor3 = Color3.fromRGB(255, 255, 255)
    overlay.TextSize = 48
    overlay.TextStrokeTransparency = 0.4
    overlay.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.Position = UDim2.fromScale(0, 0)
    overlay.Visible = false
    overlay.Parent = gui

    -- Crosshair
    local crosshair = Instance.new("Frame")
    crosshair.Name = "Crosshair"
    crosshair.BackgroundColor3 = Color3.fromRGB(80, 200, 255)
    crosshair.BorderSizePixel = 0
    crosshair.Size = UDim2.fromOffset(6, 6)
    crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
    crosshair.Position = UDim2.fromScale(0.5, 0.5)
    crosshair.Parent = gui

    local crossCorner = Instance.new("UICorner")
    crossCorner.CornerRadius = UDim.new(1, 0)
    crossCorner.Parent = crosshair

    -- Shield / rapidfire small labels
    local buffs = Instance.new("TextLabel")
    buffs.Name = "Buffs"
    buffs.BackgroundTransparency = 1
    buffs.Font = Enum.Font.GothamBold
    buffs.TextColor3 = Color3.fromRGB(120, 220, 255)
    buffs.TextSize = 14
    buffs.TextXAlignment = Enum.TextXAlignment.Left
    buffs.Position = UDim2.fromOffset(14, 90)
    buffs.Size = UDim2.fromOffset(330, 18)
    buffs.Text = ""
    buffs.Parent = panel

    -- Boss health bar
    local bossFrame = Instance.new("Frame")
    bossFrame.Name = "BossFrame"
    bossFrame.AnchorPoint = Vector2.new(0.5, 0)
    bossFrame.Position = UDim2.new(0.5, 0, 0, 20)
    bossFrame.Size = UDim2.fromOffset(560, 32)
    bossFrame.BackgroundColor3 = Color3.fromRGB(20, 6, 8)
    bossFrame.BackgroundTransparency = 0.1
    bossFrame.BorderSizePixel = 0
    bossFrame.Visible = false
    bossFrame.Parent = gui
    local bossCorner = Instance.new("UICorner")
    bossCorner.CornerRadius = UDim.new(0, 6)
    bossCorner.Parent = bossFrame
    local bossStroke = Instance.new("UIStroke")
    bossStroke.Color = Color3.fromRGB(255, 60, 60)
    bossStroke.Thickness = 2
    bossStroke.Parent = bossFrame
    local bossFill = Instance.new("Frame")
    bossFill.Name = "Fill"
    bossFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    bossFill.BorderSizePixel = 0
    bossFill.Size = UDim2.new(1, -6, 1, -12)
    bossFill.Position = UDim2.fromOffset(3, 6)
    bossFill.Parent = bossFrame
    local bossFillCorner = Instance.new("UICorner")
    bossFillCorner.CornerRadius = UDim.new(0, 4)
    bossFillCorner.Parent = bossFill
    local bossLbl = Instance.new("TextLabel")
    bossLbl.BackgroundTransparency = 1
    bossLbl.Font = Enum.Font.GothamBlack
    bossLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    bossLbl.TextStrokeTransparency = 0.3
    bossLbl.TextSize = 18
    bossLbl.Size = UDim2.fromScale(1, 1)
    bossLbl.Text = "WARLORD"
    bossLbl.Parent = bossFrame

    -- Damage vignette
    local vignette = Instance.new("Frame")
    vignette.Name = "Vignette"
    vignette.BackgroundColor3 = Color3.fromRGB(255, 30, 30)
    vignette.BackgroundTransparency = 1
    vignette.BorderSizePixel = 0
    vignette.Size = UDim2.fromScale(1, 1)
    vignette.Parent = gui
    vignette.ZIndex = 0

    return {
        Stats = stats,
        Objective = objective,
        Wave = wave,
        Timer = timer,
        Overlay = overlay,
        Buffs = buffs,
        BossFrame = bossFrame,
        BossFill = bossFill,
        BossLbl = bossLbl,
        Vignette = vignette,
    }
end

local hud = createHud()

-- Touch controls (mobile)
local function createTouchControls()
    if not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled then
        return
    end
    local gui = player.PlayerGui:FindFirstChild("CommandoHud")
    if not gui then return end

    local function makeButton(name, pos, size, color, text)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Position = pos
        btn.Size = size
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.BackgroundColor3 = color
        btn.BackgroundTransparency = 0.35
        btn.Text = text
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 22
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.AutoButtonColor = false
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = btn
        btn.Parent = gui
        return btn
    end

    local leftBtn = makeButton("MoveLeft", UDim2.new(0, 90, 1, -140), UDim2.fromOffset(90, 90), Color3.fromRGB(80, 200, 255), "<")
    local rightBtn = makeButton("MoveRight", UDim2.new(0, 200, 1, -140), UDim2.fromOffset(90, 90), Color3.fromRGB(80, 200, 255), ">")
    local jumpBtn = makeButton("Jump", UDim2.new(1, -110, 1, -240), UDim2.fromOffset(100, 100), Color3.fromRGB(120, 255, 140), "JUMP")
    local fireBtn = makeButton("Fire", UDim2.new(1, -110, 1, -130), UDim2.fromOffset(120, 120), Color3.fromRGB(255, 80, 80), "FIRE")
    local upBtn = makeButton("AimUp", UDim2.new(0, 320, 1, -200), UDim2.fromOffset(70, 70), Color3.fromRGB(180, 180, 180), "^")
    local downBtn = makeButton("AimDown", UDim2.new(0, 320, 1, -100), UDim2.fromOffset(70, 70), Color3.fromRGB(180, 180, 180), "v")

    leftBtn.InputBegan:Connect(function() movingLeft = true; aimX = -1 end)
    leftBtn.InputEnded:Connect(function() movingLeft = false; if movingRight then aimX = 1 end end)
    rightBtn.InputBegan:Connect(function() movingRight = true; aimX = 1 end)
    rightBtn.InputEnded:Connect(function() movingRight = false; if movingLeft then aimX = -1 end end)
    fireBtn.InputBegan:Connect(function() firing = true end)
    fireBtn.InputEnded:Connect(function() firing = false end)
    upBtn.InputBegan:Connect(function() aimY = 0.72 end)
    upBtn.InputEnded:Connect(function() aimY = 0 end)
    downBtn.InputBegan:Connect(function() aimY = -0.72 end)
    downBtn.InputEnded:Connect(function() aimY = 0 end)
    jumpBtn.InputBegan:Connect(function()
        if isGameOver then return end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
end
task.defer(createTouchControls)

-- Movement drive for touch (mobile) users
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
    RunService.Heartbeat:Connect(function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or isGameOver then return end
        local move = 0
        if movingLeft then move -= 1 end
        if movingRight then move += 1 end
        humanoid:Move(Vector3.new(move, 0, 0), false)
    end)
end

local function showOverlay(text, color)
    hud.Overlay.Text = text
    hud.Overlay.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    hud.Overlay.Visible = true
    TweenService:Create(hud.Overlay, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
end

local function hideOverlay()
    local tween = TweenService:Create(hud.Overlay, TweenInfo.new(0.3), { TextTransparency = 1 })
    tween:Play()
    tween.Completed:Connect(function()
        hud.Overlay.Visible = false
    end)
end

-- Networking
local lastHealth = 100
remotes[Constants.STATE_REMOTE].OnClientEvent:Connect(function(health, lives, score, weapon, gameOver, shield, rapidRemain)
    hud.Stats.Text = string.format("HP %d   Lives %d   Score %d   %s", health, lives, score, weapon)
    currentWeapon = weapon
    isGameOver = gameOver
    local parts = {}
    if shield and shield > 0 then
        table.insert(parts, string.format("SHIELD %d", shield))
    end
    if rapidRemain and rapidRemain > 0 then
        table.insert(parts, string.format("RAPID %ds", math.ceil(rapidRemain)))
    end
    hud.Buffs.Text = table.concat(parts, "   ")

    if health < lastHealth then
        -- damage flash
        hud.Vignette.BackgroundTransparency = 0.4
        TweenService:Create(hud.Vignette, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
        shakeIntensity = math.max(shakeIntensity, Constants.CAMERA_SHAKE_DAMAGE)
    end
    lastHealth = health

    if gameOver then
        showOverlay("MISSION FAILED", Color3.fromRGB(255, 60, 60))
    end
end)

remotes[Constants.GAME_REMOTE].OnClientEvent:Connect(function(event, value, status)
    if event == "Wave" then
        hud.Wave.Text = string.format("%s: %s", string.upper(value), status == "Incoming" and "INCOMING" or "CLEARED")
        if status == "Incoming" then
            hud.Wave.TextColor3 = Color3.fromRGB(255, 80, 80)
        elseif status == "Cleared" then
            hud.Wave.TextColor3 = Color3.fromRGB(80, 255, 120)
        end
    elseif event == "Timer" then
        hud.Timer.Text = tostring(value)
        if value <= 30 then
            hud.Timer.TextColor3 = Color3.fromRGB(255, 60, 60)
        end
    elseif event == "Win" then
        showOverlay("MISSION COMPLETE", Color3.fromRGB(80, 255, 200))
    elseif event == "Lose" then
        showOverlay("MISSION FAILED", Color3.fromRGB(255, 60, 60))
    elseif event == "Reset" then
        hideOverlay()
        hud.Wave.Text = "Sprint through the city!"
    elseif event == "Boss" then
        if value then
            hud.BossFrame.Visible = true
            hud.BossLbl.Text = string.upper(value)
            local frac = math.clamp(status or 0, 0, 1)
            TweenService:Create(hud.BossFill, TweenInfo.new(0.25), { Size = UDim2.new(frac, -6, 1, -12) }):Play()
        else
            hud.BossFrame.Visible = false
        end
    end
end)

remotes[Constants.OBJECTIVE_REMOTE].OnClientEvent:Connect(function(text)
    hud.Objective.Text = text
end)

-- Effects
remotes[Constants.EFFECT_REMOTE].OnClientEvent:Connect(function(effectType, position, extra)
    if effectType == "Shake" then
        local root = getRoot()
        local dist = root and position and (root.Position - position).Magnitude or 0
        local falloff = math.clamp(1 - dist / 120, 0, 1)
        shakeIntensity = math.max(shakeIntensity, (extra or 0.2) * falloff)
    end
end)

-- Input
UserInputService.InputBegan:Connect(function(input, processed)
    if processed or isGameOver then
        return
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.F then
        firing = true
    elseif input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
        aimY = 0.72
    elseif input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.Down then
        aimY = -0.72
    elseif input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
        movingLeft = true
        aimX = -1
    elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
        movingRight = true
        aimX = 1
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.F then
        firing = false
    elseif input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.Down then
        aimY = 0
    elseif input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
        movingLeft = false
        if movingRight then
            aimX = 1
        end
    elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
        movingRight = false
        if movingLeft then
            aimX = -1
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if isGameOver then
        return
    end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Camera + fire loop
RunService.RenderStepped:Connect(function()
    local root = getRoot()
    if not root then
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.AutoRotate = false
    end

    -- Only reset CFrame when Z drifted or rotation is off; preserves velocity from physics.
    local pos = root.Position
    local desiredYaw = aimX > 0 and math.rad(90) or math.rad(-90)
    local _, currentYaw, _ = root.CFrame:ToOrientation()
    local yawOff = math.abs(currentYaw - desiredYaw)
    local zOff = math.abs(pos.Z - Constants.PLANE_Z)
    if zOff > 0.15 or yawOff > 0.05 then
        local vel = root.AssemblyLinearVelocity
        local ang = root.AssemblyAngularVelocity
        root.CFrame = CFrame.new(pos.X, pos.Y, Constants.PLANE_Z) * CFrame.Angles(0, desiredYaw, 0)
        root.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, ang.Y, 0)
    end

    local shakeOffset = Vector3.new(
        math.random(-shakeIntensity * 100, shakeIntensity * 100) / 100,
        math.random(-shakeIntensity * 100, shakeIntensity * 100) / 100,
        0
    )
    shakeIntensity = math.max(0, shakeIntensity - 0.02)

    local facingLookAhead = Constants.CAMERA_LOOK_AHEAD * aimX
    local target = Vector3.new(
        root.Position.X + facingLookAhead,
        root.Position.Y + Constants.CAMERA_HEIGHT,
        Constants.PLANE_Z + Constants.CAMERA_DISTANCE
    ) + shakeOffset

    local lookAt = Vector3.new(
        root.Position.X + facingLookAhead,
        root.Position.Y + 5,
        Constants.PLANE_Z
    )

    camera.CameraType = Enum.CameraType.Scriptable
    camera.FieldOfView = Constants.CAMERA_FOV
    camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(target, lookAt), 0.16)

    if firing and not isGameOver and os.clock() - lastLocalShot > 0.05 then
        lastLocalShot = os.clock()
        remotes[Constants.FIRE_REMOTE]:FireServer(aimY, aimX)
        shakeIntensity = math.max(shakeIntensity, Constants.CAMERA_SHAKE_RECOIL)
    end
end)
