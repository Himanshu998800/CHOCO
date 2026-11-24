--!strict
-- CHOCO CHAOS — town interiors and shop craftsmanship pass.
-- Run in Roblox Studio Edit mode AFTER the town expansion, home, and shop interaction passes.
-- Repeatable: only folders owned by this pass are refreshed. Existing gameplay objects,
-- prompts, loot points, shop services, map placement, and saved place files are preserved.
-- Native Roblox geometry/materials only; high-detail stylized 3D, not imported photoreal meshes.

local Workspace = game:GetService("Workspace")
local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 is missing")
local town = root:FindFirstChild("Town")
assert(town, "Town folder is missing")
local homes = town:FindFirstChild("NPC Homes - loot locations")
assert(homes, "NPC Homes - loot locations is missing")

local OWNER = "ChocoChaosTownInteriorOwner"
local C = {
    Cocoa = Color3.fromRGB(76, 43, 35),
    Dark = Color3.fromRGB(43, 29, 28),
    Milk = Color3.fromRGB(145, 91, 62),
    Cream = Color3.fromRGB(245, 225, 193),
    Gold = Color3.fromRGB(211, 163, 88),
    Stone = Color3.fromRGB(151, 133, 116),
    Glass = Color3.fromRGB(177, 218, 222),
    Pink = Color3.fromRGB(211, 111, 139),
    Mint = Color3.fromRGB(111, 174, 139),
    Blue = Color3.fromRGB(105, 147, 181),
    Wood = Color3.fromRGB(116, 76, 52),
    Leaf = Color3.fromRGB(82, 125, 82),
}

local function ownedFolder(parent: Instance, name: string): Folder
    local old = parent:FindFirstChild(name)
    if old and (not old:IsA("Folder") or old:GetAttribute(OWNER) ~= true) then
        error("Refusing to replace unowned object: " .. old:GetFullName())
    end
    if not old then
        old = Instance.new("Folder")
        old.Name = name
        old:SetAttribute(OWNER, true)
        old.Parent = parent
    else
        for _, child in ipairs(old:GetChildren()) do child:Destroy() end
    end
    return old :: Folder
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3,
    material: Enum.Material?, shape: Enum.PartType?, collidable: boolean?)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.CanCollide = collidable == true
    p.CanTouch, p.CanQuery = false, false
    p.CastShadow = true
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function localPart(parent: Instance, frame: CFrame, name: string, size: Vector3,
    x: number, y: number, z: number, color: Color3, material: Enum.Material?, shape: Enum.PartType?)
    return part(parent, name, size, frame * CFrame.new(x, y, z), color, material, shape, false)
end

local function addLight(parent: Instance, frame: CFrame, x: number, y: number, z: number, range: number)
    local housing = localPart(parent, frame, "Warm Recessed Ceiling Light",
        Vector3.new(1.15, 0.22, 1.15), x, y, z, C.Gold, Enum.Material.Metal)
    local lens = localPart(parent, frame, "Frosted Warm Light Lens",
        Vector3.new(0.82, 0.12, 0.82), x, y - 0.13, z, C.Cream, Enum.Material.Glass)
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range = C.Cream, 0.7, range
    light.Shadows = true
    light.Parent = lens
    return housing
end

