local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)
local WeaponConfigs = require(ReplicatedStorage.Shared.WeaponConfigs)

local ProjectileService = {}
local EnemyService
local PlayerService
local EffectService
local AudioService
local active = {}
local lastFire = {}

local function runtimeFolder(name)
    return Workspace:WaitForChild(Constants.RUNTIME_FOLDER):WaitForChild(name)
end

local function makeVisual(config, origin, ownerType)
    local p = Instance.new("Part")
    p.Name = ownerType .. "Shot"
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.Material = Enum.Material.Neon
    p.Color = config.Color
    p.Size = config.Size
    p.CFrame = CFrame.new(origin)
    p.Parent = runtimeFolder(Constants.PROJECTILES_FOLDER)
    Debris:AddItem(p, 2)
    return p
end

local function rotateVector(vector, degrees)
    local radians = math.rad(degrees)
    local cos = math.cos(radians)
    local sin = math.sin(radians)
    return Vector3.new(vector.X * cos - vector.Y * sin, vector.X * sin + vector.Y * cos, 0).Unit
end

local function spawnProjectile(origin, direction, config, owner, ownerType)
    local visual = makeVisual(config, origin, ownerType)
    table.insert(active, {
        Position = origin,
        Direction = direction.Unit,
        Velocity = direction.Unit * config.Speed,
        Travelled = 0,
        Config = config,
        Owner = owner,
        OwnerType = ownerType,
        Visual = visual,
        SpawnTime = os.clock(),
    })
end

local function explode(position, radius, damage, owner)
    if EffectService then
        EffectService.SpawnExplosion(position, radius * 1.4)
    end
    if AudioService then
        AudioService.PlayAt(position, "Explosion", 0.5)
    end
    -- Damage enemies in radius
    if EnemyService and EnemyService.GetAll then
        for model in pairs(EnemyService.GetAll()) do
            local root = model.PrimaryPart
            if root then
                local d = (root.Position - position).Magnitude
                if d <= radius then
                    local falloff = 1 - (d / radius) * 0.5
                    EnemyService.Damage(model, damage * falloff, owner)
                end
            end
        end
    end
end

