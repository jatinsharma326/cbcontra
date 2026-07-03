local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local WaveConfigs = require(ReplicatedStorage.Shared.WaveConfigs)

local WaveService = {}
local EnemyService
local PowerUpService
local completed = {}
local activeWave

local function fireWaveState(name, status)
    local remotes = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER)
    if remotes then
        remotes[Constants.GAME_REMOTE]:FireAllClients("Wave", name, status)
    end
end

local function fireObjective(text)
    local remotes = ReplicatedStorage:FindFirstChild(Constants.REMOTES_FOLDER)
    if remotes then
        remotes[Constants.OBJECTIVE_REMOTE]:FireAllClients(text)
    end
end

local function spawnWave(wave)
    activeWave = wave.Name
    fireWaveState(wave.Name, "Incoming")
    if wave.IsBoss then
        fireObjective("DEFEAT THE WARLORD")
    end

    task.spawn(function()
        for _, spawn in ipairs(wave.Spawns) do
            for _ = 1, spawn.Count do
                EnemyService.Spawn(spawn.EnemyType, Vector3.new(spawn.X, spawn.Y, Constants.PLANE_Z))
                task.wait(spawn.Delay)
            end
        end

        while EnemyService.Count() > 0 do
            task.wait(0.4)
        end

        completed[wave.Name] = true
        fireWaveState(wave.Name, "Cleared")
        if wave.IsBoss then
            fireObjective("REACH CITY HALL")
        end

        -- Drop 1-2 random powerups on clear
        if PowerUpService and not wave.IsBoss then
            local types = { "HealthPack", "Spread", "Laser", "Grenade", "Rocket", "Shield", "RapidFire" }
            local x = wave.Spawns[1] and wave.Spawns[1].X or wave.TriggerX + 40
            local chosen = types[math.random(1, #types)]
            PowerUpService.Spawn(chosen, Vector3.new(x, 12, Constants.PLANE_Z))
            if math.random() < 0.5 then
                local second = types[math.random(1, #types)]
                PowerUpService.Spawn(second, Vector3.new(x + 12, 12, Constants.PLANE_Z))
            end
        end

        activeWave = nil
    end)
end

function WaveService.Init(enemyService, powerUpService)
    EnemyService = enemyService
    PowerUpService = powerUpService

    RunService.Heartbeat:Connect(function()
        if activeWave then
            return
        end
        local maxX = -math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                maxX = math.max(maxX, root.Position.X)
            end
        end
        for _, wave in ipairs(WaveConfigs) do
            if not completed[wave.Name] and maxX >= wave.TriggerX then
                spawnWave(wave)
                break
            end
        end
    end)
end

function WaveService.Reset()
    table.clear(completed)
    activeWave = nil
end

function WaveService.IsDone()
    for _, wave in ipairs(WaveConfigs) do
        if not completed[wave.Name] then
            return false
        end
    end
    return true
end

return WaveService
