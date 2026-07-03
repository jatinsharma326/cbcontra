local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)
local EnemyConfigs = require(ReplicatedStorage.Shared.EnemyConfigs)

local EnemyService = {}
local ProjectileService
local PlayerService
local EffectService
local AudioService
local enemies = {}
local activeBoss = nil

local function fireBossHud(boss, maxHp)
    local remotes = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER)
    if not remotes then return end
    if not boss then
        remotes[Constants.GAME_REMOTE]:FireAllClients("Boss", nil, 0)
        return
    end
    local data = enemies[boss]
    if data then
        remotes[Constants.GAME_REMOTE]:FireAllClients("Boss", data.Config.Name, data.Health / maxHp)
    end
end

local function getFolder()
    return Workspace:WaitForChild(Constants.RUNTIME_FOLDER):WaitForChild(Constants.ENEMIES_FOLDER)
end

local function nearestPlayer(position)
    local bestPlayer
    local bestDistance = math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local distance = math.abs(root.Position.X - position.X) + math.abs(root.Position.Y - position.Y) * 0.35
            if distance < bestDistance then
                bestDistance = distance
                bestPlayer = player
            end
        end
    end
    return bestPlayer, bestDistance
end

local function moveEnemy(model, x, y, faceX)
    model:PivotTo(CFrame.new(x, y, Constants.PLANE_Z) * CFrame.Angles(0, faceX > 0 and math.rad(90) or math.rad(-90), 0))
end

function EnemyService.Init(projectileService, playerService, effectService, audioService)
    ProjectileService = projectileService
    PlayerService = playerService
    EffectService = effectService
    AudioService = audioService

    RunService.Heartbeat:Connect(function(dt)
        for model, data in pairs(enemies) do
            local root = model.PrimaryPart
            if not root or not model.Parent then
                enemies[model] = nil
                continue
            end

            local player, distance = nearestPlayer(root.Position)
            local targetRoot = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if not targetRoot then
                continue
            end

            local directionX = targetRoot.Position.X > root.Position.X and 1 or -1

            if data.Config.IsBoss then
                -- Boss AI: multi-phase, mixed attacks
                local now = os.clock()
                local hpFrac = data.Health / data.MaxHealth
                local phase = hpFrac > 0.66 and 1 or hpFrac > 0.33 and 2 or 3
                data.Phase = phase

                -- Movement: pace around player, hover slightly
                local desiredDist = 30
                local bob = math.sin(now * 1.4 + data.SpawnOffset) * 0.9
                local nextY = math.max(10, root.Position.Y + (bob - (root.Position.Y - (14 + bob))) * dt * 1.2)
                local step = data.Config.Speed * (1 + (phase - 1) * 0.35)
                local nextX
                if distance > desiredDist + 6 then
                    nextX = root.Position.X + directionX * step * dt
                elseif distance < desiredDist - 6 then
                    nextX = root.Position.X - directionX * step * dt
                else
                    nextX = root.Position.X + math.sin(now * 0.8) * step * dt * 0.5
                end
                moveEnemy(model, nextX, nextY, directionX)

                -- Attack pattern based on phase
                local cooldown = data.Config.FireCooldown / (1 + (phase - 1) * 0.4)
                if now - data.LastFire > cooldown then
                    data.LastFire = now
                    local pattern = data.AttackCounter % (phase + 2)
                    data.AttackCounter += 1
                    if pattern == 0 then
                        -- Aimed shot
                        ProjectileService.EnemyFire(model, targetRoot.Position, data.Config.Damage)
                    elseif pattern == 1 then
                        -- Spread burst (3 shots)
                        for i = -1, 1 do
                            local offset = Vector3.new(0, i * 6, 0)
                            ProjectileService.EnemyFire(model, targetRoot.Position + offset, data.Config.Damage * 0.7)
                        end
                    elseif pattern == 2 and phase >= 2 then
                        -- Rocket volley
                        for i = 1, 4 do
                            task.delay(i * 0.12, function()
                                if model.Parent and enemies[model] then
                                    ProjectileService.EnemyFire(model, targetRoot.Position + Vector3.new(math.random(-8,8), math.random(-4,4), 0), data.Config.Damage * 0.8)
                                end
                            end)
                        end
                    elseif phase >= 3 then
                        -- Rage: minion summon
                        if not data.LastSummon or now - data.LastSummon > 6 then
                            data.LastSummon = now
                            for i = 1, 2 do
                                EnemyService.Spawn("Drone", Vector3.new(root.Position.X - directionX * 10, root.Position.Y + 6 + i * 2, Constants.PLANE_Z))
                            end
                        end
                        ProjectileService.EnemyFire(model, targetRoot.Position, data.Config.Damage)
                    end
                end

                if distance < 8 then
                    PlayerService.Damage(player, data.Config.Damage)
                end

                fireBossHud(model, data.MaxHealth)

            elseif data.Config.RunsAtPlayer then
                local bob = data.Config.Flying and math.sin(os.clock() * 3 + data.SpawnOffset) * 0.12 or 0
                local nextY = data.Config.Flying and root.Position.Y + bob or root.Position.Y
                local nextX = root.Position.X + directionX * data.Config.Speed * dt
                if distance > 4 then
                    moveEnemy(model, nextX, nextY, directionX)
                end
                if distance < 4.5 then
                    PlayerService.Damage(player, data.Config.Damage)
                end
            else
                local bob = data.Config.Flying and math.sin(os.clock() * 3 + data.SpawnOffset) * 0.12 or 0
                local nextY = data.Config.Flying and root.Position.Y + bob or root.Position.Y
                local nextX = root.Position.X + directionX * data.Config.Speed * dt
                if distance > 24 then
                    moveEnemy(model, nextX, nextY, directionX)
                elseif distance < 11 then
                    moveEnemy(model, root.Position.X - directionX * data.Config.Speed * dt, nextY, directionX)
                else
                    moveEnemy(model, root.Position.X, nextY, directionX)
                end

                if data.Config.FireCooldown > 0 and os.clock() - data.LastFire > data.Config.FireCooldown then
                    data.LastFire = os.clock()
                    ProjectileService.EnemyFire(model, targetRoot.Position, data.Config.Damage)
                end

                if distance < 4.5 then
                    PlayerService.Damage(player, data.Config.Damage)
                end
            end
        end
    end)
