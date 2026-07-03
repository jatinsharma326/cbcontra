local Constants = {}

Constants.GAME_NAME = "Neon Runner: City Sprint"
Constants.PLANE_Z = 0
Constants.LEVEL_MIN_X = -30
Constants.LEVEL_MAX_X = 720
Constants.KILL_Y = -45
Constants.TIME_LIMIT = 300
Constants.GOAL_X = 680

Constants.PLAYER_WALKSPEED = 30
Constants.PLAYER_JUMP_POWER = 70
Constants.PLAYER_MAX_HEALTH = 100
Constants.PLAYER_LIVES = 4
Constants.PLAYER_INVULNERABLE_TIME = 0.9
Constants.PLAYER_GRAVITY = 185
Constants.PLAYER_MAX_SHIELD = 100

Constants.CAMERA_DISTANCE = 74
Constants.CAMERA_HEIGHT = 10
Constants.CAMERA_FOV = 43
Constants.CAMERA_LOOK_AHEAD = 24
Constants.CAMERA_SHAKE_RECOIL = 0.14
Constants.CAMERA_SHAKE_DAMAGE = 0.5

Constants.REMOTES_FOLDER = "CommandoRemotes"
Constants.FIRE_REMOTE = "FireWeapon"
Constants.EFFECT_REMOTE = "SpawnEffect"
Constants.STATE_REMOTE = "PlayerState"
Constants.GAME_REMOTE = "GameState"
Constants.OBJECTIVE_REMOTE = "ObjectiveState"
Constants.LEADERBOARD_REMOTE = "Leaderboard"

Constants.RUNTIME_FOLDER = "Runtime"
Constants.ENEMIES_FOLDER = "Enemies"
Constants.PROJECTILES_FOLDER = "Projectiles"
Constants.EFFECTS_FOLDER = "Effects"
Constants.POWERUPS_FOLDER = "PowerUps"
Constants.TRIGGERS_FOLDER = "Triggers"

Constants.COLLISION_GROUPS = {
    Player = "Player",
    Enemy = "Enemy",
    PlayerProjectile = "PlayerProjectile",
    EnemyProjectile = "EnemyProjectile",
    Level = "Level",
    Trigger = "Trigger",
    Effect = "Effect",
    PowerUp = "PowerUp",
}

Constants.SOUND_IDS = {
    Shot = "rbxassetid://9032678251",
    ShotSpread = "rbxassetid://9032678104",
    EnemyShot = "rbxassetid://9114623850",
    Explosion = "rbxassetid://5801257795",
    Hit = "rbxassetid://6144040325",
    Jump = "rbxassetid://6806520210",
    Pickup = "rbxassetid://9114851530",
    Wave = "rbxassetid://9114852090",
    Win = "rbxassetid://9114852522",
    Damage = "rbxassetid://5801259909",
    BossRoar = "rbxassetid://5801257793",
    Shield = "rbxassetid://9114851530",
}

return Constants
