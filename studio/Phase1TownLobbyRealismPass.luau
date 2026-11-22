-- CHOCO CHAOS — Phase 1 town, Town Heart, and lobby realism upgrade.
-- Run in Roblox Studio Edit mode after syncing the latest repository.
-- Additive and idempotent: only this pass's own detail folders are refreshed.
-- Existing buildings, gameplay prompts, paths, map bounds, and custom models are preserved.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local town = root:FindFirstChild("Town")
local lobby = root:FindFirstChild("Lobby")
assert(town and lobby, "Expected Town and Lobby folders")

local COLORS = {
    cocoa = Color3.fromRGB(66, 38, 33),
    dark = Color3.fromRGB(43, 29, 29),
    milk = Color3.fromRGB(126, 77, 54),
    cream = Color3.fromRGB(238, 215, 181),
    brass = Color3.fromRGB(207, 158, 83),
    glass = Color3.fromRGB(166, 207, 210),
    warm = Color3.fromRGB(255, 205, 132),
    leaf = Color3.fromRGB(79, 117, 77),
    leaf2 = Color3.fromRGB(117, 148, 87),
    stone = Color3.fromRGB(155, 139, 121),
}

local function folder(parent, name)
    local found = parent:FindFirstChild(name)
    if found and found:IsA("Folder") then return found end
    if found then found:Destroy() end
    local item = Instance.new("Folder")
    item.Name = name
    item.Parent = parent
    return item
end

local function clear(folderToClear)
    for _, child in ipairs(folderToClear:GetChildren()) do child:Destroy() end
end

local function part(parent, name, size, cf, color, material, shape, transparency)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.CastShadow = true
    p.CanTouch = false
    p.CanQuery = false
    if shape then p.Shape = shape end
    if transparency then p.Transparency = transparency end
    p.Parent = parent
    return p
end

local function lamp(parent, position, scale)
    scale = scale or 1
    local pole = part(parent, "Forged Cocoa Streetlamp", Vector3.new(.65, 8, .65) * scale,
        CFrame.new(position + Vector3.new(0, 4 * scale, 0)), COLORS.dark, Enum.Material.Metal)
    part(parent, "Streetlamp Brass Collar", Vector3.new(1.05, .35, 1.05) * scale,
        pole.CFrame * CFrame.new(0, 2.7 * scale, 0), COLORS.brass, Enum.Material.Metal)
    local lantern = part(parent, "Warm Glass Lantern", Vector3.new(1.65, 1.8, 1.65) * scale,
        pole.CFrame * CFrame.new(0, 4.7 * scale, 0), COLORS.warm, Enum.Material.Glass, Enum.PartType.Ball, .12)
    lantern.CanCollide = false
    local light = Instance.new("PointLight")
    light.Color = COLORS.warm
    light.Brightness = 1.15
    light.Range = 19 * scale
    light.Shadows = true
    light.Parent = lantern
    part(parent, "Lantern Cap", Vector3.new(1.9, .35, 1.9) * scale,
        lantern.CFrame * CFrame.new(0, .95 * scale, 0), COLORS.cocoa, Enum.Material.Metal)
end

local function tree(parent, position, scale, variant)
    scale = scale or 1
    local trunk = part(parent, "Garden Tree Trunk", Vector3.new(1.8, 6, 1.8) * scale,
        CFrame.new(position + Vector3.new(0, 3 * scale, 0)), Color3.fromRGB(92, 62, 43), Enum.Material.Wood)
    for layer = 1, 3 do
        local radius = (variant % 2 == 0 and 4.3 or 3.6) * scale * (1 - (layer - 1) * .13)
        local crown = part(parent, "Layered Garden Canopy " .. layer,
            Vector3.new(radius * 2, 3.2 * scale, radius * 2),
            trunk.CFrame * CFrame.new(0, (2.8 + layer * 1.8) * scale, 0),
            layer == 2 and COLORS.leaf2 or COLORS.leaf, Enum.Material.Grass, Enum.PartType.Ball)
        crown.CanCollide = false
    end
end

local function bench(parent, position, yaw)
    local cf = CFrame.new(position) * CFrame.Angles(0, yaw or 0, 0)
    part(parent, "Park Bench Seat", Vector3.new(8, .55, 2.1), cf * CFrame.new(0, 1.8, 0), Color3.fromRGB(125, 78, 48), Enum.Material.WoodPlanks)
    part(parent, "Park Bench Back", Vector3.new(8, 2.2, .55), cf * CFrame.new(0, 3, .8), Color3.fromRGB(103, 64, 43), Enum.Material.WoodPlanks)
    for _, x in ipairs({-3.2, 3.2}) do
        part(parent, "Bench Iron Leg", Vector3.new(.5, 1.8, 1.5), cf * CFrame.new(x, .9, 0), COLORS.dark, Enum.Material.Metal)
    end