end

function EnemyService.Spawn(enemyType, position)
    local config = EnemyConfigs[enemyType]
    if not config then
        warn("Unknown enemy type", enemyType)
        return nil
    end

    local model = Instance.new("Model")
    model.Name = config.Name

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Anchored = true
    body.CanCollide = false
    body.Size = config.Size
    body.Position = Vector3.new(position.X, position.Y, Constants.PLANE_Z)
    body.Color = config.Color
    body.Material = Enum.Material.Neon
    body.Parent = model
    model.PrimaryPart = body

    if config.IsBoss then
        -- Boss visuals: massive body, glowing core, twin cannons, spikes
        body.Color = config.Color
        body.Material = Enum.Material.Metal

        local core = Instance.new("Part")
        core.Name = "Core"
        core.Shape = Enum.PartType.Ball
        core.Anchored = true
        core.CanCollide = false
        core.Size = Vector3.new(4, 4, 4)
        core.Position = body.Position + Vector3.new(0, 2, 0.5)
        core.Color = Color3.fromRGB(255, 40, 40)
        core.Material = Enum.Material.Neon
        core.Parent = model

        local coreLight = Instance.new("PointLight")
        coreLight.Color = Color3.fromRGB(255, 60, 60)
        coreLight.Brightness = 4
        coreLight.Range = 40
        coreLight.Parent = core

        for i = -1, 1, 2 do
            local cannon = Instance.new("Part")
            cannon.Name = "Cannon"
            cannon.Anchored = true
            cannon.CanCollide = false
            cannon.Size = Vector3.new(6, 1.4, 1.4)
            cannon.Position = body.Position + Vector3.new(config.Size.X * 0.45, i * 4, 0)
            cannon.Color = Color3.fromRGB(20, 20, 25)
            cannon.Material = Enum.Material.Metal
            cannon.Parent = model
        end

        for i = -1, 1, 1 do
            local spike = Instance.new("Part")
            spike.Anchored = true
            spike.CanCollide = false
            spike.Size = Vector3.new(1.4, 3, 1.4)
            spike.Position = body.Position + Vector3.new(i * 3, config.Size.Y * 0.55, 0)
            spike.Color = Color3.fromRGB(200, 30, 30)
            spike.Material = Enum.Material.Neon
            spike.Parent = model
        end

        local eye = Instance.new("Part")
        eye.Name = "BossEye"
        eye.Anchored = true
        eye.CanCollide = false
        eye.Size = Vector3.new(1.2, 1.4, config.Size.Z + 0.2)
        eye.Position = body.Position + Vector3.new(config.Size.X * 0.4, config.Size.Y * 0.3, 0)
        eye.Color = Color3.fromRGB(255, 240, 100)
        eye.Material = Enum.Material.Neon
        eye.Parent = model

    elseif not config.Flying and enemyType ~= "Tank" then
        local head = Instance.new("Part")
        head.Name = "Head"
        head.Anchored = true
        head.CanCollide = false
        head.Size = Vector3.new(config.Size.X * 0.6, config.Size.X * 0.5, config.Size.Z * 0.9)
        head.Position = body.Position + Vector3.new(config.Size.X * 0.1, config.Size.Y * 0.38, 0)
        head.Color = Color3.fromRGB(210, 170, 120)
        head.Material = Enum.Material.SmoothPlastic
        head.Parent = model

        local barrel = Instance.new("Part")
        barrel.Name = "Blaster"
        barrel.Anchored = true
        barrel.CanCollide = false
        barrel.Size = Vector3.new(config.Size.X * 0.7, 0.4, 0.4)
        barrel.Position = body.Position + Vector3.new(config.Size.X * 0.55, config.Size.Y * 0.05, 0)
        barrel.Color = Color3.fromRGB(28, 28, 24)
        barrel.Material = Enum.Material.Metal
        barrel.Parent = model
    elseif config.Flying then
        local wing1 = Instance.new("Part")
        wing1.Name = "Wing1"
        wing1.Anchored = true
        wing1.CanCollide = false
        wing1.Size = Vector3.new(config.Size.X * 0.8, 0.3, config.Size.Z * 1.4)
        wing1.Position = body.Position + Vector3.new(0, config.Size.Y * 0.15, 0)
        wing1.Color = Color3.fromRGB(80, 180, 60)
        wing1.Material = Enum.Material.Neon
        wing1.Parent = model

        local wing2 = Instance.new("Part")
        wing2.Name = "Wing2"
        wing2.Anchored = true
        wing2.CanCollide = false
        wing2.Size = Vector3.new(config.Size.X * 0.8, 0.3, config.Size.Z * 1.4)
        wing2.Position = body.Position + Vector3.new(0, -config.Size.Y * 0.15, 0)
        wing2.Color = Color3.fromRGB(80, 180, 60)
        wing2.Material = Enum.Material.Neon
        wing2.Parent = model
    end

    if not config.IsBoss then
        local eye = Instance.new("Part")
        eye.Name = "Eye"
        eye.Anchored = true
        eye.CanCollide = false
        eye.Size = Vector3.new(0.5, 0.8, config.Size.Z + 0.1)
        eye.Position = body.Position + Vector3.new(config.Size.X * 0.42, config.Size.Y * 0.25, 0)
        eye.Color = Color3.fromRGB(255, 35, 25)
        eye.Material = Enum.Material.Neon
        eye.Parent = model
    end

    model:SetAttribute("Health", config.Health)
    model:SetAttribute("EnemyType", enemyType)
    model.Parent = getFolder()

    enemies[model] = {
        Health = config.Health,
        MaxHealth = config.Health,
        Config = config,
        LastFire = os.clock() + math.random(),
        SpawnOffset = math.random() * 20,
        AttackCounter = 0,
        Phase = 1,
    }
    if config.IsBoss then
        activeBoss = model
        if AudioService then
            AudioService.PlayGlobal("BossRoar", 0.8)
        end
        fireBossHud(model, config.Health)
    end
    return model
