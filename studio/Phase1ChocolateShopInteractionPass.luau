-- Phase 1: make the main town Chocolate Shop physically enterable and detailed.
-- Run from Roblox Studio Edit mode. Safe to rerun: generated folders are replaced,
-- while the open-front shell is created only once.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local town = root:FindFirstChild("Town")
assert(town, "Town folder not found")
local shop = town:FindFirstChild("Chocolate Shop")
assert(shop and shop:IsA("Model"), "Main Chocolate Shop model not found")

local function getOrCreateFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local upgrade = getOrCreateFolder(shop, "Chocolate Shop Phase1 Upgrade")
local shell = getOrCreateFolder(upgrade, "Open Front Shell")
local windows = getOrCreateFolder(upgrade, "Display Windows")
local interior = getOrCreateFolder(upgrade, "Interior Fixtures")
local function clearChildren(folder)
	for _, child in ipairs(folder:GetChildren()) do
		child:Destroy()
	end
end
clearChildren(windows)
clearChildren(interior)

local foundation = shop:FindFirstChild("Foundation")
local mainVolume = shop:FindFirstChild("Main Volume")
local center = mainVolume and mainVolume.Position or (foundation and foundation.Position) or Vector3.new(0, 1, -192)
local width = mainVolume and mainVolume.Size.X or 76
local depth = mainVolume and mainVolume.Size.Z or 42
local height = mainVolume and mainVolume.Size.Y or 13
local wallBottom = center.Y - height / 2
local wallTop = center.Y + height / 2
local frontZ = center.Z - depth / 2 + 0.6
local wallThickness = 1.2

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

local cocoa = Color3.fromRGB(72, 39, 32)
local darkCocoa = Color3.fromRGB(49, 29, 27)
local milk = Color3.fromRGB(125, 72, 49)
local cream = Color3.fromRGB(255, 222, 166)
local gold = Color3.fromRGB(224, 171, 83)
local glassColor = Color3.fromRGB(255, 218, 151)

if mainVolume and not shop:GetAttribute("ChocolateShopOpenShellBuilt") then
	mainVolume:Destroy()
	local wallY = center.Y
	part(shell, "Left Side Wall", Vector3.new(wallThickness, height, depth), CFrame.new(center.X - width/2 + wallThickness/2, wallY, center.Z), milk, Enum.Material.SmoothPlastic)
	part(shell, "Right Side Wall", Vector3.new(wallThickness, height, depth), CFrame.new(center.X + width/2 - wallThickness/2, wallY, center.Z), milk, Enum.Material.SmoothPlastic)
	part(shell, "Rear Wall", Vector3.new(width, height, wallThickness), CFrame.new(center.X, wallY, center.Z + depth/2 - wallThickness/2), milk, Enum.Material.SmoothPlastic)

	local bottomHeight = 3.5
	part(shell, "Front Wall Lower Course", Vector3.new(width, bottomHeight, wallThickness), CFrame.new(center.X, wallBottom + bottomHeight/2, frontZ), milk, Enum.Material.SmoothPlastic)
	local topHeight = wallTop - (wallBottom + 9)
	part(shell, "Front Wall Upper Course", Vector3.new(width, topHeight, wallThickness), CFrame.new(center.X, wallBottom + 9 + topHeight/2, frontZ), milk, Enum.Material.SmoothPlastic)

	-- Four wall piers preserve the two display-window openings and central doorway.
	local windowHalf = 3.25
	local windowCenters = {-width * 0.29, width * 0.29}
	local doorHalf = 3.5
	local spans = {
		{-width/2, windowCenters[1] - windowHalf},
		{windowCenters[1] + windowHalf, -doorHalf},
		{doorHalf, windowCenters[2] - windowHalf},
		{windowCenters[2] + windowHalf, width/2},
	}
	for i, span in ipairs(spans) do
		local spanWidth = span[2] - span[1]
		if spanWidth > 0 then
			part(shell, "Front Window and Door Pier " .. i,
				Vector3.new(spanWidth, 4.5, wallThickness),
				CFrame.new(center.X + (span[1] + span[2])/2, 7, frontZ),
				milk, Enum.Material.SmoothPlastic)
		end
	end
	shop:SetAttribute("ChocolateShopOpenShellBuilt", true)
end

-- Replace only the shop's front display glazing with clear, framed window assemblies.
for _, child in ipairs(shop:GetChildren()) do
	if child.Name == "Window Frame" or child.Name == "Display Window" or child.Name == "Window Mullion" or child.Name == "Window Shutter" or child.Name == "Door" or child.Name == "Door Handle" or child.Name == "Doorstep" then
		child:Destroy()
	end
