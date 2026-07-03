local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)

local EffectService = {}

local function effectsFolder()
    return Workspace:WaitForChild(Constants.RUNTIME_FOLDER):WaitForChild(Constants.EFFECTS_FOLDER)
end

function EffectService.SpawnHit(position, color)
    local folder = effectsFolder()
    -- Bright flash
    local flash = Instance.new("Part")
    flash.Shape = Enum.PartType.Ball
    flash.Size = Vector3.new(2.4, 2.4, 2.4)
    flash.Anchored = true
    flash.CanCollide = false
    flash.Material = Enum.Material.Neon
    flash.Color = Color3.fromRGB(255, 255, 255)
    flash.Position = position
    flash.Parent = folder
    Debris:AddItem(flash, 0.08)
    for _ = 1, 10 do
        local spark = Instance.new("Part")
        spark.Shape = Enum.PartType.Ball
        spark.Size = Vector3.new(0.5, 0.5, 0.5)
        spark.Color = color or Color3.fromRGB(255, 255, 255)
        spark.Material = Enum.Material.Neon
        spark.Anchored = false
        spark.CanCollide = false
        spark.Position = position
        spark.AssemblyLinearVelocity = Vector3.new(math.random(-24, 24), math.random(-24, 24), math.random(-10, 10))
        spark.Parent = folder
        Debris:AddItem(spark, 0.4)
    end
end

function EffectService.SpawnExplosion(position, size)
    local folder = effectsFolder()
    local maxSize = (size or 18) * 1.5

    local core = Instance.new("Part")
    core.Shape = Enum.PartType.Ball
    core.Size = Vector3.new(1, 1, 1)
    core.Color = Color3.fromRGB(255, 255, 200)
    core.Material = Enum.Material.Neon
    core.Anchored = true
    core.CanCollide = false
    core.Position = position
    core.Parent = folder

    local outer = Instance.new("Part")
    outer.Shape = Enum.PartType.Ball
    outer.Size = Vector3.new(1, 1, 1)
    outer.Color = Color3.fromRGB(255, 100, 20)
    outer.Material = Enum.Material.Neon
    outer.Anchored = true
    outer.CanCollide = false
    outer.Position = position
    outer.Parent = folder

    local grow = 0
    local connection
    connection = RunService.Heartbeat:Connect(function(dt)
        grow += dt * maxSize * 1.4
        local t = grow / maxSize
        if core and core.Parent then
            core.Size = Vector3.new(grow * 0.6, grow * 0.6, grow * 0.6)
            core.Transparency = math.min(1, t * 1.5)
        end
        if outer and outer.Parent then
            outer.Size = Vector3.new(grow, grow, grow)
            outer.Transparency = math.min(1, t)
        end
        if grow >= maxSize then
            connection:Disconnect()
            if core and core.Parent then core:Destroy() end
            if outer and outer.Parent then outer:Destroy() end
        end
    end)

    for _ = 1, 18 do
        local spark = Instance.new("Part")
        spark.Shape = Enum.PartType.Ball
        spark.Size = Vector3.new(math.random(4, 8) / 10, math.random(4, 8) / 10, math.random(4, 8) / 10)
        spark.Color = Color3.fromRGB(255, math.random(120, 220), math.random(20, 80))
        spark.Material = Enum.Material.Neon
        spark.Anchored = false
        spark.CanCollide = false
        spark.Position = position
        spark.AssemblyLinearVelocity = Vector3.new(math.random(-35, 35), math.random(-35, 35), math.random(-15, 15))
        spark.Parent = folder
        Debris:AddItem(spark, 0.7)
    end

    for _ = 1, 6 do
        local debris = Instance.new("Part")
        debris.Size = Vector3.new(math.random(6, 12) / 10, math.random(6, 12) / 10, math.random(6, 12) / 10)
        debris.Color = Color3.fromRGB(math.random(40, 80), math.random(35, 60), math.random(25, 45))
        debris.Material = Enum.Material.Concrete
        debris.Anchored = false
        debris.CanCollide = false
        debris.Position = position
        debris.AssemblyLinearVelocity = Vector3.new(math.random(-20, 20), math.random(15, 40), math.random(-8, 8))
        debris.Parent = folder
        Debris:AddItem(debris, 1.0)
    end

    local light = Instance.new("PointLight")
    light.Brightness = 6
    light.Range = maxSize * 3
    light.Color = Color3.fromRGB(255, 160, 40)
    light.Parent = core

    -- Shockwave ring
    local ring = Instance.new("Part")
    ring.Shape = Enum.PartType.Cylinder
    ring.Size = Vector3.new(0.4, 2, 2)
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 220, 120)
    ring.Transparency = 0.2
    ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder
    local rGrow = 0
    local rConn
    rConn = RunService.Heartbeat:Connect(function(dt)
        rGrow += dt
        if ring and ring.Parent then
            local s = 2 + rGrow * maxSize * 3
            ring.Size = Vector3.new(0.4, s, s)
            ring.Transparency = math.min(1, 0.2 + rGrow * 3)
        end
        if rGrow > 0.35 then
            rConn:Disconnect()
            if ring and ring.Parent then ring:Destroy() end
        end
    end)

    -- Broadcast shake
    local remotes = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER)
    if remotes then
        remotes[Constants.EFFECT_REMOTE]:FireAllClients("Shake", position, math.min(1.2, (size or 18) / 22))
    end
end

function EffectService.SpawnMuzzleFlash(position)
    local folder = effectsFolder()
    local flash = Instance.new("Part")
    flash.Shape = Enum.PartType.Ball
    flash.Size = Vector3.new(1.6, 1.6, 1.6)
    flash.Color = Color3.fromRGB(255, 255, 180)
    flash.Material = Enum.Material.Neon
    flash.Anchored = true
    flash.CanCollide = false
    flash.Position = position
    flash.Parent = folder
    Debris:AddItem(flash, 0.04)

    for _ = 1, 3 do
        local spark = Instance.new("Part")
        spark.Shape = Enum.PartType.Ball
        spark.Size = Vector3.new(0.3, 0.3, 0.3)
        spark.Color = Color3.fromRGB(255, 240, 120)
        spark.Material = Enum.Material.Neon
        spark.Anchored = false
        spark.CanCollide = false
        spark.Position = position
        spark.AssemblyLinearVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-5, 5))
        spark.Parent = folder
        Debris:AddItem(spark, 0.12)
    end
end

return EffectService
