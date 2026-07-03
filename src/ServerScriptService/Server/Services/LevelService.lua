local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Constants = require(ReplicatedStorage.Shared.Constants)
local ZoneSceneConfigs = require(ReplicatedStorage.Shared.ZoneSceneConfigs)

local LevelService = {}

local function part(parent, name, size, position, color, material, collide, transparency, anchored)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = anchored ~= false
    p.CanCollide = collide == true
    p.Size = size
    p.Position = position
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Transparency = transparency or 0
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function solid(parent, name, size, position, color, material)
    return part(parent, name, size, position, color, material, true, 0, true)
end

local function decor(parent, name, size, position, color, material, transparency)
    return part(parent, name, size, position, color, material, false, transparency or 0, true)
end

local function neon(parent, name, size, position, color)
    return part(parent, name, size, position, color, Enum.Material.Neon, false, 0, true)
end

local function hazard(parent, name, size, position, color, damage)
    local p = part(parent, name, size, position, color, Enum.Material.Neon, true, 0, true)
    p.CanTouch = true
    p:SetAttribute("Damage", damage or 25)
    return p
end

local function light(parent, color, brightness, range)
    local l = Instance.new("PointLight")
    l.Color = color
    l.Brightness = brightness or 2
    l.Range = range or 30
    l.Parent = parent
    return l
end

local function sign(parent, position, text, color)
    local bg = decor(parent, "SignBg", Vector3.new(text:len() * 2.8, 8, 1), position, Color3.fromRGB(240, 244, 255), Enum.Material.SmoothPlastic)
    local trim = neon(parent, "SignTrim", Vector3.new(text:len() * 3, 9, 0.35), position + Vector3.new(0, 0, -0.55), color)
    light(trim, color, 1.5, 28)

    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(text:len() * 22, 82)
    gui.LightInfluence = 0.15
    gui.StudsOffset = Vector3.new(0, 0, 0.65)
    gui.Parent = bg

    local lbl = Instance.new("TextLabel")
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextColor3 = color
    lbl.TextSize = 54
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.TextStrokeTransparency = 0.7
    lbl.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Parent = gui
end

local function building(parent, position, h, w, d, bodyColor, windowColor, floors, columns)
    columns = columns or math.max(2, math.floor(w / 7))
    floors = floors or math.max(3, math.floor(h / 12))

    solid(parent, "BuildingBody", Vector3.new(w, h, d), position, bodyColor, Enum.Material.SmoothPlastic)
    decor(parent, "GlassFront", Vector3.new(w - 3, h - 8, 0.45), position + Vector3.new(0, 2, d / 2 + 0.25), Color3.fromRGB(190, 225, 245), Enum.Material.Glass, 0.25)
    solid(parent, "Roof", Vector3.new(w + 4, 3, d + 4), position + Vector3.new(0, h / 2 + 1.5, 0), Color3.fromRGB(235, 238, 242), Enum.Material.Concrete)
    decor(parent, "Lobby", Vector3.new(math.max(8, w * 0.4), 10, 0.8), Vector3.new(position.X, 5, position.Z + d / 2 + 0.55), Color3.fromRGB(255, 245, 210), Enum.Material.Glass, 0.15)
    neon(parent, "RoofLine", Vector3.new(w + 1, 0.35, 0.35), Vector3.new(position.X, position.Y + h / 2 - 1, position.Z + d / 2 + 0.55), windowColor)

    local startX = position.X - ((columns - 1) * 6) / 2
    local startY = math.max(12, position.Y - h / 2 + 12)
    for floor = 1, floors do
        for col = 1, columns do
            local x = startX + (col - 1) * 6
            local y = startY + (floor - 1) * 10
            if y < position.Y + h / 2 - 6 then
                neon(parent, "Window", Vector3.new(3.5, 4.8, 0.55), Vector3.new(x, y, position.Z + d / 2 + 0.65), windowColor)
            end
        end
    end

    if columns > 3 then
        neon(parent, "StripeL", Vector3.new(1.2, h - 8, 0.55), position + Vector3.new(-w / 2 + 2, 1, d / 2 + 0.7), Color3.fromRGB(255, 255, 255))
        neon(parent, "StripeR", Vector3.new(1.2, h - 8, 0.55), position + Vector3.new(w / 2 - 2, 1, d / 2 + 0.7), Color3.fromRGB(255, 255, 255))
    end
end