local function buildRoomShell(model: Model, volume: BasePart, detail: Folder, kind: string)
    local door = model:FindFirstChild("Door", true)
    if not (door and door:IsA("BasePart")) then
        door = model:FindFirstChild("Chocolate Shop Door Leaf", true)
    end
    local center = volume.Position
    local direction = door and (door :: BasePart).Position or (center + Vector3.new(0, 0, -1))
    local frame = CFrame.lookAt(center, Vector3.new(direction.X, center.Y, direction.Z))
    local width, height, depth = volume.Size.X, volume.Size.Y, volume.Size.Z
    local bottom = center.Y - height / 2 + 0.25
    local top = center.Y + height / 2 - 0.35
    local wallHeight = top - bottom
    local floorY = bottom + 0.08
    local wall = kind == "home" and C.Milk or C.Cocoa

    -- Keep the original volume as a named reference, but reveal the walk-in room shell.
    volume.Transparency = 1
    volume.CanCollide = false
    volume.CanTouch = false
    volume.CanQuery = false
    volume:SetAttribute("ChocoChaosInteriorVolumeHidden", true)
    if door and door:IsA("BasePart") then
        door.CanCollide = false
        door.CanTouch = false
        door.CanQuery = false
    end

    part(detail, "Interior Floor - Warm Oak Planks",
        Vector3.new(width - 1.2, 0.24, depth - 1.2),
        frame * CFrame.new(0, floorY, 0), C.Wood, Enum.Material.WoodPlanks, nil, true)
    part(detail, "Interior Floor Border - Brass Inlay",
        Vector3.new(width - 1.4, 0.08, 0.22),
        frame * CFrame.new(0, floorY + 0.16, -depth / 2 + 0.8), C.Gold, Enum.Material.Metal)
    part(detail, "Interior Rear Wall",
        Vector3.new(width, wallHeight, 0.8),
        frame * CFrame.new(0, bottom + wallHeight / 2, depth / 2 - 0.4), wall, Enum.Material.SmoothPlastic, nil, true)
    for side = -1, 1, 2 do
        part(detail, "Interior Side Wall",
            Vector3.new(0.8, wallHeight, depth),
            frame * CFrame.new(side * (width / 2 - 0.4), bottom + wallHeight / 2, 0), wall, Enum.Material.SmoothPlastic, nil, true)
    end
    part(detail, "Interior Ceiling",
        Vector3.new(width - 0.8, 0.45, depth - 0.8),
        frame * CFrame.new(0, top - 0.22, 0), C.Dark, Enum.Material.WoodPlanks)

    -- A cutaway front wall keeps the door and two window bays open so the room is visible.
    local frontZ = -depth / 2 + 0.25
    local openings = {
        {x = -width * 0.28, half = math.min(3.0, width * 0.095), low = bottom + 5.2, high = bottom + 10.5, window = true},
        {x = 0, half = 3.35, low = bottom, high = bottom + 9.2, window = false},
        {x = width * 0.28, half = math.min(3.0, width * 0.095), low = bottom + 5.2, high = bottom + 10.5, window = true},
    }
    local boundaries = {-width / 2 + 0.2}
    for _, opening in ipairs(openings) do
        table.insert(boundaries, opening.x - opening.half)
        table.insert(boundaries, opening.x + opening.half)
    end
    table.insert(boundaries, width / 2 - 0.2)
    table.sort(boundaries)
    for i = 1, #boundaries - 1 do
        local x1, x2 = boundaries[i], boundaries[i + 1]
        if x2 - x1 > 0.05 then
            part(detail, "Front Wall Pier",
                Vector3.new(x2 - x1, wallHeight, 0.8),
                frame * CFrame.new((x1 + x2) / 2, bottom + wallHeight / 2, frontZ), wall, Enum.Material.SmoothPlastic, nil, true)
        end
    end
    -- Solid lower/upper courses around the window openings; the doorway remains open.
    for _, opening in ipairs(openings) do
        if opening.window then
            local lowerH = opening.low - bottom
            local upperH = top - opening.high
            if lowerH > 0.1 then
                part(detail, "Window Lower Sill Wall",
                    Vector3.new(opening.half * 2, lowerH, 0.8),
                    frame * CFrame.new(opening.x, bottom + lowerH / 2, frontZ), wall, Enum.Material.SmoothPlastic, nil, true)
            end
            if upperH > 0.1 then
                part(detail, "Window Upper Header Wall",
                    Vector3.new(opening.half * 2, upperH, 0.8),
                    frame * CFrame.new(opening.x, opening.high + upperH / 2, frontZ), wall, Enum.Material.SmoothPlastic, nil, true)
            end
            local glass = localPart(detail, frame, "Clear Front Window Glass",
                Vector3.new(opening.half * 2 - 0.25, opening.high - opening.low - 0.25, 0.12),
                opening.x, (opening.low + opening.high) / 2, frontZ + 0.08, C.Glass, Enum.Material.Glass)
            glass.Transparency, glass.Reflectance = 0.42, 0.08
            for side = -1, 1, 2 do
                localPart(detail, frame, "Window Brass Vertical Mullion",
                    Vector3.new(0.12, opening.high - opening.low, 0.16),
                    opening.x + side * (opening.half - 0.12), (opening.low + opening.high) / 2, frontZ - 0.02, C.Gold, Enum.Material.Metal)
            end
            localPart(detail, frame, "Window Brass Sill",
                Vector3.new(opening.half * 2 + 0.5, 0.18, 0.55),
                opening.x, opening.low, frontZ - 0.18, C.Gold, Enum.Material.Metal)
        end
    end

    -- Interior skirting, timber ceiling beams, and soft ambient fixtures.
    for side = -1, 1, 2 do
        localPart(detail, frame, "Oak Wall Skirting",
            Vector3.new(0.25, 0.65, depth - 1.8), side * (width / 2 - 0.7), bottom + 0.35, 0, C.Dark, Enum.Material.WoodPlanks)
        localPart(detail, frame, "Ceiling Cross Beam",
            Vector3.new(width - 2, 0.55, 0.65), 0, top - 0.75, side * (depth * 0.28), C.Wood, Enum.Material.Wood)
    end
    addLight(detail, frame, -width * 0.23, top - 0.55, -depth * 0.18, 15)
    addLight(detail, frame, width * 0.23, top - 0.55, depth * 0.18, 15)
    return frame, floorY + 0.18, width, depth
