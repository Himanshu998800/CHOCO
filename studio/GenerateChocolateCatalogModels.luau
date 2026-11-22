-- CHOCO CHAOS — 100 fully 3D chocolate catalog model generator.
-- Run in Roblox Studio Edit mode after Rojo/Codex syncs src/shared.
-- Idempotent: generated models are refreshed; custom models with the same ID are preserved.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared"):WaitForChild("Config"):WaitForChild("ChocolateCatalogConfig"))

local PALETTES = {
    {Base = Color3.fromRGB(91, 48, 34), Dark = Color3.fromRGB(48, 25, 22), Cream = Color3.fromRGB(238, 205, 157), Accent = Color3.fromRGB(224, 155, 76)},
    {Base = Color3.fromRGB(132, 77, 52), Dark = Color3.fromRGB(73, 39, 31), Cream = Color3.fromRGB(255, 226, 184), Accent = Color3.fromRGB(246, 187, 103)},
    {Base = Color3.fromRGB(236, 222, 196), Dark = Color3.fromRGB(173, 142, 112), Cream = Color3.fromRGB(255, 246, 225), Accent = Color3.fromRGB(211, 173, 132)},
    {Base = Color3.fromRGB(160, 65, 91), Dark = Color3.fromRGB(86, 34, 57), Cream = Color3.fromRGB(255, 211, 218), Accent = Color3.fromRGB(242, 143, 164)},
    {Base = Color3.fromRGB(192, 123, 54), Dark = Color3.fromRGB(96, 55, 28), Cream = Color3.fromRGB(255, 222, 164), Accent = Color3.fromRGB(255, 190, 91)},
    {Base = Color3.fromRGB(93, 133, 91), Dark = Color3.fromRGB(42, 75, 54), Cream = Color3.fromRGB(218, 239, 195), Accent = Color3.fromRGB(168, 211, 128)},
    {Base = Color3.fromRGB(112, 143, 174), Dark = Color3.fromRGB(47, 69, 99), Cream = Color3.fromRGB(220, 237, 255), Accent = Color3.fromRGB(160, 205, 240)},
    {Base = Color3.fromRGB(180, 126, 99), Dark = Color3.fromRGB(88, 51, 43), Cream = Color3.fromRGB(250, 225, 199), Accent = Color3.fromRGB(232, 177, 125)},
}

local function folder(name)
    local found = ServerStorage:FindFirstChild(name)
    if found then return found end
    local created = Instance.new("Folder")
    created.Name = name
    created.Parent = ServerStorage
    return created
end