end
for index, xOffset in ipairs({-width * 0.29, width * 0.29}) do
	local frame = Instance.new("Model")
	frame.Name = "Chocolate Shop Window " .. index
	frame.Parent = windows
	local x = center.X + xOffset
	local z = frontZ - 0.85
	part(frame, "Dark Cocoa Window Surround", Vector3.new(8.8, 6.8, 0.9), CFrame.new(x, 7, z), darkCocoa, Enum.Material.Wood)
	part(frame, "Warm Glass Display Pane", Vector3.new(6.9, 4.9, 0.28), CFrame.new(x, 7, z - 0.52), glassColor, Enum.Material.Glass)
	local pane = frame:FindFirstChild("Warm Glass Display Pane")
	pane.Transparency = 0.22
	pane.Reflectance = 0.08
	pane.CanCollide = false
	part(frame, "Window Center Mullion", Vector3.new(0.35, 4.9, 0.35), CFrame.new(x, 7, z - 0.72), cream, Enum.Material.Wood)
	for side = -1, 1, 2 do
		part(frame, "Chocolate Window Shutter", Vector3.new(1.1, 5.8, 0.7), CFrame.new(x + side * 4.55, 7, z - 0.2), cocoa, Enum.Material.WoodPlanks)
	end
	part(frame, "Window Sill", Vector3.new(9.4, 0.65, 1.6), CFrame.new(x, 3.55, z - 0.3), gold, Enum.Material.Wood)
end

-- Hinged door: the server script in ChocoChaosShopDoor.server.luau animates this model.
local oldDoor = upgrade:FindFirstChild("Door Assembly")
if oldDoor then oldDoor:Destroy() end
local door = Instance.new("Model")
door.Name = "Door Assembly"
door.Parent = upgrade
local hingePosition = Vector3.new(center.X - 3.5, 5.5, frontZ - 1.1)
local leaf = part(door, "Chocolate Shop Door Leaf", Vector3.new(7, 9, 0.8),
	CFrame.new(center.X, 5.5, frontZ - 1.1), cocoa, Enum.Material.WoodPlanks)
part(door, "Door Gold Crossbar", Vector3.new(6.6, 0.35, 0.95),
	CFrame.new(center.X, 7.5, frontZ - 1.65), gold, Enum.Material.Metal)
part(door, "Door Handle", Vector3.new(0.55, 1.3, 0.55),
	CFrame.new(center.X + 2.35, 5.5, frontZ - 1.75), gold, Enum.Material.Metal, Enum.PartType.Ball)
local handle = door:FindFirstChild("Door Handle")
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "Chocolate Shop Door Prompt"
prompt.ActionText = "Open Shop"
prompt.ObjectText = "Chocolate Shop"
prompt.HoldDuration = 0.15
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = handle
door.WorldPivot = CFrame.new(hingePosition)
door:SetAttribute("DoorHingePosition", hingePosition)
door:SetAttribute("DoorOpenAngle", 100)

-- A small exterior threshold and a clear path from the forecourt to the entrance.
part(interior, "Chocolate Shop Doorstep", Vector3.new(12, 0.7, 3.5),
	CFrame.new(center.X, 0.45, frontZ - 2.7), Color3.fromRGB(176, 143, 111), Enum.Material.Cobblestone)
part(interior, "Shop Entry Gold Inlay", Vector3.new(10, 0.12, 0.35),
	CFrame.new(center.X, 0.86, frontZ - 4.1), gold, Enum.Material.Metal)

-- Interior counters and shelves are display dressing only, not a working economy.
part(interior, "Main Chocolate Service Counter", Vector3.new(22, 3.4, 4.5),
	CFrame.new(center.X, 2.7, center.Z + 7), cocoa, Enum.Material.WoodPlanks)
part(interior, "Polished Countertop", Vector3.new(23, 0.55, 5.2),
	CFrame.new(center.X, 4.65, center.Z + 7), gold, Enum.Material.Marble)
for side = -1, 1, 2 do
	local shelfX = center.X + side * 25
	part(interior, "Chocolate Display Cabinet", Vector3.new(12, 8, 3),
		CFrame.new(shelfX, 5, center.Z + 12), darkCocoa, Enum.Material.WoodPlanks)
	for level = 1, 3 do
		part(interior, "Glass Shelf", Vector3.new(11, 0.3, 3.2),
			CFrame.new(shelfX, 2 + level * 1.8, center.Z + 10.2), gold, Enum.Material.Glass)
		for item = -1, 1 do
			local candy = part(interior, "Chocolate Display Sample", Vector3.new(1.8, 1.2, 1.5),
				CFrame.new(shelfX + item * 3.2, 2.8 + level * 1.8, center.Z + 10.2),
				({Color3.fromRGB(87, 48, 36), Color3.fromRGB(163, 91, 66), Color3.fromRGB(196, 124, 82)})[(item + level + 5) % 3 + 1],
				Enum.Material.SmoothPlastic, Enum.PartType.Block)
			candy.CanCollide = false
		end
	end
end
for index = 1, 5 do
	part(interior, "Countertop Chocolate Bonbon", Vector3.new(1.8, 1.5, 1.8),
		CFrame.new(center.X - 8 + index * 3, 5.7, center.Z + 7),
		index % 2 == 0 and Color3.fromRGB(194, 99, 111) or Color3.fromRGB(109, 58, 42),
		Enum.Material.SmoothPlastic, Enum.PartType.Ball).CanCollide = false