end

local homePalette = {
    {accent = C.Pink, rug = Color3.fromRGB(164, 90, 102), wood = Color3.fromRGB(126, 80, 54)},
    {accent = C.Mint, rug = Color3.fromRGB(82, 129, 105), wood = Color3.fromRGB(108, 74, 54)},
    {accent = C.Blue, rug = Color3.fromRGB(79, 109, 143), wood = Color3.fromRGB(136, 91, 60)},
    {accent = C.Gold, rug = Color3.fromRGB(148, 107, 62), wood = Color3.fromRGB(103, 68, 49)},
}
local function furnishHome(house: Model, index: number)
    local volume = house:FindFirstChild("House Volume")
    if not (volume and volume:IsA("BasePart")) then return false end
    local detail = ownedFolder(house, "ChocoChaos Detailed Interior")
    local frame, floorY, width, depth = buildRoomShell(house, volume, detail, "home")
    local palette = homePalette[((index - 1) % #homePalette) + 1]
    local front = -depth * 0.25
    local back = depth * 0.23

    -- Layered living-room rug and a low sofa with arms, cushions and a coffee table.
    localPart(detail, frame, "Living Room Woven Rug",
        Vector3.new(width * 0.48, 0.08, depth * 0.34), 0, floorY + 0.06, front, palette.rug, Enum.Material.Fabric)
    localPart(detail, frame, "Living Room Sofa Base",
        Vector3.new(11, 1.5, 3.2), -5.7, floorY + 1.0, front - 1.2, palette.wood, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Living Room Sofa Back",
        Vector3.new(11, 3.2, 0.8), -5.7, floorY + 2.5, front + 0.1, C.Cocoa, Enum.Material.Fabric)
    for seat = -1, 1 do
        localPart(detail, frame, "Sofa Seat Cushion",
            Vector3.new(3.2, 0.55, 2.5), -5.7 + seat * 3.45, floorY + 2.0, front - 1.35, palette.accent, Enum.Material.Fabric)
    end
    for side = -1, 1, 2 do
        localPart(detail, frame, "Sofa Arm",
            Vector3.new(0.9, 2.0, 3.0), -5.7 + side * 5.4, floorY + 1.8, front - 1.2, palette.wood, Enum.Material.Wood)
    end
    localPart(detail, frame, "Coffee Table Lower Shelf",
        Vector3.new(6.5, 0.25, 3.2), 4.1, floorY + 0.8, front - 1.0, C.Dark, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Coffee Table Top",
        Vector3.new(7.0, 0.45, 3.7), 4.1, floorY + 1.45, front - 1.0, C.Wood, Enum.Material.WoodPlanks)
    for x = -1, 1, 2 do
        for z = -1, 1, 2 do
            localPart(detail, frame, "Coffee Table Brass Foot",
                Vector3.new(0.28, 1.2, 0.28), 4.1 + x * 2.8, floorY + 0.6, front - 1.0 + z * 1.35, C.Gold, Enum.Material.Metal)
        end
    end
    localPart(detail, frame, "Decorative Chocolate Bowl",
        Vector3.new(1.25, 0.45, 1.25), 4.1, floorY + 1.9, front - 1.0, C.Pink, Enum.Material.SmoothPlastic, Enum.PartType.Ball)

    -- Bedroom: raised bed frame, mattress, quilt, pillows and a bedside cabinet.
    localPart(detail, frame, "Bedroom Area Rug",
        Vector3.new(12, 0.08, 8), -7.0, floorY + 0.06, back, C.Cream, Enum.Material.Fabric)
    localPart(detail, frame, "Solid Timber Bed Frame",
        Vector3.new(8.8, 1.1, 10.5), -7.0, floorY + 0.75, back, C.Dark, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Soft Mattress",
        Vector3.new(8.2, 0.7, 9.8), -7.0, floorY + 1.55, back, C.Cream, Enum.Material.Fabric)
    localPart(detail, frame, "Folded Accent Quilt",
        Vector3.new(8.0, 0.3, 5.8), -7.0, floorY + 2.05, back + 1.8, palette.accent, Enum.Material.Fabric)
    for pillow = -1, 1, 2 do
        localPart(detail, frame, "Bed Pillow",
            Vector3.new(3.0, 0.5, 1.8), -7.0 + pillow * 2.0, floorY + 2.05, back - 3.4, C.Cream, Enum.Material.Fabric)
    end
    localPart(detail, frame, "Bedside Cabinet",
        Vector3.new(3.0, 3.1, 3.0), -13.0, floorY + 1.55, back - 2.6, palette.wood, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Bedside Drawer Pull",
        Vector3.new(0.65, 0.18, 0.16), -13.0, floorY + 1.7, back - 4.15, C.Gold, Enum.Material.Metal)
    local lamp = localPart(detail, frame, "Bedside Cocoa Lamp",
        Vector3.new(0.9, 1.2, 0.9), -13.0, floorY + 3.7, back - 2.6, C.Cream, Enum.Material.Glass, Enum.PartType.Ball)
    local lampLight = Instance.new("PointLight")
    lampLight.Color, lampLight.Brightness, lampLight.Range = C.Cream, 0.55, 9
    lampLight.Parent = lamp

    -- Compact kitchenette with cabinets, sink, brass tap, tiled backsplash and dining nook.
    localPart(detail, frame, "Kitchen Lower Cabinet Run",
        Vector3.new(10.5, 3.0, 2.6), 9.1, floorY + 1.55, back + 4.2, C.Wood, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Kitchen Stone Countertop",
        Vector3.new(11.0, 0.38, 3.0), 9.1, floorY + 3.25, back + 4.2, C.Stone, Enum.Material.Marble)
    localPart(detail, frame, "Kitchen Upper Cabinet",
        Vector3.new(10.0, 3.0, 1.4), 9.1, floorY + 6.2, back + 5.2, C.Cocoa, Enum.Material.WoodPlanks)
    localPart(detail, frame, "Kitchen Backsplash",
        Vector3.new(10.0, 2.0, 0.18), 9.1, floorY + 4.7, back + 5.0, C.Cream, Enum.Material.Tile)
    localPart(detail, frame, "Inset Kitchen Sink",
        Vector3.new(2.5, 0.16, 1.7), 7.0, floorY + 3.48, back + 4.2, C.Dark, Enum.Material.Metal)
    localPart(detail, frame, "Sink Brass Tap Stem",
        Vector3.new(0.22, 1.0, 0.22), 7.0, floorY + 4.0, back + 5.1, C.Gold, Enum.Material.Metal)
    localPart(detail, frame, "Dining Table",
        Vector3.new(5.2, 0.45, 4.2), 7.0, floorY + 2.4, front + 4.0, palette.wood, Enum.Material.WoodPlanks)
    for side = -1, 1, 2 do
        localPart(detail, frame, "Dining Chair Seat",
            Vector3.new(2.0, 0.35, 2.0), 7.0 + side * 4.0, floorY + 1.25, front + 4.0, C.Wood, Enum.Material.WoodPlanks)
        localPart(detail, frame, "Dining Chair Back",
            Vector3.new(2.0, 2.0, 0.35), 7.0 + side * 4.0, floorY + 2.2, front + 5.0, C.Cocoa, Enum.Material.Wood)
    end
    -- Wall art and a compact bookcase give each home a lived-in finish.
    localPart(detail, frame, "Framed Family Picture",
        Vector3.new(4.0, 3.0, 0.22), 5.0, floorY + 7.2, -depth / 2 + 0.7, palette.accent, Enum.Material.Wood)
    localPart(detail, frame, "Bookcase Cabinet",
        Vector3.new(3.2, 7.0, 2.0), 0, floorY + 3.7, depth / 2 - 2.4, C.Dark, Enum.Material.WoodPlanks)
    for shelf = 1, 3 do
        localPart(detail, frame, "Bookcase Shelf",
            Vector3.new(3.0, 0.18, 1.8), 0, floorY + 1.6 + shelf * 1.55, depth / 2 - 2.4, C.Gold, Enum.Material.Wood)
        for book = 1, 3 do
            localPart(detail, frame, "Colourful Book Spine",
                Vector3.new(0.55, 1.0, 1.2), -1.0 + book * 0.72, floorY + 2.1 + shelf * 1.55, depth / 2 - 2.4, book % 2 == 0 and C.Pink or C.Mint, Enum.Material.SmoothPlastic)
        end
    end
    return true
end

local function furnishShop(shop: Model, kind: string)
    local volume = shop:FindFirstChild("Main Volume")
    local detail = ownedFolder(shop, "ChocoChaos Shop Interior Craftsmanship")
    if volume and volume:IsA("BasePart") then
        local frame, floorY, width, depth = buildRoomShell(shop, volume, detail, "shop")
        local counterZ = depth * 0.12
        local counterColor = kind == "healing" and C.Mint or (kind == "weapons" and C.Dark or C.Cocoa)
        local accent = kind == "healing" and C.Mint or (kind == "weapons" and C.Blue or C.Gold)
        -- Long service island with layered top, front panels, brass feet and register.
        localPart(detail, frame, "Shop Service Counter Base",
            Vector3.new(width * 0.58, 3.0, 4.2), 0, floorY + 1.6, counterZ, counterColor, Enum.Material.WoodPlanks)
        localPart(detail, frame, "Shop Stone Service Countertop",
            Vector3.new(width * 0.6, 0.45, 4.7), 0, floorY + 3.35, counterZ, C.Stone, Enum.Material.Marble)
        for side = -1, 1, 2 do
            localPart(detail, frame, "Counter Brass Corner Inlay",
                Vector3.new(0.12, 2.7, 0.14), side * width * 0.28, floorY + 1.65, counterZ - 2.12, C.Gold, Enum.Material.Metal)
        end
        localPart(detail, frame, "Brass Shop Bell",
            Vector3.new(0.65, 0.45, 0.65), width * 0.22, floorY + 3.85, counterZ - 0.7, C.Gold, Enum.Material.Metal, Enum.PartType.Ball)
        localPart(detail, frame, "Shop Register Base",
            Vector3.new(2.0, 1.0, 1.5), -width * 0.2, floorY + 4.0, counterZ, C.Dark, Enum.Material.Metal)
        localPart(detail, frame, "Shop Register Screen",
            Vector3.new(1.7, 1.0, 0.18), -width * 0.2, floorY + 4.55, counterZ - 0.7, C.Glass, Enum.Material.Glass)

        -- Three-dimensional display cabinetry along both side walls.
        for side = -1, 1, 2 do
            local x = side * (width * 0.36)
            localPart(detail, frame, "Display Cabinet Timber Back",
                Vector3.new(2.2, 7.0, depth * 0.58), x, floorY + 3.8, 0, C.Dark, Enum.Material.WoodPlanks)
            for level = 1, 3 do
                localPart(detail, frame, "Display Cabinet Glass Shelf",
                    Vector3.new(3.0, 0.22, depth * 0.52), x - side * 0.15, floorY + 1.7 + level * 1.65, 0, C.Glass, Enum.Material.Glass)
                for slot = 1, 3 do
                    local z = -depth * 0.2 + slot * depth * 0.13
                    local itemColor = kind == "healing" and (slot % 2 == 0 and C.Mint or C.Pink)
                        or (kind == "weapons" and (slot % 2 == 0 and C.Blue or C.Gold) or C.Gold)
                    localPart(detail, frame, "Shop Display Product Plinth",
                        Vector3.new(1.2, 0.32, 1.2), x - side * 0.32, floorY + 1.85 + level * 1.65, z, itemColor, Enum.Material.Marble)
                end
            end
            for post = -1, 1, 2 do
                localPart(detail, frame, "Cabinet Brass Upright",
                    Vector3.new(0.18, 7.4, 0.18), x - side * 1.2, floorY + 3.9, post * (depth * 0.27), C.Gold, Enum.Material.Metal)
            end
        end
        -- Ceiling track lights and a wall-mounted category plaque.
        for light = -1, 1 do
            addLight(detail, frame, light * width * 0.22, floorY + 12.0, -depth * 0.12, 18)
        end
        local plaque = localPart(detail, frame, "Shop Category Plaque",
            Vector3.new(width * 0.32, 2.0, 0.25), 0, floorY + 8.6, depth / 2 - 0.8, accent, Enum.Material.WoodPlanks)
        local gui = Instance.new("SurfaceGui")
        gui.Face, gui.Parent = Enum.NormalId.Front, plaque
        local label = Instance.new("TextLabel")
        label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
        label.Text = kind == "healing" and "HEALING & SUPPLIES" or "GUNS & EQUIPMENT"
        label.TextColor3, label.Font, label.TextScaled = C.Cream, Enum.Font.GothamBlack, true
        label.Parent = gui
    else
        -- Chocolate Shop already has a functional open-front shell and production stations.
        -- Only add a trim/light/detail layer around the existing fixtures; never replace them.
        local upgrade = shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
        local fixtures = upgrade and upgrade:FindFirstChild("Interior Fixtures")
        if fixtures then
            local width = 76
            for _, fixture in ipairs(fixtures:GetChildren()) do
                if fixture:IsA("BasePart") and (string.find(fixture.Name, "Base") or string.find(fixture.Name, "Counter")) then
                    local cf, size = fixture.CFrame, fixture.Size
                    localPart(detail, cf, "Fixture Brass Front Trim",
                        Vector3.new(math.max(1, size.X * 0.9), 0.14, 0.12), 0, size.Y * 0.5 + 0.08, -size.Z * 0.51, C.Gold, Enum.Material.Metal)
                end
            end
            for x = -24, 24, 24 do
                local lamp = part(detail, "Chocolate Shop Pendant Light",
                    Vector3.new(1.0, 1.6, 1.0), CFrame.new(x, 14, -192), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
                local light = Instance.new("PointLight")
                light.Color, light.Brightness, light.Range = C.Cream, 0.8, 20
                light.Parent = lamp
            end
        end
    end
    return true
end

local homeCount = 0
for index, house in ipairs(homes:GetChildren()) do
    if house:IsA("Model") and furnishHome(house, index) then
        homeCount += 1
    end
end

local shopCount = 0
for _, name in ipairs({"Chocolate Shop", "Gun and Weapons Shop", "Healing Shop"}) do
    local shop = town:FindFirstChild(name)
    if shop and shop:IsA("Model") then
        local kind = name == "Healing Shop" and "healing" or (name == "Gun and Weapons Shop" and "weapons" or "chocolate")
        if furnishShop(shop, kind) then shopCount += 1 end
    end
end

-- Small environmental finish pass: preserve the road and its width; add only inset
-- paving markers, drain covers and low decorative edge stones in the existing avenue.
local environment = ownedFolder(town, "ChocoChaos Town Environmental Craftsmanship")
local road = town:FindFirstChild("Main Road")
if road and road:IsA("BasePart") then
    local y = road.Position.Y + road.Size.Y / 2 + 0.07
    local length = road.Size.Z
    for index = 1, 12 do
        local z = road.Position.Z - length * 0.44 + (index - 1) * length * 0.08
        for side = -1, 1, 2 do
            local drain = part(environment, "Inset Road Drain Grate",
                Vector3.new(1.8, 0.08, 1.0), CFrame.new(road.Position.X + side * (road.Size.X * 0.39), y, z),
                C.Dark, Enum.Material.Metal)
            for stripe = -1, 1 do
                part(environment, "Drain Grate Slot",
                    Vector3.new(0.08, 0.04, 0.72), drain.CFrame * CFrame.new(stripe * 0.42, 0.06, 0),
                    C.Gold, Enum.Material.Metal)
            end
        end
    end
end

print(string.format("[CHOCO] Town interior craftsmanship pass complete: %d furnished homes, %d shop interiors, map dressing refreshed. Visual-only; no gameplay tests run.", homeCount, shopCount))