local function cityTree(parent, pos)
    solid(parent, "TreeTrunk", Vector3.new(1.4, 7, 1.4), pos + Vector3.new(0, 3.5, 0), Color3.fromRGB(115, 78, 46), Enum.Material.Wood)
    local crown = part(parent, "TreeCrown", Vector3.new(9, 9, 9), pos + Vector3.new(0, 10, 0), Color3.fromRGB(62, 165, 85), Enum.Material.Grass, false, 0, true)
    crown.Shape = Enum.PartType.Ball
end

local function streetLamp(parent, pos)
    decor(parent, "LampPole", Vector3.new(0.8, 18, 0.8), pos + Vector3.new(0, 9, 0), Color3.fromRGB(55, 58, 64), Enum.Material.Metal)
    decor(parent, "LampArm", Vector3.new(7, 0.7, 0.7), pos + Vector3.new(3.2, 17.5, 0), Color3.fromRGB(55, 58, 64), Enum.Material.Metal)
    local bulb = neon(parent, "LampGlow", Vector3.new(2.8, 2.8, 2.8), pos + Vector3.new(6.7, 17, 0), Color3.fromRGB(255, 244, 180))
    bulb.Shape = Enum.PartType.Ball
    light(bulb, Color3.fromRGB(255, 244, 180), 2, 32)
end

local function taxi(parent, pos)
    decor(parent, "TaxiBody", Vector3.new(12, 4, 6), pos + Vector3.new(0, 3, 0), Color3.fromRGB(255, 206, 45), Enum.Material.SmoothPlastic)
    decor(parent, "TaxiCabin", Vector3.new(6, 3.5, 5.5), pos + Vector3.new(0, 6.2, 0), Color3.fromRGB(120, 190, 235), Enum.Material.Glass, 0.2)
    neon(parent, "TaxiSign", Vector3.new(4, 1, 2), pos + Vector3.new(0, 8.5, 0), Color3.fromRGB(255, 245, 160))
end

local function busStop(parent, pos)
    decor(parent, "BusRoof", Vector3.new(11, 1, 5), pos + Vector3.new(0, 10, 0), Color3.fromRGB(75, 145, 225), Enum.Material.Metal)
    decor(parent, "BusGlass", Vector3.new(10, 8, 0.5), pos + Vector3.new(0, 5.5, -2), Color3.fromRGB(180, 225, 255), Enum.Material.Glass, 0.45)
    decor(parent, "BusBench", Vector3.new(7, 1, 2), pos + Vector3.new(0, 2.5, 0.8), Color3.fromRGB(235, 235, 235), Enum.Material.SmoothPlastic)
end

local function foodTruck(parent, pos, accent)
    decor(parent, "TruckBody", Vector3.new(16, 7, 7), pos + Vector3.new(0, 4, 0), Color3.fromRGB(245, 245, 235), Enum.Material.SmoothPlastic)
    neon(parent, "TruckStripe", Vector3.new(16.4, 2, 0.5), pos + Vector3.new(0, 5, 3.8), accent)
    decor(parent, "TruckWindow", Vector3.new(5, 3, 0.6), pos + Vector3.new(2, 6, 3.9), Color3.fromRGB(170, 220, 255), Enum.Material.Glass, 0.25)
end

local function fountain(parent, pos)
    local basin = decor(parent, "Basin", Vector3.new(14, 3, 14), pos + Vector3.new(0, 1.5, 0), Color3.fromRGB(210, 215, 220), Enum.Material.Marble)
    basin.Shape = Enum.PartType.Cylinder
    local water = decor(parent, "Water", Vector3.new(12, 0.7, 12), pos + Vector3.new(0, 3.4, 0), Color3.fromRGB(90, 200, 255), Enum.Material.Glass, 0.25)
    water.Shape = Enum.PartType.Cylinder
    neon(parent, "Jet", Vector3.new(1.2, 9, 1.2), pos + Vector3.new(0, 8, 0), Color3.fromRGB(150, 225, 255))
end

local function planter(parent, pos)
    decor(parent, "PlanterBox", Vector3.new(8, 3, 4), pos + Vector3.new(0, 1.5, 0), Color3.fromRGB(210, 150, 95), Enum.Material.Brick)
    for i = -2, 2, 2 do
        local s = part(parent, "Shrub", Vector3.new(2.6, 2.6, 2.6), pos + Vector3.new(i, 4, 0), Color3.fromRGB(70, 185, 90), Enum.Material.Grass, false, 0, true)
        s.Shape = Enum.PartType.Ball
    end
