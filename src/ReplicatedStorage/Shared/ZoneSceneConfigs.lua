local ZoneSceneConfigs = {}

ZoneSceneConfigs.Zones = {
    {
        Name = "Downtown",
        StartX = -30,
        EndX = 170,
        Ground = { Color = Color3.fromRGB(92, 96, 102), Material = Enum.Material.Concrete },
        Accent = Color3.fromRGB(80, 185, 255),
        Buildings = {
            FarColor = Color3.fromRGB(132, 162, 190),
            MidColor = Color3.fromRGB(158, 184, 208),
            NearColor = Color3.fromRGB(188, 198, 206),
            WindowColor = Color3.fromRGB(255, 244, 170),
            MinH = 80, MaxH = 145,
        },
        Signs = { Texts = { "DOWNTOWN", "CAFE", "HOTEL", "CITY MALL" }, Color = Color3.fromRGB(255, 210, 80) },
        Platforms = {
            { X = 95, Y = 18, W = 42 },
        },
        Hazards = {
            { X = 150, Y = -2.5, W = 22, Name = "ConstructionGap" },
        },
        Clutter = { "CityTree", "Bench", "Planter", "StreetLamp", "Taxi", "BusStop", "Mailbox" },
        ClutterCount = 18,
    },
    {
        Name = "Park Avenue",
        StartX = 170,
        EndX = 340,
        Ground = { Color = Color3.fromRGB(104, 112, 96), Material = Enum.Material.Concrete },
        Accent = Color3.fromRGB(105, 220, 115),
        Buildings = {
            FarColor = Color3.fromRGB(118, 158, 142),
            MidColor = Color3.fromRGB(152, 188, 164),
            NearColor = Color3.fromRGB(184, 196, 176),
            WindowColor = Color3.fromRGB(255, 246, 182),
            MinH = 55, MaxH = 110,
        },
        Signs = { Texts = { "PARK", "CITY HALL", "LIBRARY", "PLAZA" }, Color = Color3.fromRGB(80, 240, 130) },
        Platforms = {
            { X = 235, Y = 23, W = 52 },
        },
        Hazards = {},
        Clutter = { "CityTree", "CityTree", "Bench", "Planter", "Fountain", "StreetLamp", "FoodTruck" },
        ClutterCount = 20,
    },
    {
        Name = "Metro Bridge",
        StartX = 340,
        EndX = 510,
        Ground = { Color = Color3.fromRGB(118, 122, 128), Material = Enum.Material.Metal },
        Accent = Color3.fromRGB(255, 190, 80),
        Buildings = {
            FarColor = Color3.fromRGB(130, 150, 178),
            MidColor = Color3.fromRGB(155, 170, 190),
            NearColor = Color3.fromRGB(176, 184, 194),
            WindowColor = Color3.fromRGB(255, 230, 140),
            MinH = 70, MaxH = 130,
        },
        Signs = { Texts = { "METRO", "CENTRAL", "SKYLINE", "STATION" }, Color = Color3.fromRGB(255, 190, 80) },
        Platforms = {
            { X = 370, Y = 20, W = 44 },
        },
        Hazards = {
            { X = 460, Y = -2.5, W = 30, Name = "BridgeGap" },
        },
        Clutter = { "StreetLamp", "Billboard", "Taxi", "BusStop", "Mailbox", "FoodTruck", "CityTree" },
        ClutterCount = 16,
    },
    {
        Name = "Skyline Plaza",
        StartX = 510,
        EndX = 720,
        Ground = { Color = Color3.fromRGB(112, 118, 126), Material = Enum.Material.Concrete },
        Accent = Color3.fromRGB(190, 110, 255),
        Buildings = {
            FarColor = Color3.fromRGB(128, 142, 190),
            MidColor = Color3.fromRGB(156, 166, 205),
            NearColor = Color3.fromRGB(190, 190, 214),
            WindowColor = Color3.fromRGB(255, 238, 180),
            MinH = 95, MaxH = 170,
        },
        Signs = { Texts = { "SKYLINE", "ARCADE", "ROOFTOP", "VICTORY" }, Color = Color3.fromRGB(190, 110, 255) },
        Platforms = {
            { X = 540, Y = 25, W = 50 },
        },
        Hazards = {},
        Clutter = { "StreetLamp", "Taxi", "FoodTruck", "Planter", "Fountain", "Billboard", "CityTree" },
        ClutterCount = 20,
    },
}

ZoneSceneConfigs.Backdrops = {
    FarBuildings = { ZOffset = -150 },
    MidBuildings = { ZOffset = -95 },
    NearProps = { ZOffset = -44 },
}

return ZoneSceneConfigs
