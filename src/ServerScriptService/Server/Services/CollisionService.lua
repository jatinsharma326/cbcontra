local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local CollisionService = {}

local function ensureGroup(name)
    pcall(function()
        PhysicsService:RegisterCollisionGroup(name)
    end)
end

function CollisionService.Init()
    for _, groupName in pairs(Constants.COLLISION_GROUPS) do
        ensureGroup(groupName)
    end

    local groups = Constants.COLLISION_GROUPS
    PhysicsService:CollisionGroupSetCollidable(groups.PlayerProjectile, groups.Player, false)
    PhysicsService:CollisionGroupSetCollidable(groups.EnemyProjectile, groups.Enemy, false)
    PhysicsService:CollisionGroupSetCollidable(groups.Effect, groups.Player, false)
    PhysicsService:CollisionGroupSetCollidable(groups.Effect, groups.Enemy, false)
    PhysicsService:CollisionGroupSetCollidable(groups.Trigger, groups.Player, false)
    PhysicsService:CollisionGroupSetCollidable(groups.PowerUp, groups.Player, false)
    PhysicsService:CollisionGroupSetCollidable(groups.PowerUp, groups.Enemy, false)
    PhysicsService:CollisionGroupSetCollidable(groups.PowerUp, groups.Level, false)
end

function CollisionService.SetGroup(instance, groupName)
    if instance:IsA("BasePart") then
        instance.CollisionGroup = groupName
    end
    for _, descendant in ipairs(instance:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.CollisionGroup = groupName
        end
    end
end

return CollisionService
