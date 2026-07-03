local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Constants = require(ReplicatedStorage.Shared.Constants)

local GameLoopService = {}
local PlayerService
local EnemyService
local ProjectileService
local WaveService
local AudioService

local gameActive = true
local gameWon = false
local startTime = os.clock()
local remotes

local function fireGameState(event, value)
    if remotes then
        remotes[Constants.GAME_REMOTE]:FireAllClients(event, value)
    end
end

local function fireObjective(text)
    if remotes then
        remotes[Constants.OBJECTIVE_REMOTE]:FireAllClients(text)
    end
end

local function checkGoal()
    if gameWon then
        return
    end
    -- Win only after boss defeated AND all waves cleared AND at goal
    if not WaveService.IsDone() then
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local state = PlayerService.GetState(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and state and not state.IsGameOver then
            if root.Position.X >= Constants.GOAL_X - 6 then
                gameWon = true
                fireGameState("Win", true)
                fireObjective("MISSION COMPLETE")
                if AudioService then
                    AudioService.PlayGlobal("Win", 0.7)
                end
                break
            end
        end
    end
end

local function checkGameOver()
    if not gameActive or gameWon then
        return
    end

    local elapsed = os.clock() - startTime
    if elapsed >= Constants.TIME_LIMIT then
        gameActive = false
        fireGameState("Lose", "Time limit reached")
        fireObjective("MISSION FAILED")
        return
    end

    local allDead = true
    for _, player in ipairs(Players:GetPlayers()) do
        local state = PlayerService.GetState(player)
        if state and not state.IsGameOver then
            allDead = false
            break
        end
    end

    if allDead and #Players:GetPlayers() > 0 then
        gameActive = false
        fireGameState("Lose", "All sprinters down")
        fireObjective("MISSION FAILED")
    end
end

local function updateTimer()
    if not gameActive or gameWon then
        return
    end
    local remaining = math.max(0, Constants.TIME_LIMIT - (os.clock() - startTime))
    fireGameState("Timer", math.floor(remaining))
end

function GameLoopService.Init(playerService, enemyService, projectileService, waveService, audioService)
    PlayerService = playerService
    EnemyService = enemyService
    ProjectileService = projectileService
    WaveService = waveService
    AudioService = audioService
    remotes = ReplicatedStorage:WaitForChild(Constants.REMOTES_FOLDER)
    startTime = os.clock()
    gameActive = true
    gameWon = false

    fireObjective("REACH CITY HALL")

    RunService.Heartbeat:Connect(function()
        if not gameActive then
            return
        end
        checkGoal()
        checkGameOver()
        updateTimer()
    end)

    local triggers = Workspace:WaitForChild(Constants.RUNTIME_FOLDER):WaitForChild(Constants.TRIGGERS_FOLDER)
    triggers.ChildAdded:Connect(function(child)
        if child:IsA("BasePart") and child:GetAttribute("Type") == "Goal" then
            child.Touched:Connect(function(hit)
                local character = hit:FindFirstAncestorOfClass("Model")
                local player = character and Players:GetPlayerFromCharacter(character)
                if player then
                    checkGoal()
                end
            end)
        end
    end)
end

function GameLoopService.Reset()
    gameActive = true
    gameWon = false
    startTime = os.clock()
    WaveService.Reset()
    EnemyService.ClearAll()
    ProjectileService.ClearAll()
    fireGameState("Reset", true)
    fireObjective("REACH CITY HALL")
end

return GameLoopService