end


-- Functional production stations inside the main Chocolate Shop.
-- Interaction logic is server-owned by ChocolateProductionService.
local scrapperX, mixerX, stationZ = center.X - 24, center.X + 24, center.Z - 2
part(interior, "Creature Scrapper Base", Vector3.new(13, 2, 11),
	CFrame.new(scrapperX, 1.2, stationZ), darkCocoa, Enum.Material.Metal)
part(interior, "Creature Scrapper Housing", Vector3.new(11, 7, 9),
	CFrame.new(scrapperX, 5.5, stationZ), cocoa, Enum.Material.Metal)
part(interior, "Creature Scrapper Intake", Vector3.new(9, 2, 7),
	CFrame.new(scrapperX, 10, stationZ), gold, Enum.Material.Metal)
local scrapperBowl = part(interior, "Creature Scrapper Bowl", Vector3.new(8, 1.2, 6),
	CFrame.new(scrapperX, 11.6, stationZ), Color3.fromRGB(103, 58, 40), Enum.Material.WoodPlanks)
scrapperBowl.CanCollide = true
part(interior, "Scrapper Safety Rim", Vector3.new(8.5, 0.5, 6.5),
	CFrame.new(scrapperX, 12.4, stationZ), gold, Enum.Material.Metal)

part(interior, "Chocolate Mixer Base", Vector3.new(13, 2, 11),
	CFrame.new(mixerX, 1.2, stationZ), darkCocoa, Enum.Material.Metal)
part(interior, "Chocolate Mixer Pedestal", Vector3.new(7, 7, 7),
	CFrame.new(mixerX, 5.5, stationZ), cocoa, Enum.Material.Metal)
local mixerBowl = part(interior, "Chocolate Mixer Bowl", Vector3.new(10, 3, 10),
	CFrame.new(mixerX, 10.2, stationZ), Color3.fromRGB(177, 151, 117), Enum.Material.Metal, Enum.PartType.Ball)
mixerBowl.CanCollide = true
part(interior, "Mixer Chocolate Surface", Vector3.new(7.5, 1.4, 7.5),
	CFrame.new(mixerX, 11.2, stationZ), Color3.fromRGB(91, 44, 32), Enum.Material.SmoothPlastic, Enum.PartType.Ball).CanCollide = false
part(interior, "Mixer Paddle Shaft", Vector3.new(0.8, 8, 0.8),
	CFrame.new(mixerX, 14, stationZ), gold, Enum.Material.Metal)
part(interior, "Mixer Paddle", Vector3.new(7, 0.8, 1.4),
	CFrame.new(mixerX, 12, stationZ), gold, Enum.Material.Metal)

part(interior, "Chocolate Stock Tables Base", Vector3.new(18, 2.5, 8),
	CFrame.new(center.X, 1.5, center.Z - 10), cocoa, Enum.Material.WoodPlanks)
local stockTop = part(interior, "Chocolate Stock Tables Top", Vector3.new(19, 0.6, 9),
	CFrame.new(center.X, 3.05, center.Z - 10), gold, Enum.Material.Marble)
for index = 1, 4 do
	local sample = part(interior, "Stock Display Chocolate " .. index, Vector3.new(2.4, 1.6, 2.4),
		CFrame.new(center.X - 6 + (index - 1) * 4, 4.15, center.Z - 10),
		({Color3.fromRGB(82, 43, 33), Color3.fromRGB(142, 79, 53), Color3.fromRGB(191, 117, 75), Color3.fromRGB(220, 180, 127)})[index],
		Enum.Material.SmoothPlastic, Enum.PartType.Block)
	sample.CanCollide = false
end
stockTop:SetAttribute("IsChocolateStockTable", true)


local customerSpawn = part(interior, "Customer Spawn Point", Vector3.new(2, 1, 2),
	CFrame.new(center.X, 1, center.Z - 12), cream, Enum.Material.SmoothPlastic)
customerSpawn.Transparency, customerSpawn.CanCollide, customerSpawn.CanTouch, customerSpawn.CanQuery = 1, false, false, false
local customerCheckout = part(interior, "Customer Checkout Point", Vector3.new(2, 1, 2),
	CFrame.new(center.X, 1, center.Z + 4), cream, Enum.Material.SmoothPlastic)
customerCheckout.Transparency, customerCheckout.CanCollide, customerCheckout.CanTouch, customerCheckout.CanQuery = 1, false, false, false

shop:SetAttribute("ChocolateShopDoorAssemblyReady", true)
return "Main Chocolate Shop upgraded with an enterable hinged doorway, framed glass windows, service counter, chocolate displays, functional scrapper/mixer/stock-table stations, customer spawn/checkout points, and their required named interaction parts. Add ChocoChaosShopDoor.server.luau to ServerScriptService to animate the door.";
