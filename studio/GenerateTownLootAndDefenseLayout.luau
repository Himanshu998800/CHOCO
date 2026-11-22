-- CHOCO CHAOS — additive town loot chest and defense build-zone pass.
-- Run in Roblox Studio Edit mode after the town/home passes.
-- Creates visual chest props and invisible placement bounds; it assigns no loot rewards or costs.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local town = root:FindFirstChild("Town")
assert(town, "Town folder not found")
local homes = town:FindFirstChild("NPC Homes - loot locations")
assert(homes, "NPC Homes folder not found")

local function getFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local function makePart(parent, name, size, cf, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local chests = getFolder(town, "Rare Chests")
local chestHomes = {}
for _, home in ipairs(homes:GetChildren()) do
	if home:IsA("Model") then table.insert(chestHomes, home) end
end
table.sort(chestHomes, function(a, b) return a.Name < b.Name end)

local made = 0
for index = 1, math.min(6, #chestHomes) do
	local name = string.format("Rare Chest %02d", index)
	local existing = chests:FindFirstChild(name)
	if existing and existing:GetAttribute("ChocoChaosGeneratedTownAsset") ~= true then
		warn("[CHOCO] Preserving custom chest:", name)
	else
		if existing then existing:Destroy() end
		local home = chestHomes[((index - 1) * math.max(1, math.floor(#chestHomes / 6))) + 1] or chestHomes[index]
		local bounds, size = home:GetBoundingBox()
		local front = bounds.Position + Vector3.new(0, 0, -(size.Z / 2 + 9))
		local chest = Instance.new("Model")
		chest.Name = name
		chest:SetAttribute("ChocoChaosGeneratedTownAsset", true)
		chest:SetAttribute("LootLocationId", "TownChest_" .. index)
		chest.Parent = chests
		local base = makePart(chest, "Chest Base", Vector3.new(6, 3.4, 4.2), CFrame.new(front + Vector3.new(0, 1.7, 0)), Color3.fromRGB(75, 43, 34), Enum.Material.WoodPlanks)
		makePart(chest, "Chest Brass Front Band", Vector3.new(6.15, 0.45, 0.25), base.CFrame * CFrame.new(0, 0.35, -2.2), Color3.fromRGB(211, 164, 87), Enum.Material.Metal)
		makePart(chest, "Chest Brass Side Band", Vector3.new(0.3, 3.5, 4.35), base.CFrame * CFrame.new(-2.95, 0, 0), Color3.fromRGB(211, 164, 87), Enum.Material.Metal)
		makePart(chest, "Chest Brass Side Band", Vector3.new(0.3, 3.5, 4.35), base.CFrame * CFrame.new(2.95, 0, 0), Color3.fromRGB(211, 164, 87), Enum.Material.Metal)
		local lid = makePart(chest, "Chest Domed Lid", Vector3.new(6.2, 1.4, 4.4), base.CFrame * CFrame.new(0, 2.25, 0), Color3.fromRGB(106, 63, 44), Enum.Material.WoodPlanks)
		lid.Shape = Enum.PartType.Block
		makePart(chest, "Chest Lock Plate", Vector3.new(1.1, 1.2, 0.3), base.CFrame * CFrame.new(0, 0.55, -2.25), Color3.fromRGB(226, 183, 104), Enum.Material.Metal)
		local lock = makePart(chest, "Chest Cocoa Gem", Vector3.new(0.55, 0.55, 0.35), base.CFrame * CFrame.new(0, 0.55, -2.45), Color3.fromRGB(111, 205, 188), Enum.Material.Neon)
		lock.CanCollide = false
		chest.PrimaryPart = base
		chest:PivotTo(CFrame.new(front + Vector3.new(0, 0, 0)))
		made += 1
	end
end

-- Build pads are invisible query geometry consumed by DefenseService.Place.
local heart = town:FindFirstChild("Town Heart", true)
local zones = getFolder(town, "DefensePlacementZones")
for _, child in ipairs(zones:GetChildren()) do
	if child:GetAttribute("ChocoChaosGeneratedBuildZone") == true then child:Destroy() end
end
if heart and heart:IsA("Model") then
	local center = heart:GetPivot().Position
	local y = center.Y - heart:GetExtentsSize().Y / 2 + 1
	local offsets = {
		{Vector3.new(-58, 0, -52), 0},
		{Vector3.new(58, 0, -52), 0},
		{Vector3.new(-58, 0, 52), 0},
		{Vector3.new(58, 0, 52), 0},
	}
	for index, entry in ipairs(offsets) do
		local zone = makePart(zones, "Defense Build Zone " .. index, Vector3.new(28, 2, 26),
			CFrame.new(center + entry[1] + Vector3.new(0, y - center.Y, 0)),
			Color3.fromRGB(92, 173, 137), Enum.Material.ForceField)
		zone.Transparency = 1
		zone.CanCollide = false
		zone.CanTouch = false
		zone.CanQuery = false
		zone:SetAttribute("ChocoChaosGeneratedBuildZone", true)
	end
end

print(string.format("[CHOCO] Created/refreshed %d town chest props. Defense placement zones: %d. Loot and defense values remain unconfigured.", made, #zones:GetChildren()))