end

-- 1) Upgrade every existing NPC home without moving or replacing the house.
local homes = town:FindFirstChild("NPC Homes - loot locations")
local homeCount = 0
if homes then
    for _, house in ipairs(homes:GetChildren()) do
        if house:IsA("Model") then
            homeCount += 1
            local details = folder(house, "Phase1 Realism Details")
            clear(details)
            local boxCf, boxSize = house:GetBoundingBox()
            local center = boxCf.Position
            local width = math.max(20, boxSize.X)
            local depth = math.max(18, boxSize.Z)
            local height = math.max(10, boxSize.Y)
            local frontZ = center.Z - depth / 2 - .75
            local baseY = center.Y - boxSize.Y / 2
            local front = CFrame.new(center.X, baseY, frontZ)
            local palette = (homeCount - 1) % 4

            -- Door surround and small porch canopy.
            part(details, "Porch Stone Step", Vector3.new(10, .6, 5), front * CFrame.new(0, .3, -2.2), COLORS.stone, Enum.Material.Cobblestone)
            part(details, "Porch Roof Awning", Vector3.new(14, .65, 5), front * CFrame.new(0, math.min(height - 2, 10), -2.3), palette % 2 == 0 and COLORS.cocoa or COLORS.milk, Enum.Material.WoodPlanks)
            for _, side in ipairs({-1, 1}) do
                part(details, "Porch Support Post", Vector3.new(.65, 8, .65), front * CFrame.new(side * 6, 4, -2.3), COLORS.dark, Enum.Material.Wood)
            end

            -- Two framed front windows with reflective glass and shutters.
            for _, side in ipairs({-1, 1}) do
                local x = side * math.min(width * .27, 11)
                local windowY = math.min(height * .56, 9)
                part(details, "Window Recess Frame", Vector3.new(7.2, 6.4, .65), front * CFrame.new(x, windowY, -.12), COLORS.dark, Enum.Material.Wood)
                local glass = part(details, "Warm Reflective Window Glass", Vector3.new(5.8, 4.9, .18), front * CFrame.new(x, windowY, -.52), COLORS.glass, Enum.Material.Glass, nil, .35)
                glass.Reflectance = .12
                for _, shutterSide in ipairs({-1, 1}) do
                    part(details, "Wooden Window Shutter", Vector3.new(1, 5.3, .45),
                        front * CFrame.new(x + shutterSide * 3.45, windowY, -.62),
                        palette == 1 and Color3.fromRGB(105, 62, 49) or COLORS.cocoa, Enum.Material.WoodPlanks)
                end
                part(details, "Window Brass Sill", Vector3.new(8, .45, 1.1), front * CFrame.new(x, windowY - 3.3, -.5), COLORS.brass, Enum.Material.Metal)
            end

            -- Chimney, roof ridge caps, and a subtle eave trim.
            local chimneyX = center.X + (palette % 2 == 0 and width * .28 or -width * .28)
            part(details, "Brick Chimney", Vector3.new(3.2, 9, 3.2),
                CFrame.new(chimneyX, baseY + height + 2.5, center.Z + depth * .12), Color3.fromRGB(116, 67, 53), Enum.Material.Brick)
            part(details, "Chimney Cap", Vector3.new(4.2, .8, 4.2),
                CFrame.new(chimneyX, baseY + height + 7.2, center.Z + depth * .12), COLORS.dark, Enum.Material.Slate)
            part(details, "Front Eave Timber", Vector3.new(width * .82, .65, 1.1),
                front * CFrame.new(0, math.min(height - 1, 13), .25), COLORS.dark, Enum.Material.Wood)
            part(details, "Roof Ridge Accent", Vector3.new(1.1, .8, depth * .75),
                CFrame.new(center.X, baseY + height + 1.1, center.Z), COLORS.brass, Enum.Material.Metal)

            -- Flower beds, shrubs, and a short front garden fence.
            for _, side in ipairs({-1, 1}) do
                local bedX = center.X + side * math.min(width * .36, 15)
                part(details, "Raised Garden Planter", Vector3.new(8, 1.2, 4),
                    CFrame.new(bedX, baseY + .6, frontZ - 7), Color3.fromRGB(111, 71, 49), Enum.Material.WoodPlanks)
                for n = 1, 3 do
                    local flower = part(details, "Garden Shrub", Vector3.new(1.8, 1.8, 1.8),
                        CFrame.new(bedX + (n - 2) * 2.1, baseY + 2, frontZ - 7),
                        n == 2 and COLORS.leaf2 or COLORS.leaf, Enum.Material.Grass, Enum.PartType.Ball)
                    flower.CanCollide = false
                end
                part(details, "Garden Fence Rail", Vector3.new(1, 2.2, 13),
                    CFrame.new(center.X + side * (width * .42), baseY + 1.1, frontZ - 10), COLORS.cocoa, Enum.Material.WoodPlanks)
                for postIndex = 0, 4 do
                    part(details, "Garden Fence Picket", Vector3.new(.6, 2.7, .6),
                        CFrame.new(center.X + side * (width * .42), baseY + 1.35, frontZ - 16 + postIndex * 3), COLORS.brass, Enum.Material.Wood)
                end
            end
            part(details, "Front Garden Walkway", Vector3.new(9, .18, 15),
                CFrame.new(center.X, baseY + .12, frontZ - 12), COLORS.stone, Enum.Material.Cobblestone)
            lamp(details, Vector3.new(center.X - width * .38, baseY, frontZ - 17), .65)
        end
    end
