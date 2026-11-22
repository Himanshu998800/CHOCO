-- Phase 1 town polish: add eight more furnished NPC homes, improve the main
-- road detailing, make the Town Heart a proper plaza, and connect the Chocolate
-- Shop entrance to its forecourt. Safe to rerun.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local town = root:FindFirstChild("Town")
assert(town, "Town folder not found")
local homes = town:FindFirstChild("NPC Homes - loot locations")
assert(homes, "NPC Homes folder not found")
local source = homes:FindFirstChild("NPC Home 01")
assert(source and source:IsA("Model"), "NPC Home 01 template missing")

local function folder(parent, name)
	local item = parent:FindFirstChild(name)
	if not item then
		item = Instance.new("Folder")
		item.Name = name
		item.Parent = parent
	end
	return item
end

local function part(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

-- Sixteen additional house positions expand the town toward 32 homes.
-- The second ring is checked against existing house pivots to avoid overlaps.
local homeSpots = {
	{-195, -75}, {195, -75},
	{-195, 70}, {195, 70},
	{-140, 295}, {140, 295},
	{-75, 295}, {75, 295},
	{-205, -230}, {205, -230},
	{-115, -230}, {115, -230},
	{-205, 160}, {205, 160},
	{-115, 160}, {115, 160},
}
local wallColors = {
	Color3.fromRGB(232, 205, 164), Color3.fromRGB(190, 125, 91),
	Color3.fromRGB(224, 183, 142), Color3.fromRGB(177, 129, 108),
	Color3.fromRGB(237, 211, 178), Color3.fromRGB(204, 151, 116),
	Color3.fromRGB(226, 191, 157), Color3.fromRGB(182, 139, 111),
}
local roofColors = {
	Color3.fromRGB(62, 37, 34), Color3.fromRGB(91, 49, 40),
	Color3.fromRGB(75, 42, 39), Color3.fromRGB(102, 57, 42),
	Color3.fromRGB(58, 38, 39), Color3.fromRGB(88, 48, 43),
	Color3.fromRGB(69, 39, 35), Color3.fromRGB(97, 54, 44),
}
local addedHomes = 0
for index, spot in ipairs(homeSpots) do
	local number = index + 16
	local name = string.format("NPC Home %02d", number)
	local candidate = Vector3.new(spot[1], source:GetPivot().Position.Y, spot[2])
	local clearOfHomes = true
	if number > 24 then
		for _, existing in ipairs(homes:GetChildren()) do
			if existing:IsA("Model") and (existing:GetPivot().Position - candidate).Magnitude < 58 then
				clearOfHomes = false
				break
			end
		end
	end
	if not homes:FindFirstChild(name) and clearOfHomes then
		addedHomes += 1
		local clone = source:Clone()
		local sourcePivot = source:GetPivot()
		clone:PivotTo(sourcePivot + Vector3.new(spot[1] - sourcePivot.Position.X, 0, spot[2] - sourcePivot.Position.Z))
		clone.Name = name
		clone.Parent = homes
		clone:SetAttribute("ResidentDisplayOnly", true)
		clone:SetAttribute("HomeNumber", number)

		for _, item in ipairs(clone:GetDescendants()) do
			if item:IsA("BasePart") then
				if item.Name == "House Volume" then
					item.Color = wallColors[((index - 1) % #wallColors) + 1]
				elseif string.find(item.Name, "Roof") or string.find(item.Name, "Ridge") then
					item.Color = roofColors[((index - 1) % #roofColors) + 1]
				end
			end
		end
		local resident = clone:FindFirstChild("NPC Resident Display", true)
		if resident then resident.Name = "Resident Display - Home " .. string.format("%02d", number) end

		local x, z = spot[1], spot[2]
		local plaque = part(clone, "Home Number Plaque", Vector3.new(7, 2.2, 0.65),
			CFrame.new(x + 11, 8.5, z - 13.8), Color3.fromRGB(64, 39, 35), Enum.Material.WoodPlanks)
		local plaqueGui = Instance.new("BillboardGui")
		plaqueGui.Size = UDim2.fromOffset(110, 32)
		plaqueGui.StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0)
		plaqueGui.AlwaysOnTop = true
		plaqueGui.Parent = plaque
		local plaqueText = Instance.new("TextLabel")
		plaqueText.Size = UDim2.fromScale(1, 1)
		plaqueText.BackgroundTransparency = 1
		plaqueText.Text = "HOME " .. string.format("%02d", number)
		plaqueText.TextColor3 = Color3.fromRGB(255, 218, 157)
		plaqueText.Font = Enum.Font.GothamBold
		plaqueText.TextScaled = true
		plaqueText.Parent = plaqueGui

		part(clone, "Chocolate Mailbox Post", Vector3.new(1.1, 3.2, 1.1),
			CFrame.new(x - 14, 1.6, z - 18), Color3.fromRGB(78, 47, 39), Enum.Material.Wood)
		part(clone, "Chocolate Mailbox", Vector3.new(3.2, 2, 2.2),
			CFrame.new(x - 14, 3.1, z - 18), roofColors[((index - 1) % #roofColors) + 1], Enum.Material.Metal)
		local lantern = part(clone, "Home Porch Lantern Upgrade", Vector3.new(2.2, 2.2, 2.2),
			CFrame.new(x + 15, 10.5, z - 18), Color3.fromRGB(255, 207, 132), Enum.Material.Neon, Enum.PartType.Ball)
		lantern.CanCollide = false
		local light = Instance.new("PointLight")
		light.Color = lantern.Color
		light.Brightness = 0.8
		light.Range = 16
		light.Parent = lantern
	end
end

-- Warm metallic edge lines make the existing asphalt road read as a finished avenue.
local road = town:FindFirstChild("Main Road")
if road and road:IsA("BasePart") then
	local roadDetails = folder(town, "Phase1 Main Road Details")
	for _, child in ipairs(roadDetails:GetChildren()) do child:Destroy() end
	local lineY = road.Position.Y + road.Size.Y/2 + 0.06
	local lineLength = math.max(20, road.Size.Z - 18)
	for _, side in ipairs({-1, 1}) do
		part(roadDetails, "Brushed Brass Road Edge Inlay", Vector3.new(0.34, 0.1, lineLength),
			CFrame.new(road.Position.X + side * (road.Size.X/2 - 1.1), lineY, road.Position.Z),
			Color3.fromRGB(204, 159, 88), Enum.Material.Metal)
	end
end

-- The heart is already moved clear of the road; this plaza gives it a defined center.
local heartPlaza = folder(town, "Phase1 Town Heart Plaza Upgrade")
for _, child in ipairs(heartPlaza:GetChildren()) do child:Destroy() end
part(heartPlaza, "Town Heart Cobblestone Plaza", Vector3.new(74, 0.22, 68),
	CFrame.new(54, 0.12, 0), Color3.fromRGB(163, 137, 119), Enum.Material.Cobblestone)
for _, offset in ipairs({
	Vector3.new(20, 0, -27), Vector3.new(88, 0, -27),
	Vector3.new(20, 0, 27), Vector3.new(88, 0, 27),
}) do
	local post = part(heartPlaza, "Town Heart Cocoa Lantern Post", Vector3.new(1.8, 7, 1.8),
		CFrame.new(offset.X, 3.5, offset.Z), Color3.fromRGB(72, 42, 36), Enum.Material.Wood)
	local lamp = part(heartPlaza, "Town Heart Warm Lantern", Vector3.new(3.2, 3.2, 3.2),
		CFrame.new(offset.X, 8.2, offset.Z), Color3.fromRGB(255, 203, 129), Enum.Material.Neon, Enum.PartType.Ball)
	lamp.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = lamp.Color
	light.Brightness = 1.15
	light.Range = 22
	light.Parent = lamp
end
local heartTitle = part(heartPlaza, "Town Heart Plaza Direction Marker", Vector3.new(18, 0.3, 1.2),
	CFrame.new(54, 0.35, 34), Color3.fromRGB(85, 51, 40), Enum.Material.WoodPlanks)
local markerGui = Instance.new("SurfaceGui")
markerGui.Face = Enum.NormalId.Top
markerGui.Parent = heartTitle
local markerText = Instance.new("TextLabel")
markerText.Size = UDim2.fromScale(1, 1)
markerText.BackgroundTransparency = 1
markerText.Text = "TOWN HEART"
markerText.TextColor3 = Color3.fromRGB(255, 218, 157)
markerText.Font = Enum.Font.GothamBold
markerText.TextScaled = true
markerText.Parent = markerGui

-- A single direct approach joins the Chocolate Shop door, forecourt, and main road.
local shopApproach = folder(town, "Phase1 Chocolate Shop Forecourt Approach")
for _, child in ipairs(shopApproach:GetChildren()) do child:Destroy() end
part(shopApproach, "Chocolate Shop Forecourt Connector", Vector3.new(14, 0.24, 46),
	CFrame.new(0, 0.14, -191.5), Color3.fromRGB(174, 145, 119), Enum.Material.Cobblestone)
for _, side in ipairs({-1, 1}) do
	part(shopApproach, "Chocolate Shop Brass Path Edge", Vector3.new(0.35, 0.12, 46),
		CFrame.new(side * 7.1, 0.31, -191.5), Color3.fromRGB(207, 160, 89), Enum.Material.Metal)
end


-- Functional crafting station at the outer edge of the Town Heart plaza.
local oldCraftingTable = town:FindFirstChild("Crafting Table")
if oldCraftingTable then oldCraftingTable:Destroy() end
local craftingTable = Instance.new("Model")
craftingTable.Name = "Crafting Table"
craftingTable.Parent = town
part(craftingTable, "Crafting Table Base", Vector3.new(16, 2, 12),
	CFrame.new(105, 1.2, 0), Color3.fromRGB(71, 43, 35), Enum.Material.WoodPlanks)
local worktop = part(craftingTable, "Crafting Table Worktop", Vector3.new(17, 0.8, 13),
	CFrame.new(105, 2.6, 0), Color3.fromRGB(136, 89, 57), Enum.Material.WoodPlanks)
for _, offset in ipairs({Vector3.new(-6,0,-4),Vector3.new(6,0,-4),Vector3.new(-6,0,4),Vector3.new(6,0,4)}) do
	part(craftingTable, "Crafting Table Leg", Vector3.new(1.4, 2.5, 1.4),
		CFrame.new(105 + offset.X, 1.25, offset.Z), Color3.fromRGB(66, 40, 34), Enum.Material.Wood)
end
part(craftingTable, "Crafting Anvil", Vector3.new(6, 2.4, 4),
	CFrame.new(101, 4.1, -1), Color3.fromRGB(79, 83, 87), Enum.Material.Metal)
part(craftingTable, "Crafting Hammer Handle", Vector3.new(0.8, 3.2, 0.8),
	CFrame.new(110, 4.3, 2), Color3.fromRGB(92, 57, 39), Enum.Material.Wood)
part(craftingTable, "Crafting Hammer Head", Vector3.new(3.5, 1.2, 1.6),
	CFrame.new(110, 6, 2), Color3.fromRGB(99, 104, 108), Enum.Material.Metal)
local resourceMeter = Instance.new("BillboardGui")
resourceMeter.Name, resourceMeter.Adornee = "Team Resource Meter", worktop
resourceMeter.Size, resourceMeter.StudsOffsetWorldSpace = UDim2.fromOffset(280, 58), Vector3.new(0, 3.5, 0)
resourceMeter.AlwaysOnTop, resourceMeter.Parent = true, worktop
local meterText = Instance.new("TextLabel")
meterText.Name, meterText.Size = "Value", UDim2.fromScale(1, 1)
meterText.BackgroundColor3, meterText.BackgroundTransparency = Color3.fromRGB(53, 31, 29), 0.08
meterText.TextColor3, meterText.Font, meterText.TextSize = Color3.fromRGB(255, 231, 192), Enum.Font.GothamBold, 14
meterText.Text = "WOOD 0  •  METAL 0  •  AMMO 0"
meterText.Parent = resourceMeter
local meterCorner = Instance.new("UICorner")
meterCorner.CornerRadius, meterCorner.Parent = UDim.new(0, 9), meterText

local placementZones = town:FindFirstChild("DefensePlacementZones")
if not placementZones then
	placementZones = Instance.new("Folder")
	placementZones.Name = "DefensePlacementZones"
	placementZones.Parent = town
end

return string.format("Town pass complete: %d additional homes added where clear (target up to 32 total), brass-edged main road, Town Heart plaza, Chocolate Shop approach, Crafting Table, and empty DefensePlacementZones. Resident models remain static displays.", addedHomes);
