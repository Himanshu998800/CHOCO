-- CHOCO CHAOS — additive carry, consumable, ammo and salvage 3D asset generator.
-- Run in Roblox Studio Edit mode AFTER syncing the Rojo source tree.
-- This generator does not replace the town/map or touch custom assets.
-- It creates real Roblox Tool/Model geometry in ServerStorage and salvage props in NPC homes.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local config = shared:WaitForChild("Config")
local carryConfig = require(config:WaitForChild("CarryConfig"))
local consumableConfig = require(config:WaitForChild("ConsumableConfig"))

local C = {
	Dark = Color3.fromRGB(54, 34, 30),
	Cocoa = Color3.fromRGB(111, 66, 48),
	Milk = Color3.fromRGB(188, 133, 91),
	Cream = Color3.fromRGB(255, 231, 192),
	Gold = Color3.fromRGB(231, 183, 105),
	Mint = Color3.fromRGB(111, 190, 157),
	Blue = Color3.fromRGB(104, 157, 204),
	Red = Color3.fromRGB(203, 93, 88),
	Purple = Color3.fromRGB(150, 112, 183),
	Metal = Color3.fromRGB(139, 151, 157),
	Wood = Color3.fromRGB(137, 88, 55),
}

local function folder(parent, name)
	local found = parent:FindFirstChild(name)
	if found and found:IsA("Folder") then return found end
	if found then found:Destroy() end
	local created = Instance.new("Folder")
	created.Name = name
	created.Parent = parent
	return created
end

local function clearGenerated(parent, name, attribute)
	local found = parent:FindFirstChild(name)
	if found then
		if found:GetAttribute(attribute) == true then
			found:Destroy()
		else
			warn("[ChocoChaos] Preserving custom model:", name)
			return false
		end
	end
	return true
end

local function part(parent, name, size, cf, color, material, shape, anchored, collide, rotation)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf * (rotation or CFrame.identity)
	p.Color, p.Material, p.Shape = color, material or Enum.Material.SmoothPlastic, shape or Enum.PartType.Block
	p.Anchored, p.Massless = anchored == true, anchored ~= true
	p.CanCollide, p.CanTouch, p.CanQuery = collide == true, false, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CastShadow = true
	p.Parent = parent
	return p
end

local function weld(host, item)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = host, item, item
	return item
end

local function toolPart(tool, handle, name, size, offset, color, material, shape)
	local p = part(tool, name, size, handle.CFrame * CFrame.new(offset), color, material, shape, false, false)
	weld(handle, p)
	return p
end