end

local function bench(parent, pos)
    decor(parent, "Seat", Vector3.new(9, 1, 2.4), pos + Vector3.new(0, 3, 0), Color3.fromRGB(156, 105, 58), Enum.Material.Wood)
    decor(parent, "Back", Vector3.new(9, 3, 0.8), pos + Vector3.new(0, 4.5, -1.1), Color3.fromRGB(156, 105, 58), Enum.Material.Wood)
end

local function billboard(parent, pos, accent)
    decor(parent, "BillboardPole", Vector3.new(2, 18, 2), pos + Vector3.new(0, 9, 0), Color3.fromRGB(78, 80, 88), Enum.Material.Metal)
    sign(parent, pos + Vector3.new(0, 22, 0.5), "WELCOME", accent)
end

local function mailbox(parent, pos)
    decor(parent, "MailPost", Vector3.new(0.8, 4, 0.8), pos + Vector3.new(0, 2, 0), Color3.fromRGB(55, 80, 160), Enum.Material.Metal)
    decor(parent, "MailBox", Vector3.new(3, 2, 2), pos + Vector3.new(0, 5, 0), Color3.fromRGB(55, 80, 200), Enum.Material.Metal)
end

local PROP_FUNC = {
    CityTree = cityTree,
    StreetLamp = streetLamp,
    Taxi = taxi,
    BusStop = busStop,
    FoodTruck = foodTruck,
    Fountain = fountain,
    Planter = planter,
    Bench = bench,
    Billboard = billboard,
    Mailbox = mailbox,
}

local function setupLighting()
    Lighting.Ambient = Color3.fromRGB(205, 215, 225)
    Lighting.OutdoorAmbient = Color3.fromRGB(210, 220, 230)
    Lighting.Brightness = 4.2
    Lighting.ColorShift_Bottom = Color3.fromRGB(180, 195, 210)
    Lighting.ColorShift_Top = Color3.fromRGB(255, 244, 210)
    Lighting.GeographicLatitude = 25
    Lighting.ClockTime = 13.5
    Lighting.FogColor = Color3.fromRGB(196, 224, 255)
    Lighting.FogEnd = 1200
    Lighting.FogStart = 500
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0.7
    Lighting.EnvironmentSpecularScale = 0.5

    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("PostEffect") or child:IsA("Sky") then
            child:Destroy()
        end
    end

    local bloom = Instance.new("BloomEffect")
    bloom.Intensity = 0.18
    bloom.Size = 14
    bloom.Threshold = 1.4
    bloom.Parent = Lighting

    local cc = Instance.new("ColorCorrectionEffect")
    cc.Brightness = 0.18
    cc.Contrast = 0.04
    cc.Saturation = 0.18
    cc.TintColor = Color3.fromRGB(255, 248, 232)
    cc.Parent = Lighting

    local sr = Instance.new("SunRaysEffect")
    sr.Intensity = 0.08
    sr.Spread = 0.85
    sr.Parent = Lighting

    local atm = Instance.new("Atmosphere")
    atm.Density = 0.14
    atm.Offset = 0.35
    atm.Color = Color3.fromRGB(205, 230, 255)
    atm.Decay = Color3.fromRGB(255, 230, 180)
    atm.Glare = 0.18
    atm.Haze = 0.45
    atm.Parent = Lighting

    local sky = Instance.new("Sky")
    sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
    sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
    sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
    sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
    sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
    sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
    sky.SunAngularSize = 14
    sky.Parent = Lighting
end