end

-- 2) Make the main avenue feel inhabited: sidewalks, drains, lamps, trees, benches.
local streets = folder(town, "Phase1 Realistic Streetscape")
clear(streets)
local road = town:FindFirstChild("Main Road")
if road and road:IsA("BasePart") then
    local topY = road.Position.Y + road.Size.Y / 2 + .12
    local roadX, roadZ = road.Position.X, road.Position.Z
    local roadWidth, roadLength = road.Size.X, road.Size.Z
    for _, side in ipairs({-1, 1}) do
        local edgeX = roadX + side * (roadWidth / 2 + 5)
        part(streets, "Raised Cobblestone Sidewalk", Vector3.new(9, .65, math.max(20, roadLength - 8)),
            CFrame.new(edgeX, topY, roadZ), COLORS.stone, Enum.Material.Cobblestone)
        part(streets, "Sidewalk Brass Curb", Vector3.new(.35, .5, math.max(20, roadLength - 8)),
            CFrame.new(roadX + side * (roadWidth / 2 + .7), topY + .15, roadZ), COLORS.brass, Enum.Material.Metal)
        for index = 1, 5 do
            local z = roadZ - roadLength * .39 + (index - 1) * roadLength * .195
            lamp(streets, Vector3.new(edgeX, topY + .3, z), .8)
            if index % 2 == 1 then tree(streets, Vector3.new(edgeX + side * 8, topY, z + 10), .8, index) end
        end
    end
    for index = 1, 10 do
        local z = roadZ - roadLength * .43 + (index - 1) * roadLength * .095
        part(streets, "Road Drain Cover", Vector3.new(2.2, .08, 1.1),
            CFrame.new(roadX + roadWidth * .34, topY + .02, z), COLORS.dark, Enum.Material.Metal)
    end
end

-- 3) Build a proper civic square around the existing Town Heart model.
local heart = town:FindFirstChild("Town Heart", true)
local heartPlaza = folder(town, "Phase1 Town Heart Grand Plaza")
clear(heartPlaza)
if heart and heart:IsA("Model") then
    local heartCf, heartSize = heart:GetBoundingBox()
    local center = heartCf.Position
    local radiusX = math.max(46, heartSize.X * 2.1)
    local radiusZ = math.max(42, heartSize.Z * 2.1)
    local floorY = center.Y - heartSize.Y / 2 - .25
    part(heartPlaza, "Heart Monument Lower Foundation", Vector3.new(radiusX * 2, 1.4, radiusZ * 2),
        CFrame.new(center.X, floorY - .7, center.Z), COLORS.dark, Enum.Material.Slate)
    part(heartPlaza, "Heart Monument Marble Tier", Vector3.new(radiusX * 1.82, .65, radiusZ * 1.82),
        CFrame.new(center.X, floorY + .15, center.Z), COLORS.stone, Enum.Material.Marble)
    part(heartPlaza, "Heart Monument Brass Inlay", Vector3.new(radiusX * 1.65, .16, radiusZ * 1.65),
        CFrame.new(center.X, floorY + .56, center.Z), COLORS.brass, Enum.Material.Metal)
    part(heartPlaza, "Heart Monument Inner Stone", Vector3.new(radiusX * 1.58, .22, radiusZ * 1.58),
        CFrame.new(center.X, floorY + .7, center.Z), Color3.fromRGB(186, 166, 145), Enum.Material.Cobblestone)

    for _, sx in ipairs({-1, 1}) do
        for _, sz in ipairs({-1, 1}) do
            local x = center.X + sx * radiusX * .78
            local z = center.Z + sz * radiusZ * .78
            local pillar = part(heartPlaza, "Heart Plaza Carved Pillar", Vector3.new(2.8, 12, 2.8),
                CFrame.new(x, floorY + 6, z), COLORS.cocoa, Enum.Material.Marble)
            part(heartPlaza, "Pillar Brass Capital", Vector3.new(4.2, .8, 4.2),
                pillar.CFrame * CFrame.new(0, 6.2, 0), COLORS.brass, Enum.Material.Metal)
            local orb = part(heartPlaza, "Pillar Warm Crystal", Vector3.new(2.2, 2.2, 2.2),
                pillar.CFrame * CFrame.new(0, 7.5, 0), COLORS.warm, Enum.Material.Neon, Enum.PartType.Ball)
            orb.CanCollide = false
            local glow = Instance.new("PointLight")
            glow.Color = COLORS.warm
            glow.Brightness = 1
            glow.Range = 18
            glow.Parent = orb
        end
    end
    for _, side in ipairs({-1, 1}) do
        bench(heartPlaza, Vector3.new(center.X + side * radiusX * .45, floorY + .8, center.Z + radiusZ * .92), 0)
        tree(heartPlaza, Vector3.new(center.X + side * radiusX * .92, floorY + .4, center.Z), 1.15, side)
        lamp(heartPlaza, Vector3.new(center.X + side * radiusX * .55, floorY + .5, center.Z - radiusZ * .9), 1)
    end
    local sign = part(heartPlaza, "Town Heart Monument Sign", Vector3.new(24, 3.4, .8),
        CFrame.new(center.X, floorY + 2.2, center.Z + radiusZ * 1.08), COLORS.cocoa, Enum.Material.WoodPlanks)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = sign
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "THE TOWN HEART"
    label.TextColor3 = COLORS.warm
    label.Font = Enum.Font.GothamBlack
    label.TextScaled = true
    label.Parent = gui