end

function EnemyService.FindHitEnemy(fromPosition, toPosition)
    local bestEnemy
    local bestDistance = math.huge
    for model in pairs(enemies) do
        local root = model.PrimaryPart
        if root then
            local segment = toPosition - fromPosition
            local length = segment.Magnitude
            local projection = 0
            if length > 0 then
                projection = math.clamp((root.Position - fromPosition):Dot(segment.Unit), 0, length)
            end
            local closest = fromPosition + segment.Unit * projection
            local radius = math.max(root.Size.X, root.Size.Y) * 0.55
            local distance = (root.Position - closest).Magnitude
            if distance <= radius and projection < bestDistance then
                bestEnemy = model
                bestDistance = projection
            end
        end
    end
    return bestEnemy
end

function EnemyService.Damage(model, amount, player)
    local data = enemies[model]
    if not data then
        return
    end
    data.Health -= amount
    model:SetAttribute("Health", data.Health)

    local root = model.PrimaryPart
    if root and EffectService then
        EffectService.SpawnHit(root.Position, data.Config.Color)
    end

    if data.Config.IsBoss then
        fireBossHud(model, data.MaxHealth)
    end

    if data.Health <= 0 then
        enemies[model] = nil
        if data.Config.IsBoss then
            activeBoss = nil
            fireBossHud(nil, 1)
            -- massive multi-explosion
            if root and EffectService then
                for i = 0, 6 do
                    task.delay(i * 0.15, function()
                        if root and root.Parent then
                            EffectService.SpawnExplosion(root.Position + Vector3.new(math.random(-6,6), math.random(-4,4), 0), 22)
                        end
                    end)
                end
            end
            if AudioService then
                AudioService.PlayGlobal("Win", 0.9)
            end
        end
        if player then
            PlayerService.AddScore(player, data.Config.Score)
        end
        if root and EffectService then
            EffectService.SpawnExplosion(root.Position, math.max(root.Size.X, root.Size.Y) * 1.5)
        end
        if root and AudioService then
            AudioService.PlayAt(root.Position, "Explosion", 0.35)
        end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Anchored = false
                part.CanCollide = false
                part.AssemblyLinearVelocity = Vector3.new(math.random(-12, 12), math.random(18, 35), 0)
            end
        end
        Debris:AddItem(model, 1.2)
    end
end

function EnemyService.Count()
    local count = 0
    for _ in pairs(enemies) do
        count += 1
    end
    return count
end

function EnemyService.ClearAll()
    for model in pairs(enemies) do
        if model and model.Parent then
            model:Destroy()
        end
    end
    table.clear(enemies)
    activeBoss = nil
    fireBossHud(nil, 1)
end

function EnemyService.HasBoss()
    return activeBoss ~= nil
end

function EnemyService.BossDefeated()
    return activeBoss == nil
end

function EnemyService.GetAll()
    return enemies
end

return EnemyService
