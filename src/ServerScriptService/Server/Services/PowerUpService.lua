local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local PowerUpConfigs = require(ReplicatedStorage.Shared.PowerUpConfigs)

local PowerUpService = {}
local AudioService
local spawned = {}

local function powerUpsFolder()
    return Workspace:WaitForChild(Constants.RUNTIME_FOLDER):WaitForChild(Constants.POWERUPS_FOLDER)
end

function PowerUpService.Spawn(powerUpType, position)
    local config = PowerUpConfigs[powerUpType]
    if not config then
        return nil
    end

    local model = Instance.new("Model")
    model.Name = config.DisplayName

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Shape = Enum.PartType.Ball
    body.Anchored = true
    body.CanCollide = false
    body.CanTouch = true
    body.CanQuery = true
    body.Size = config.Size
    body.Position = position
    body.Color = config.Color
    body.Material = Enum.Material.Neon
    body.Parent = model
    model.PrimaryPart = body

    local ring = Instance.new("Part")
    ring.Name = "Ring"
    ring.Anchored = true
    ring.CanCollide = false
    ring.Size = Vector3.new(config.Size.X * 1.4, 0.2, config.Size.Z * 1.4)
    ring.Position = position
    ring.Color = config.Color
    ring.Material = Enum.Material.Neon
    ring.Parent = model

    body:SetAttribute("PowerUpType", powerUpType)
    model.Parent = powerUpsFolder()

    local start = os.clock()
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not model or not model.Parent then
            connection:Disconnect()
            return
        end
        local t = os.clock() - start
        body.Position = position + Vector3.new(0, math.sin(t * 3) * 0.6, 0)
        ring.Position = body.Position - Vector3.new(0, config.Size.Y * 0.45, 0)
        ring.CFrame = CFrame.new(ring.Position) * CFrame.Angles(0, t * 2, 0)
        if t >= config.Duration then
            connection:Disconnect()
            if model and model.Parent then
                model:Destroy()
            end
        end
    end)

    spawned[model] = true
    return model
end

function PowerUpService.Init(playerService, audioService)
    AudioService = audioService
    local folder = powerUpsFolder()

    folder.ChildAdded:Connect(function(child)
        if not child:IsA("Model") then
            return
        end
        task.wait(0.1)
        local body = child:FindFirstChild("Body")
        if not body then
            return
        end

        body.Touched:Connect(function(hit)
            local character = hit:FindFirstAncestorOfClass("Model")
            local player = character and Players:GetPlayerFromCharacter(character)
            if not player then
                return
            end

            local powerUpType = body:GetAttribute("PowerUpType")
            local config = PowerUpConfigs[powerUpType]
            if not config or not spawned[child] then
                return
            end
            spawned[child] = nil

            if config.Heal then
                playerService.Heal(player, config.Heal)
            elseif config.Shield then
                playerService.AddShield(player, config.Shield)
            elseif config.RapidFire then
                playerService.GrantRapidFire(player, config.RapidFire)
            elseif config.Weapon then
                playerService.SetWeapon(player, config.Weapon)
            end

            AudioService.PlayAt(body.Position, "Pickup", 0.5)
            child:Destroy()
        end)
    end)
end

return PowerUpService
