return {
    {
        Name = "Downtown",
        TriggerX = 35,
        Spawns = {
            { EnemyType = "Runner", Count = 3, Delay = 0.7, X = 90, Y = 8 },
            { EnemyType = "Gunner", Count = 2, Delay = 1.0, X = 130, Y = 10 },
        },
    },
    {
        Name = "Park Avenue",
        TriggerX = 170,
        Spawns = {
            { EnemyType = "Drone", Count = 3, Delay = 0.8, X = 230, Y = 22 },
            { EnemyType = "Gunner", Count = 3, Delay = 0.9, X = 255, Y = 10 },
            { EnemyType = "Runner", Count = 2, Delay = 0.5, X = 265, Y = 8 },
        },
    },
    {
        Name = "Metro Bridge",
        TriggerX = 340,
        Spawns = {
            { EnemyType = "Tank", Count = 1, Delay = 1.2, X = 410, Y = 10 },
            { EnemyType = "Gunner", Count = 4, Delay = 0.8, X = 430, Y = 10 },
            { EnemyType = "Drone", Count = 2, Delay = 0.9, X = 460, Y = 24 },
        },
    },
    {
        Name = "Skyline Plaza",
        TriggerX = 510,
        Spawns = {
            { EnemyType = "Runner", Count = 4, Delay = 0.5, X = 580, Y = 8 },
            { EnemyType = "Tank", Count = 2, Delay = 1.5, X = 610, Y = 10 },
            { EnemyType = "Drone", Count = 3, Delay = 0.8, X = 640, Y = 26 },
        },
    },
    {
        Name = "City Hall Boss",
        TriggerX = 665,
        IsBoss = true,
        Spawns = {
            { EnemyType = "Boss", Count = 1, Delay = 1.5, X = 700, Y = 14 },
        },
    },
}