local function makePart(model, name, size, cf, color, shape, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Shape = shape or Enum.PartType.Block
    p.Material = material or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = model
    return p
end

local function createChocolate(parent, entry, index)
    local existing = parent:FindFirstChild(entry.Id)
    if existing and existing:GetAttribute("ChocoChaosGeneratedChocolate") ~= true then
        warn("[ChocoChaos] Preserving custom chocolate model:", entry.Id)
        return false
    end
    if existing then existing:Destroy() end

    local palette = PALETTES[((index - 1) % #PALETTES) + 1]
    local style = (index - 1) % 10
    local model = Instance.new("Model")
    model.Name = entry.Id
    model:SetAttribute("ChocoChaosGeneratedChocolate", true)
    model:SetAttribute("CatalogId", entry.Id)
    model:SetAttribute("DisplayName", entry.Name)
    model:SetAttribute("CatalogIndex", index)
    model:SetAttribute("VisualOnlyUntilProductionConfig", true)
    model.Parent = parent

    local base
    local function add(name, size, offset, color, shape, material, rotation)
        local cf = CFrame.new(offset) * (rotation or CFrame.identity)
        local p = makePart(model, name, size, cf, color, shape, material)
        if not base then base = p end
        return p
    end

    -- Ten distinct confection silhouettes, each recolored and decorated across the 100-item catalog.
    if style == 0 then
        add("Chocolate Slab", Vector3.new(2.5, 0.42, 1.35), Vector3.new(0, 0.35, 0), palette.Base)
        for x = -1, 1 do for z = -1, 1 do
            add("Molded Segment", Vector3.new(0.68, 0.12, 0.36), Vector3.new(x * 0.72, 0.62, z * 0.36), palette.Accent)
        end end
    elseif style == 1 then
        add("Truffle Body", Vector3.new(1.45, 1.25, 1.45), Vector3.new(0, 0.78, 0), palette.Base, Enum.PartType.Ball)
        add("Ganache Crown", Vector3.new(0.92, 0.25, 0.92), Vector3.new(0, 1.35, 0), palette.Dark, Enum.PartType.Ball)
    elseif style == 2 then
        add("Bonbon Shell", Vector3.new(1.75, 0.85, 1.2), Vector3.new(0, 0.65, 0), palette.Base, Enum.PartType.Ball)
        add("Cream Center", Vector3.new(0.92, 0.28, 0.72), Vector3.new(0, 1.02, -0.02), palette.Cream, Enum.PartType.Ball)
    elseif style == 3 then
        add("Wafer Base", Vector3.new(2.2, 0.35, 1.2), Vector3.new(0, 0.3, 0), palette.Accent)
        add("Chocolate Layer", Vector3.new(2.05, 0.32, 1.12), Vector3.new(0, 0.62, 0), palette.Base)
        add("Cream Layer", Vector3.new(1.9, 0.18, 1.0), Vector3.new(0, 0.86, 0), palette.Cream)
        add("Top Wafer", Vector3.new(2.0, 0.24, 1.1), Vector3.new(0, 1.08, 0), palette.Accent)
    elseif style == 4 then
        add("Cocoa Dome", Vector3.new(1.7, 1.2, 1.7), Vector3.new(0, 0.7, 0), palette.Base, Enum.PartType.Ball)
        for side = -1, 1, 2 do add("Chocolate Drip", Vector3.new(0.26, 0.65, 0.3), Vector3.new(side * 0.62, 0.35, -0.1), palette.Dark, Enum.PartType.Ball) end
    elseif style == 5 then
        add("Candy Lollipop", Vector3.new(1.25, 1.25, 0.42), Vector3.new(0, 1.15, 0), palette.Base, Enum.PartType.Ball)
        add("Lollipop Stick", Vector3.new(0.16, 1.55, 0.16), Vector3.new(0, 0.28, 0), palette.Cream, Enum.PartType.Cylinder)
        for ring = 1, 3 do add("Swirl Dot " .. ring, Vector3.new(0.2, 0.2, 0.2), Vector3.new((ring - 2) * 0.35, 1.45, -0.25), palette.Accent, Enum.PartType.Ball) end
    elseif style == 6 then
        add("Chocolate Ring", Vector3.new(1.8, 0.48, 1.8), Vector3.new(0, 0.52, 0), palette.Base, Enum.PartType.Cylinder)
        add("Frosting Center", Vector3.new(0.9, 0.16, 0.9), Vector3.new(0, 0.82, 0), palette.Cream, Enum.PartType.Cylinder)
        add("Candy Topper", Vector3.new(0.42, 0.3, 0.42), Vector3.new(0, 1.02, 0), palette.Accent, Enum.PartType.Ball)
    elseif style == 7 then
        add("Praline Cube", Vector3.new(1.45, 1.05, 1.45), Vector3.new(0, 0.62, 0), palette.Base)
        for x = -1, 1 do add("Nut Piece " .. (x + 2), Vector3.new(0.34, 0.22, 0.34), Vector3.new(x * 0.42, 1.2, -0.2), palette.Accent, Enum.PartType.Ball) end
    elseif style == 8 then
        add("Cocoa Pyramid", Vector3.new(1.8, 1.45, 1.8), Vector3.new(0, 0.78, 0), palette.Base, Enum.PartType.Wedge)
        add("Sugar Peak", Vector3.new(0.62, 0.45, 0.62), Vector3.new(0, 1.58, 0), palette.Cream, Enum.PartType.Ball)
    else
        add("Chocolate Cluster", Vector3.new(0.95, 0.95, 0.95), Vector3.new(0, 0.7, 0), palette.Base, Enum.PartType.Ball)
        for n = 1, 6 do
            local angle = (math.pi * 2 * n) / 6
            add("Cluster Bonbon " .. n, Vector3.new(0.72, 0.72, 0.72), Vector3.new(math.cos(angle) * 0.72, 0.58 + (n % 2) * 0.22, math.sin(angle) * 0.72), palette.Accent, Enum.PartType.Ball)
        end
    end

    -- Distinct decorative finish: wafer sticks, nuts, sugar pearls and drizzle rails.
    for n = 1, 3 do
        local x = (n - 2) * 0.42
        add("Sugar Pearl " .. n, Vector3.new(0.18, 0.18, 0.18), Vector3.new(x, 1.55 + ((n + index) % 2) * 0.12, 0.25), palette.Cream, Enum.PartType.Ball)
    end
    if index % 2 == 0 then
        for side = -1, 1, 2 do
            add("Drizzle Stripe " .. side, Vector3.new(0.12, 0.72, 0.12), Vector3.new(side * 0.32, 1.15, -0.3), palette.Dark, Enum.PartType.Cylinder)
        end
    else
        add("Wafer Garnish", Vector3.new(0.2, 1.1, 0.2), Vector3.new(0.68, 1.1, 0.25), palette.Accent, Enum.PartType.Cylinder, Enum.Material.Wood)
    end

    model.PrimaryPart = base
    model:PivotTo(CFrame.new(0, 0, 0))
    return true
end

local catalog = folder("ChocoChaosChocolateCatalog")
local generated, preserved = 0, 0
for index, entry in ipairs(config.Chocolates) do
    if createChocolate(catalog, entry, index) then generated += 1 else preserved += 1 end
end
print(string.format("[ChocoChaos] Chocolate catalog ready: %d generated, %d custom preserved, %d configured.", generated, preserved, #config.Chocolates))