local function buildZone(zone, geo, backdrop)
    local zLen = zone.EndX - zone.StartX
    local cx = zone.StartX + zLen / 2
    local PZ = Constants.PLANE_Z

    solid(geo, zone.Name .. "Ground", Vector3.new(zLen + 10, 8, 28), Vector3.new(cx, -4, PZ), zone.Ground.Color, zone.Ground.Material)
    solid(geo, "Asphalt", Vector3.new(zLen + 10, 0.6, 20), Vector3.new(cx, 0.35, PZ), Color3.fromRGB(62, 66, 72), Enum.Material.Asphalt)
    decor(geo, "SidewalkN", Vector3.new(zLen + 10, 0.3, 5), Vector3.new(cx, 0.8, PZ + 12), Color3.fromRGB(190, 194, 198), Enum.Material.Concrete)
    decor(geo, "SidewalkS", Vector3.new(zLen + 10, 0.3, 5), Vector3.new(cx, 0.8, PZ - 12), Color3.fromRGB(190, 194, 198), Enum.Material.Concrete)

    for x = zone.StartX, zone.EndX, 22 do
        neon(geo, "LaneMark", Vector3.new(10, 0.15, 0.5), Vector3.new(x, 1.0, PZ), Color3.fromRGB(255, 236, 120))
    end

    for x = zone.StartX, zone.EndX, 80 do
        decor(geo, "Crosswalk", Vector3.new(12, 0.12, 16), Vector3.new(x, 0.98, PZ), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic)
    end

    local function bgLayer(layerZ, count, color, winColor, minH, maxH, minW, maxW)
        for i = 1, count do
            local x = zone.StartX + (i - 1) * (zLen / count) + math.random(-10, 10)
            local h = math.random(minH, maxH)
            local w = math.random(minW, maxW)
            local d = math.random(20, 34)
            building(backdrop, Vector3.new(x, h / 2 - 8, layerZ), h, w, d, color, winColor, math.random(5, 8), math.random(3, 6))
        end
    end

    bgLayer(ZoneSceneConfigs.Backdrops.FarBuildings.ZOffset, math.random(5, 7), zone.Buildings.FarColor, zone.Buildings.WindowColor, zone.Buildings.MinH + 20, zone.Buildings.MaxH + 40, 20, 40)
    bgLayer(ZoneSceneConfigs.Backdrops.MidBuildings.ZOffset, math.random(6, 9), zone.Buildings.MidColor, zone.Buildings.WindowColor, zone.Buildings.MinH, zone.Buildings.MaxH, 18, 36)
    bgLayer(ZoneSceneConfigs.Backdrops.NearProps.ZOffset - 10, math.random(4, 6), zone.Buildings.NearColor, zone.Buildings.WindowColor, zone.Buildings.MinH - 10, zone.Buildings.MaxH - 20, 16, 32)

    local rng = Random.new(os.time() + zone.StartX)
    for i = 1, zone.ClutterCount do
        local propType = zone.Clutter[rng:NextInteger(1, #zone.Clutter)]
        local x = rng:NextNumber(zone.StartX + 10, zone.EndX - 10)
        local z = (i % 2 == 0) and (PZ + rng:NextNumber(9, 13)) or (PZ - rng:NextNumber(9, 13))
        local fn = PROP_FUNC[propType]
        if fn then
            if propType == "FoodTruck" then
                fn(geo, Vector3.new(x, 1.2, z), zone.Accent)
            elseif propType == "Billboard" then
                fn(geo, Vector3.new(x, 1.2, z), zone.Accent)
            else
                fn(geo, Vector3.new(x, 1.2, z))
            end
        end
    end

    for _, pd in ipairs(zone.Platforms) do
        solid(geo, "Skywalk", Vector3.new(pd.W, 3.5, 14), Vector3.new(pd.X, pd.Y, PZ), Color3.fromRGB(180, 190, 205), Enum.Material.Metal)
        decor(geo, "RailN", Vector3.new(pd.W - 4, 1.8, 1), Vector3.new(pd.X, pd.Y + 2.6, PZ - 6.5), Color3.fromRGB(155, 215, 255), Enum.Material.Glass, 0.35)
        decor(geo, "RailS", Vector3.new(pd.W - 4, 1.8, 1), Vector3.new(pd.X, pd.Y + 2.6, PZ + 6.5), Color3.fromRGB(155, 215, 255), Enum.Material.Glass, 0.35)
    end

    for _, hd in ipairs(zone.Hazards) do
        hazard(geo, hd.Name, Vector3.new(hd.W, 1.2, 12), Vector3.new(hd.X, hd.Y, PZ), zone.Accent, 25)
    end

    for i = 1, math.min(#zone.Signs.Texts, 2) do
        local txt = zone.Signs.Texts[math.random(1, #zone.Signs.Texts)]
        local x = rng:NextNumber(zone.StartX + 20, zone.EndX - 20)
        local y = rng:NextNumber(15, 30)
        sign(geo, Vector3.new(x, y, PZ + 0.5), txt, zone.Signs.Color)
    end

    if zone.EndX ~= Constants.LEVEL_MAX_X then
        local gx = zone.EndX - 5
        solid(geo, "PillarL", Vector3.new(4, 30, 8), Vector3.new(gx - 10, 15, PZ), Color3.fromRGB(190, 194, 198), Enum.Material.Concrete)
        solid(geo, "PillarR", Vector3.new(4, 30, 8), Vector3.new(gx + 10, 15, PZ), Color3.fromRGB(190, 194, 198), Enum.Material.Concrete)
        sign(geo, Vector3.new(gx, 35, PZ + 0.5), zone.Name, zone.Accent)
    end
end

function LevelService.Init()
    setupLighting()
    Workspace.Gravity = Constants.PLAYER_GRAVITY

    local runtime = Workspace:FindFirstChild(Constants.RUNTIME_FOLDER) or Instance.new("Folder")
    runtime.Name = Constants.RUNTIME_FOLDER
    runtime.Parent = Workspace

    for _, name in ipairs({ Constants.ENEMIES_FOLDER, Constants.PROJECTILES_FOLDER, Constants.EFFECTS_FOLDER, Constants.POWERUPS_FOLDER, Constants.TRIGGERS_FOLDER }) do
        local f = runtime:FindFirstChild(name) or Instance.new("Folder")
        f.Name = name
        f.Parent = runtime
    end

    local level = Workspace:FindFirstChild("CommandoLevel")
    if level then level:Destroy() end

    level = Instance.new("Folder")
    level.Name = "CommandoLevel"
    level.Parent = Workspace

    local geo = Instance.new("Folder")
    geo.Name = "Geometry"
    geo.Parent = level

    local backdrop = Instance.new("Folder")
    backdrop.Name = "Backdrop"
    backdrop.Parent = level

    solid(geo, "StartWall", Vector3.new(4, 60, 22), Vector3.new(Constants.LEVEL_MIN_X - 8, 20, Constants.PLANE_Z), Color3.fromRGB(190, 194, 198), Enum.Material.Concrete)
    sign(geo, Vector3.new(Constants.LEVEL_MIN_X - 5, 30, Constants.PLANE_Z + 1), "START", Color3.fromRGB(80, 200, 255))

    for _, zone in ipairs(ZoneSceneConfigs.Zones) do
        buildZone(zone, geo, backdrop)
    end

    solid(geo, "HallL", Vector3.new(8, 50, 16), Vector3.new(Constants.GOAL_X - 7, 17, Constants.PLANE_Z), Color3.fromRGB(210, 214, 218), Enum.Material.Concrete)
    solid(geo, "HallR", Vector3.new(8, 50, 16), Vector3.new(Constants.GOAL_X + 7, 17, Constants.PLANE_Z), Color3.fromRGB(210, 214, 218), Enum.Material.Concrete)
    solid(geo, "HallArch", Vector3.new(22, 4, 18), Vector3.new(Constants.GOAL_X, 42, Constants.PLANE_Z), Color3.fromRGB(240, 244, 248), Enum.Material.Concrete)
    local beam = neon(geo, "HallBeam", Vector3.new(12, 2, 14), Vector3.new(Constants.GOAL_X, 42, Constants.PLANE_Z), Color3.fromRGB(80, 200, 255))
    light(beam, Color3.fromRGB(80, 200, 255), 3, 50)
    sign(geo, Vector3.new(Constants.GOAL_X, 36, Constants.PLANE_Z + 0.5), "CITY HALL", Color3.fromRGB(80, 200, 255))

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "PlayerSpawn"
    spawn.Anchored = true
    spawn.CanCollide = false
    spawn.Size = Vector3.new(10, 1.5, 10)
    spawn.Position = Vector3.new(0, 4, Constants.PLANE_Z)
    spawn.Transparency = 0.3
    spawn.Color = Color3.fromRGB(80, 200, 255)
    spawn.Material = Enum.Material.Neon
    spawn.Neutral = true
    spawn.Parent = level
    light(spawn, Color3.fromRGB(80, 200, 255), 2.5, 35)

    local goal = Instance.new("Part")
    goal.Name = "GoalTrigger"
    goal.Anchored = true
    goal.CanCollide = false
    goal.CanTouch = true
    goal.CanQuery = false
    goal.Transparency = 1
    goal.Size = Vector3.new(8, 36, 18)
    goal.Position = Vector3.new(Constants.GOAL_X, 16, Constants.PLANE_Z)
    goal.Parent = runtime[Constants.TRIGGERS_FOLDER]
    goal:SetAttribute("Type", "Goal")

    Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end

return LevelService