end

-- 4) Improve the lobby's existing three buildings in place; never add new buildings.
local lobbyDetails = folder(lobby, "Phase1 Lobby Architecture Upgrade")
clear(lobbyDetails)
local targets = {
    ["Choco Bakery"] = true,
    ["Choco Bakery Kiosk"] = true,
    ["Character Shop"] = true,
    ["Daily Spin"] = true,
    ["Daily Spin Pavilion"] = true,
}
local buildingCount = 0
for _, item in ipairs(lobby:GetChildren()) do
    if item:IsA("Model") and targets[item.Name] then
        buildingCount += 1
        local details = folder(lobbyDetails, item.Name .. " Facade Details")
        local boxCf, boxSize = item:GetBoundingBox()
        local center = boxCf.Position
        local width = math.max(20, boxSize.X)
        local depth = math.max(16, boxSize.Z)
        local frontZ = center.Z - depth / 2 - .8
        local baseY = center.Y - boxSize.Y / 2
        local accent = item.Name == "Choco Bakery" and Color3.fromRGB(226, 164, 91)
            or item.Name:find("Character") and Color3.fromRGB(150, 190, 203) or Color3.fromRGB(198, 145, 220)
        part(details, "Facade Brass Cornice", Vector3.new(width * .92, .65, 1.2),
            CFrame.new(center.X, baseY + boxSize.Y - 1, frontZ), COLORS.brass, Enum.Material.Metal)
        for _, side in ipairs({-1, 1}) do
            local x = center.X + side * width * .39
            part(details, "Facade Decorative Pilaster", Vector3.new(1.6, boxSize.Y * .72, 1.2),
                CFrame.new(x, baseY + boxSize.Y * .42, frontZ), COLORS.cocoa, Enum.Material.Marble)
            part(details, "Facade Pilaster Capital", Vector3.new(2.4, .7, 1.8),
                CFrame.new(x, baseY + boxSize.Y * .8, frontZ), accent, Enum.Material.Metal)
            lamp(details, Vector3.new(x, baseY + 2, frontZ - 2), .65)
        end
        local awning = part(details, "Entrance Decorative Awning", Vector3.new(width * .42, .55, 4),
            CFrame.new(center.X, baseY + boxSize.Y * .56, frontZ - 2), accent, Enum.Material.Fabric)
        awning.CanCollide = false
        for stripe = -2, 2 do
            part(details, "Awning Brass Stripe", Vector3.new(.16, .58, 4.05),
                awning.CFrame * CFrame.new(stripe * (width * .42 / 5), 0, 0), COLORS.cream, Enum.Material.Fabric)
        end
        part(details, "Facade Foundation Trim", Vector3.new(width * .96, .7, 1.5),
            CFrame.new(center.X, baseY + .35, frontZ), COLORS.dark, Enum.Material.Slate)
    end
end

return string.format(
    "Visual upgrade authored: detailed %d existing homes, realistic streetscape, Town Heart monument plaza, and facade upgrades for %d existing lobby buildings. Existing map and gameplay objects preserved.",
    homeCount, buildingCount
)