function ProjectileService.Init(enemyService, playerService, effectService, audioService)
    EnemyService = enemyService
    PlayerService = playerService
    EffectService = effectService
    AudioService = audioService

    local remotes = ReplicatedStorage:WaitForChild(Constants.REMOTES_FOLDER)
    remotes[Constants.FIRE_REMOTE].OnServerEvent:Connect(function(player, aimY, aimX)
        local state = PlayerService.GetState(player)
        local config = state and WeaponConfigs[state.Weapon or "Rifle"]
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not config or not root or state.IsGameOver then
            return
        end

        local now = os.clock()
        local fireRate = config.FireRate
        if PlayerService.IsRapidFire and PlayerService.IsRapidFire(player) then
            fireRate = fireRate * 0.45
        end
        if lastFire[player] and now - lastFire[player] < fireRate then
            return
        end
        lastFire[player] = now

        local horizontal = tonumber(aimX) or 1
        horizontal = horizontal < 0 and -1 or 1
        local baseDirection = Vector3.new(horizontal, math.clamp(tonumber(aimY) or 0, -0.85, 0.85), 0).Unit
        local start = root.Position + Vector3.new(3.8 * horizontal, 1.25, 0)
        local count = config.Projectiles
        local spread = config.SpreadDegrees
        for i = 1, count do
            local offset = count == 1 and 0 or -spread / 2 + spread * ((i - 1) / (count - 1))
            spawnProjectile(start, rotateVector(baseDirection, offset), config, player, "Player")
        end

        if EffectService then
            EffectService.SpawnMuzzleFlash(start)
        end
        if AudioService then
            AudioService.PlayAt(start, config.SoundKey or "Shot", 0.35)
        end
    end)

    RunService.Heartbeat:Connect(function(dt)
        for i = #active, 1, -1 do
            local shot = active[i]
            local cfg = shot.Config

            -- Homing (player rockets seek nearest enemy)
            if cfg.Homing and shot.OwnerType == "Player" and EnemyService.GetAll then
                local best, bestDist = nil, cfg.HomingRange or 80
                for model in pairs(EnemyService.GetAll()) do
                    local root = model.PrimaryPart
                    if root then
                        local d = (root.Position - shot.Position).Magnitude
                        if d < bestDist then
                            best = root
                            bestDist = d
                        end
                    end
                end
                if best then
                    local desired = (best.Position - shot.Position).Unit
                    local turn = (cfg.HomingTurnRate or 3) * dt
                    local newDir = (shot.Velocity.Unit + desired * turn).Unit
                    shot.Velocity = newDir * cfg.Speed
                end
            end

            -- Gravity (grenades)
            if cfg.Gravity then
                shot.Velocity = shot.Velocity - Vector3.new(0, cfg.Gravity * dt, 0)
            end

            local step = shot.Velocity * dt
            local nextPosition = shot.Position + step
            local hit = false

            if shot.OwnerType == "Player" then
                local enemy = EnemyService.FindHitEnemy(shot.Position, nextPosition)
                if enemy then
                    if cfg.Explosive then
                        explode(nextPosition, cfg.BlastRadius or 10, cfg.BlastDamage or cfg.Damage, shot.Owner)
                    else
                        EnemyService.Damage(enemy, cfg.Damage, shot.Owner)
                    end
                    hit = true
                end
                -- Ground hit for grenades
                if not hit and cfg.Gravity and nextPosition.Y <= 1.5 then
                    if cfg.Explosive then
                        explode(Vector3.new(nextPosition.X, 2, nextPosition.Z), cfg.BlastRadius or 10, cfg.BlastDamage or cfg.Damage, shot.Owner)
                    end
                    hit = true
                end
            else
                for _, player in ipairs(Players:GetPlayers()) do
                    local character = player.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    if root and (root.Position - nextPosition).Magnitude < 4 then
                        PlayerService.Damage(player, cfg.Damage)
                        hit = true
                        break
                    end
                end
            end

            shot.Position = nextPosition
            shot.Travelled += step.Magnitude
            if shot.Visual then
                local dir = shot.Velocity.Magnitude > 0.1 and shot.Velocity.Unit or Vector3.new(1, 0, 0)
                shot.Visual.CFrame = CFrame.lookAt(nextPosition, nextPosition + dir) * CFrame.Angles(0, math.rad(90), 0)
            end

            local expired = shot.Travelled > cfg.Range or (os.clock() - shot.SpawnTime > 6)
            if hit or expired then
                if expired and not hit and cfg.Explosive and shot.OwnerType == "Player" then
                    explode(shot.Position, cfg.BlastRadius or 10, cfg.BlastDamage or cfg.Damage, shot.Owner)
                end
                if shot.Visual then
                    shot.Visual:Destroy()
                end
                table.remove(active, i)
            end
        end
    end)
end

function ProjectileService.EnemyFire(enemyModel, targetPosition, damage)
    local root = enemyModel.PrimaryPart
    if not root then
        return
    end
    local direction = (targetPosition - root.Position)
    if direction.Magnitude < 1 then
        return
    end
    local muzzleX = targetPosition.X > root.Position.X and 3 or -3
    spawnProjectile(root.Position + Vector3.new(muzzleX, 0.8, 0), direction.Unit, {
        Damage = damage,
        Speed = 145,
        Range = 230,
        Color = Color3.fromRGB(255, 55, 35),
        Size = Vector3.new(2.2, 0.34, 0.34),
    }, enemyModel, "Enemy")

    if AudioService then
        AudioService.PlayAt(root.Position, "EnemyShot", 0.3)
    end
end

function ProjectileService.ClearAll()
    for _, shot in ipairs(active) do
        if shot.Visual and shot.Visual.Parent then
            shot.Visual:Destroy()
        end
    end
    table.clear(active)
    table.clear(lastFire)
end

return ProjectileService
