local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)

local PlayerService = {}
local states = {}

local function ensureRemotes()
    local folder = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER) or Instance.new("Folder")
    folder.Name = Constants.REMOTES_FOLDER
    folder.Parent = ReplicatedStorage

    for _, name in ipairs({ Constants.FIRE_REMOTE, Constants.EFFECT_REMOTE, Constants.STATE_REMOTE, Constants.GAME_REMOTE, Constants.OBJECTIVE_REMOTE, Constants.LEADERBOARD_REMOTE }) do
        local remote = folder:FindFirstChild(name) or Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = folder
    end
end

local function publish(player)
    local remotes = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER)
    if not remotes then
        return
    end
    local state = states[player]
    if state then
        remotes[Constants.STATE_REMOTE]:FireClient(player, state.Health, state.Lives, state.Score, state.Weapon, state.IsGameOver, state.Shield or 0, state.RapidFire and math.max(0, state.RapidFireEnd - os.clock()) or 0)
    end
end

local function defaultState()
    return {
        Health = Constants.PLAYER_MAX_HEALTH,
        Lives = Constants.PLAYER_LIVES,
        Score = 0,
        Weapon = "Rifle",
        LastDamage = 0,
        IsGameOver = false,
        Shield = 0,
        RapidFire = false,
        RapidFireEnd = 0,
    }
end

local function configureCharacter(player, character)
    local humanoid = character:WaitForChild("Humanoid", 8)
    local root = character:WaitForChild("HumanoidRootPart", 8)
    if not humanoid or not root then
        return
    end

    humanoid.WalkSpeed = Constants.PLAYER_WALKSPEED
    humanoid.JumpPower = Constants.PLAYER_JUMP_POWER
    humanoid.MaxHealth = Constants.PLAYER_MAX_HEALTH
    humanoid.Health = Constants.PLAYER_MAX_HEALTH
    humanoid.AutoRotate = false
    root.CFrame = CFrame.new(0, 8, Constants.PLANE_Z)

    local state = states[player]
    if not state then
        states[player] = defaultState()
    else
        state.Health = Constants.PLAYER_MAX_HEALTH
        state.IsGameOver = false
    end
    publish(player)
end

function PlayerService.Init()
    ensureRemotes()

    local function onPlayer(player)
        if not states[player] then
            states[player] = defaultState()
        end
        player.CharacterAdded:Connect(function(character)
            configureCharacter(player, character)
        end)
        if player.Character then
            configureCharacter(player, player.Character)
        end
    end

    Players.PlayerAdded:Connect(onPlayer)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayer(player)
    end

    Players.PlayerRemoving:Connect(function(player)
        states[player] = nil
    end)

    RunService.Heartbeat:Connect(function()
        for player in pairs(states) do
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root then continue end

            local position = root.Position
            local clampedX = math.clamp(position.X, Constants.LEVEL_MIN_X, Constants.LEVEL_MAX_X)
            if math.abs(position.Z - Constants.PLANE_Z) > 0.4 or clampedX ~= position.X then
                local vel = root.AssemblyLinearVelocity
                root.CFrame = CFrame.new(clampedX, position.Y, Constants.PLANE_Z) * (root.CFrame - root.CFrame.Position)
                root.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y, 0)
            end

            if position.Y < Constants.KILL_Y then
                PlayerService.Damage(player, 999)
            end

            local overlap = OverlapParams.new()
            overlap.FilterType = Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances = { character }

            local parts = Workspace:GetPartsInPart(root, overlap)
            for _, part in ipairs(parts) do
                if part:IsA("BasePart") and part:GetAttribute("Damage") then
                    PlayerService.Damage(player, part:GetAttribute("Damage"))
                end
            end
        end
    end)
end

function PlayerService.GetState(player)
    return states[player]
end

function PlayerService.SetWeapon(player, weaponName)
    local state = states[player]
    if not state then
        return
    end
    state.Weapon = weaponName
    publish(player)
end

function PlayerService.AddScore(player, amount)
    local state = states[player]
    if not state or state.IsGameOver then
        return
    end
    state.Score += amount
    publish(player)
end

function PlayerService.Damage(player, amount)
    local state = states[player]
    if not state or state.IsGameOver then
        return
    end

    local now = os.clock()
    if now - state.LastDamage < Constants.PLAYER_INVULNERABLE_TIME then
        return
    end
    state.LastDamage = now
    if state.Shield and state.Shield > 0 then
        local absorbed = math.min(state.Shield, amount)
        state.Shield -= absorbed
        amount -= absorbed
    end
    state.Health -= amount

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Health = math.max(1, state.Health)
    end

    if state.Health <= 0 then
        state.Lives -= 1
        state.Health = Constants.PLAYER_MAX_HEALTH
        if humanoid then
            humanoid.Health = Constants.PLAYER_MAX_HEALTH
        end
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(math.max(0, root.Position.X - 25), 8, Constants.PLANE_Z)
        end
        if state.Lives <= 0 then
            state.IsGameOver = true
            state.Lives = 0
        end
    end

    publish(player)
end

function PlayerService.Heal(player, amount)
    local state = states[player]
    if not state or state.IsGameOver then
        return
    end
    state.Health = math.min(Constants.PLAYER_MAX_HEALTH, state.Health + amount)
    publish(player)
end

function PlayerService.AddShield(player, amount)
    local state = states[player]
    if not state or state.IsGameOver then
        return
    end
    state.Shield = math.min(Constants.PLAYER_MAX_SHIELD, (state.Shield or 0) + amount)
    publish(player)
end

function PlayerService.GrantRapidFire(player, duration)
    local state = states[player]
    if not state or state.IsGameOver then
        return
    end
    state.RapidFire = true
    state.RapidFireEnd = os.clock() + duration
    publish(player)
end

function PlayerService.IsRapidFire(player)
    local state = states[player]
    if not state then return false end
    if state.RapidFire and os.clock() < state.RapidFireEnd then
        return true
    end
    if state.RapidFire and os.clock() >= state.RapidFireEnd then
        state.RapidFire = false
        publish(player)
    end
    return false
end

function PlayerService.Publish(player)
    publish(player)
end

function PlayerService.GetAllScores()
    local list = {}
    for player, state in pairs(states) do
        table.insert(list, { Player = player, Score = state.Score, Lives = state.Lives })
    end
    table.sort(list, function(a, b)
        return a.Score > b.Score
    end)
    return list
end

return PlayerService