local function makeSackTool(parent, name, vacuum)
	if not clearGenerated(parent, name, "ChocoChaosGeneratedCarryTool") then return nil end
	local tool = Instance.new("Tool")
	tool.Name = name
	tool.ToolTip = vacuum and "Vacuum Bag • captures up to 15 eligible zombies" or "Starter Sack • separate 6-slot storage"
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute("ChocoChaosGeneratedCarryTool", true)
	tool:SetAttribute("EquipmentType", vacuum and "VacuumBag" or "Sack")
	if not vacuum then tool:SetAttribute("SackCapacity", carryConfig.StarterSackCapacity) end
	if vacuum then tool:SetAttribute("VacuumCapacity", carryConfig.VacuumBagCapacity) end
	tool:SetAttribute("VisualOnlyUntilCarryService", false)
	tool.Parent = parent

	local handle = part(tool, "Handle", vacuum and Vector3.new(1.45, 1.8, 0.95) or Vector3.new(1.35, 1.55, 0.75),
		CFrame.new(), vacuum and C.Metal or C.Cocoa, Enum.Material.Fabric, Enum.PartType.Block, false, false)
	handle.Massless = false
	tool.Grip = CFrame.new(0, -0.45, -0.65) * CFrame.Angles(math.rad(-8), 0, 0)

	if vacuum then
		toolPart(tool, handle, "Vacuum Tank", Vector3.new(1.15, 1.25, 0.42), Vector3.new(0, 0.05, 0.55), C.Blue, Enum.Material.Metal)
		toolPart(tool, handle, "Vacuum Tank Window", Vector3.new(0.68, 0.76, 0.12), Vector3.new(0, 0.08, 0.79), C.Mint, Enum.Material.Glass)
		toolPart(tool, handle, "Vacuum Top Cap", Vector3.new(0.7, 0.2, 0.7), Vector3.new(0, 0.98, 0.12), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Vacuum Hose Upper", Vector3.new(0.28, 0.28, 1.35), Vector3.new(0.78, 0.15, -0.08), C.Dark, Enum.Material.Rubber, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Vacuum Hose Lower", Vector3.new(0.28, 0.28, 1.15), Vector3.new(0.78, -0.5, -0.72), C.Dark, Enum.Material.Rubber, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Vacuum Nozzle", Vector3.new(0.72, 0.72, 0.85), Vector3.new(0.78, -0.82, -1.42), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Nozzle Intake Glow", Vector3.new(0.56, 0.56, 0.18), Vector3.new(0.78, -0.82, -1.88), C.Mint, Enum.Material.Neon, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Vacuum Side Gauge", Vector3.new(0.42, 0.42, 0.16), Vector3.new(-0.68, 0.35, 0.35), C.Cream, Enum.Material.Glass, Enum.PartType.Ball)
	else
		toolPart(tool, handle, "Sack Folded Top", Vector3.new(1.42, 0.32, 0.82), Vector3.new(0, 0.82, 0), C.Milk, Enum.Material.Fabric)
		toolPart(tool, handle, "Sack Front Patch", Vector3.new(0.82, 0.58, 0.12), Vector3.new(0, 0.1, -0.42), C.Gold, Enum.Material.Fabric)
		toolPart(tool, handle, "Sack Patch Button", Vector3.new(0.2, 0.2, 0.12), Vector3.new(0, 0.12, -0.51), C.Dark, Enum.Material.Metal, Enum.PartType.Ball)
		toolPart(tool, handle, "Sack Left Strap", Vector3.new(0.2, 1.55, 0.22), Vector3.new(-0.48, 0, 0.42), C.Dark, Enum.Material.Fabric)
		toolPart(tool, handle, "Sack Right Strap", Vector3.new(0.2, 1.55, 0.22), Vector3.new(0.48, 0, 0.42), C.Dark, Enum.Material.Fabric)
		toolPart(tool, handle, "Sack Drawstring", Vector3.new(0.12, 0.12, 0.85), Vector3.new(0, 0.72, -0.08), C.Cream, Enum.Material.Fabric)
	end
	return tool
end

local function createPickupModel(parent, id, displayName, color, style)
	if not clearGenerated(parent, id, "ChocoChaosGeneratedItemModel") then return nil end
	local model = Instance.new("Model")
	model.Name = id
	model:SetAttribute("ChocoChaosGeneratedItemModel", true)
	model:SetAttribute("PickupItemId", id)
	model:SetAttribute("DisplayName", displayName)
	model:SetAttribute("VisualOnlyUntilPickupConfigured", true)
	model.Parent = parent
	local base
	local function add(name, size, offset, tint, shape, material)
		local p = part(model, name, size, CFrame.new(offset), tint or color, material or Enum.Material.SmoothPlastic, shape, true, false)
		base = base or p
		return p
	end
	if style == "Roll" then
		add("Rolled Bandage", Vector3.new(1.25, 0.7, 0.7), Vector3.new(0, 0.45, 0), C.Cream, Enum.PartType.Cylinder)
		add("Bandage Cross", Vector3.new(0.2, 0.78, 0.75), Vector3.new(0, 0.47, -0.02), C.Red)
	elseif style == "Kit" then
		add("First Aid Case", Vector3.new(1.45, 0.9, 1.0), Vector3.new(0, 0.5, 0), C.Red)
		add("White Cross Vertical", Vector3.new(0.24, 0.62, 0.12), Vector3.new(0, 0.52, -0.56), C.Cream)
		add("White Cross Horizontal", Vector3.new(0.66, 0.22, 0.12), Vector3.new(0, 0.52, -0.57), C.Cream)
		add("Kit Handle", Vector3.new(0.55, 0.12, 0.16), Vector3.new(0, 1.0, 0), C.Gold)
	elseif style == "Revive" then
		add("Revival Case", Vector3.new(1.4, 0.85, 1.0), Vector3.new(0, 0.48, 0), C.Purple)
		add("Revival Core", Vector3.new(0.55, 0.55, 0.55), Vector3.new(0, 0.98, -0.1), C.Mint, Enum.PartType.Ball, Enum.Material.Neon)
		add("Revival Ring", Vector3.new(1.25, 0.14, 1.25), Vector3.new(0, 0.99, 0), C.Gold, Enum.PartType.Cylinder, Enum.Material.Metal)
	elseif style == "Potion" then
		add("Potion Bottle", Vector3.new(0.8, 1.1, 0.8), Vector3.new(0, 0.62, 0), color, Enum.PartType.Ball, Enum.Material.Glass)
		add("Potion Neck", Vector3.new(0.35, 0.28, 0.35), Vector3.new(0, 1.22, 0), C.Cream)
		add("Potion Cork", Vector3.new(0.4, 0.22, 0.4), Vector3.new(0, 1.45, 0), C.Wood)
		add("Potion Glow", Vector3.new(0.18, 0.18, 0.18), Vector3.new(0.18, 0.68, -0.32), C.Cream, Enum.PartType.Ball, Enum.Material.Neon)
	elseif style == "Ammo" then
		add("Ammo Box Body", Vector3.new(1.7, 1.15, 1.25), Vector3.new(0, 0.62, 0), C.Metal)
		add("Ammo Box Lid", Vector3.new(1.76, 0.2, 1.3), Vector3.new(0, 1.3, 0), C.Gold, Enum.PartType.Block, Enum.Material.Metal)
		add("Ammo Box Front Label", Vector3.new(0.85, 0.42, 0.08), Vector3.new(0, 0.65, -0.67), C.Dark)
		add("Ammo Box Handle", Vector3.new(0.65, 0.15, 0.15), Vector3.new(0, 1.52, 0), C.Dark, Enum.PartType.Block, Enum.Material.Metal)
	else
		add("Supply Crate", Vector3.new(1.5, 1.15, 1.2), Vector3.new(0, 0.6, 0), C.Wood)
	end
	model.PrimaryPart = base
	return model
end

local carryTools = folder(ServerStorage, "ChocoChaosCarryTools")
makeSackTool(carryTools, carryConfig.StarterSackName, false)
makeSackTool(carryTools, "Vacuum Bag", true)

local itemModels = folder(ServerStorage, "ChocoChaosItemModels")
local itemStyles = {
	Bandage = {"Bandage", C.Cream, "Roll"},
	FirstAidKit = {"First Aid Kit", C.Red, "Kit"},
	RevivalKit = {"Revival Kit", C.Purple, "Revive"},
	HealingPotion = {"Healing Potion", C.Red, "Potion"},
	SpeedBoostPotion = {"Speed Boost Potion", C.Blue, "Potion"},
	JumpBoostPotion = {"Jump Boost Potion", C.Mint, "Potion"},
	DamageBoostPotion = {"Damage Boost Potion", C.Gold, "Potion"},
}
for id, entry in pairs(itemStyles) do
	if consumableConfig.Items[id] then createPickupModel(itemModels, id, entry[1], entry[2], entry[3]) end
end
createPickupModel(itemModels, "TurretAmmoBox", "Turret Ammo Box", C.Metal, "Ammo")

local scrapTemplates = folder(ServerStorage, "ChocoChaosSalvageTemplates")
local function createScrapTemplate(id, display, category, yieldAmount, build)
	if not clearGenerated(scrapTemplates, id, "ChocoChaosGeneratedSalvage") then return nil end
	local model = Instance.new("Model")
	model.Name = id
	model:SetAttribute("ChocoChaosGeneratedSalvage", true)
	model:SetAttribute("ScrapId", id)
	model:SetAttribute("DisplayName", display)
	model:SetAttribute("ScrapType", category)
	model:SetAttribute("ScrapYield", yieldAmount)
	model:SetAttribute("Salvageable", true)
	model.Parent = scrapTemplates
	local base = build(model)
	model.PrimaryPart = base
	return model
end

createScrapTemplate("WoodenChair", "Wooden Chair", "Wood", 2, function(m)
	local seat = part(m, "Chair Seat", Vector3.new(2.1, 0.28, 2.0), CFrame.new(0, 1.2, 0), C.Wood, Enum.Material.WoodPlanks, nil, true, true)
	for x = -1, 1, 2 do for z = -1, 1, 2 do part(m, "Chair Leg", Vector3.new(0.22, 1.15, 0.22), CFrame.new(x * 0.82, 0.58, z * 0.76), C.Wood, Enum.Material.WoodPlanks, nil, true, true) end end
	part(m, "Chair Back", Vector3.new(2.1, 1.5, 0.25), CFrame.new(0, 2.0, 0.85), C.Milk, Enum.Material.WoodPlanks, nil, true, true)
	return seat
end)
createScrapTemplate("WoodenTable", "Wooden Table", "Wood", 3, function(m)
	local top = part(m, "Table Top", Vector3.new(3.6, 0.3, 2.6), CFrame.new(0, 1.8, 0), C.Wood, Enum.Material.WoodPlanks, nil, true, true)
	for x = -1, 1, 2 do for z = -1, 1, 2 do part(m, "Table Leg", Vector3.new(0.24, 1.65, 0.24), CFrame.new(x * 1.48, 0.82, z * 1.0), C.Wood, Enum.Material.WoodPlanks, nil, true, true) end end
	return top
end)
createScrapTemplate("WallPainting", "Wall Painting", "Wood", 1, function(m)
	local frame = part(m, "Painting Frame", Vector3.new(2.8, 1.9, 0.22), CFrame.new(0, 2.5, 0), C.Gold, Enum.Material.Wood, nil, true, false)
	part(m, "Canvas", Vector3.new(2.45, 1.55, 0.08), CFrame.new(0, 2.5, -0.16), C.Mint, Enum.Material.SmoothPlastic, nil, true, false)
	part(m, "Chocolate Hills Art", Vector3.new(2.1, 0.48, 0.06), CFrame.new(0, 2.05, -0.22), C.Cocoa, Enum.Material.SmoothPlastic, nil, true, false)
	return frame
end)
createScrapTemplate("MetalCan", "Metal Can", "Metal", 2, function(m)
	local body = part(m, "Metal Can Body", Vector3.new(1.25, 0.85, 0.85), CFrame.new(0, 0.65, 0), C.Metal, Enum.Material.Metal, Enum.PartType.Cylinder, true, true, CFrame.Angles(0, 0, math.rad(90)))
	part(m, "Can Lid", Vector3.new(0.12, 0.9, 0.9), CFrame.new(0, 1.28, 0), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder, true, true, CFrame.Angles(0, 0, math.rad(90)))
	return body
end)
createScrapTemplate("MetalLamp", "Metal Lamp", "Metal", 2, function(m)
	local base = part(m, "Lamp Base", Vector3.new(0.18, 0.9, 0.9), CFrame.new(0, 0.1, 0), C.Metal, Enum.Material.Metal, Enum.PartType.Cylinder, true, true, CFrame.Angles(0, 0, math.rad(90)))
	part(m, "Lamp Stem", Vector3.new(1.45, 0.18, 0.18), CFrame.new(0, 0.9, 0), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder, true, true, CFrame.Angles(0, 0, math.rad(90)))
	part(m, "Lamp Shade", Vector3.new(1.1, 0.55, 1.1), CFrame.new(0, 1.75, 0), C.Cream, Enum.Material.Metal, Enum.PartType.Ball, true, true)
	return base
end)
createScrapTemplate("MetalShelf", "Metal Shelf", "Metal", 3, function(m)
	local base = part(m, "Shelf Base", Vector3.new(3.2, 0.18, 1.0), CFrame.new(0, 0.2, 0), C.Metal, Enum.Material.Metal, nil, true, true)
	for x = -1, 1, 2 do part(m, "Shelf Upright", Vector3.new(0.16, 3.4, 0.16), CFrame.new(x * 1.45, 1.7, 0), C.Metal, Enum.Material.Metal, nil, true, true) end
	for y = 1, 3 do part(m, "Shelf Tray", Vector3.new(3.0, 0.14, 0.9), CFrame.new(0, y * 0.95, 0), C.Gold, Enum.Material.Metal, nil, true, true) end
	return base
end)

local root = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = root and root:FindFirstChild("Town")
local homes = town and town:FindFirstChild("NPC Homes - loot locations")
local placedHomes, placedProps = 0, 0
if homes then
	local homeList = {}
	for _, home in ipairs(homes:GetChildren()) do if home:IsA("Model") then table.insert(homeList, home) end end
	table.sort(homeList, function(a, b) return a.Name < b.Name end)
	for homeIndex, home in ipairs(homeList) do
		local generated = home:FindFirstChild("ChocoChaosSalvageProps")
		if generated and generated:GetAttribute("ChocoChaosGeneratedSalvageFolder") ~= true then
			warn("[ChocoChaos] Preserving custom home salvage folder:", home.Name)
			continue
		end
		if generated then generated:Destroy() end
		generated = Instance.new("Folder")
		generated.Name = "ChocoChaosSalvageProps"
		generated:SetAttribute("ChocoChaosGeneratedSalvageFolder", true)
		generated.Parent = home
		local bounds, size = home:GetBoundingBox()
		local pivot = home:GetPivot()
		local floorPoint = bounds.Position - Vector3.new(0, size.Y / 2, 0)
		local floorY = pivot:PointToObjectSpace(floorPoint).Y + 0.12
		local width = math.max(12, math.min(24, size.X * 0.42))
		local depth = math.max(12, math.min(24, size.Z * 0.42))
		local placements = {
			{"WoodenChair", -width * 0.28, 1.2, -depth * 0.18, floorY},
			{"WoodenTable", width * 0.20, 1.8, -depth * 0.08, floorY},
			{"MetalCan", -width * 0.28, 0.65, depth * 0.28, floorY},
			{"MetalLamp", width * 0.28, 0.1, depth * 0.28, floorY},
			{"MetalShelf", width * 0.25, 0.2, -depth * 0.30, floorY},
			{"WallPainting", 0, 3.2, -depth * 0.46, floorY},
		}
		for _, placement in ipairs(placements) do
			local template = scrapTemplates:FindFirstChild(placement[1])
			if template then
				local clone = template:Clone()
				clone:SetAttribute("ChocoChaosGeneratedSalvage", true)
				clone:SetAttribute("HomeName", home.Name)
				clone:SetAttribute("SalvageClaimed", false)
				clone.Parent = generated
				local localCFrame = CFrame.new(placement[2], placement[5] + placement[3], placement[4])
				clone:PivotTo(pivot * localCFrame)
				local host = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
				if host then
					local prompt = Instance.new("ProximityPrompt")
					prompt.Name, prompt.ActionText = "SalvagePrompt", "Salvage"
					prompt.ObjectText = tostring(clone:GetAttribute("DisplayName")) .. "  •  +" .. tostring(clone:GetAttribute("ScrapYield")) .. " " .. tostring(clone:GetAttribute("ScrapType"))
					prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.6, 9, false
					prompt.Parent = host
				end
				placedProps += 1
			end
		end
		placedHomes += 1
	end
else
	warn("[ChocoChaos] NPC Homes folder unavailable; generated salvage templates only.")
end

-- A small scrapper machine is placed beside the first available workshop.
if town then
	if not clearGenerated(town, "ChocoChaosScrapper", "ChocoChaosGeneratedScrapper") then return end
	local shop = town:FindFirstChild("Crafting Table Shop") or town:FindFirstChild("Crafting Table") or town:FindFirstChild("Chocolate Shop")
	local baseCF = shop and shop:GetPivot() or town:GetPivot()
	local machine = Instance.new("Model")
	machine.Name = "ChocoChaosScrapper"
	machine:SetAttribute("ChocoChaosGeneratedScrapper", true)
	machine.Parent = town
	local base = part(machine, "Scrapper Base", Vector3.new(5.5, 2.2, 4.5), baseCF * CFrame.new(7, 1.1, 0), C.Dark, Enum.Material.Metal, nil, true, true)
	part(machine, "Scrapper Feed Tray", Vector3.new(3.5, 0.25, 2.5), baseCF * CFrame.new(7, 2.35, -0.4), C.Metal, Enum.Material.Metal, nil, true, true)
	part(machine, "Scrapper Hopper", Vector3.new(2.2, 1.5, 2.2), baseCF * CFrame.new(7, 3.1, 1.15), C.Wood, Enum.Material.Metal, nil, true, true)
	part(machine, "Scrapper Control Panel", Vector3.new(1.5, 1.0, 0.18), baseCF * CFrame.new(7, 2.0, -2.34), C.Cocoa, Enum.Material.Metal, nil, true, false)
	local glow = part(machine, "Scrapper Status Light", Vector3.new(0.35, 0.35, 0.18), baseCF * CFrame.new(7, 2.15, -2.46), C.Mint, Enum.Material.Neon, Enum.PartType.Ball, true, false)
	machine.PrimaryPart = base
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "ScrapInventoryPrompt", "Scrap Carried Materials", "Town Scrapper"
	prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.8, 10, false
	prompt.Parent = base
end

print(string.format("[ChocoChaos] Generated carry tools, %d item models, 6 salvage templates, %d furnished salvage homes (%d props), and scrapper model.",
	8, placedHomes, placedProps))
print("[ChocoChaos] Run in Edit mode and inspect the NPC home placements before publishing.")
