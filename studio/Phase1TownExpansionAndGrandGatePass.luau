-- CHOCO CHAOS — town expansion, grand avenue, heart plaza and open gate upgrade.
-- Run in Studio Edit mode AFTER the existing town footprint/home/realism passes.
-- Adds homes 33-40, expands the town footprint/perimeter, widens the existing Main Road,
-- rebuilds the Town Heart plaza and grandstands the existing southern gate.
-- Rerunnable: only owned detail folders are refreshed; existing homes and gameplay objects are preserved.
-- Do not run BuildPhase1.luau on the saved place.

local Workspace = game:GetService("Workspace")
local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found; open the existing CHOCO CHAOS place")
local town = root:FindFirstChild("Town")
assert(town, "Town folder not found")

local COLORS = {
	Dark = Color3.fromRGB(48, 31, 30),
	Cocoa = Color3.fromRGB(83, 48, 39),
	Milk = Color3.fromRGB(139, 87, 59),
	Cream = Color3.fromRGB(248, 226, 190),
	Stone = Color3.fromRGB(165, 148, 129),
	StoneLight = Color3.fromRGB(204, 186, 159),
	Gold = Color3.fromRGB(222, 174, 94),
	Pink = Color3.fromRGB(222, 105, 139),
	Mint = Color3.fromRGB(111, 190, 153),
	Blue = Color3.fromRGB(105, 157, 204),
	Purple = Color3.fromRGB(155, 122, 192),
	Glass = Color3.fromRGB(195, 228, 225),
	Leaf = Color3.fromRGB(76, 125, 78),
	LeafLight = Color3.fromRGB(119, 157, 87),
	Wood = Color3.fromRGB(112, 75, 49),
	Asphalt = Color3.fromRGB(54, 55, 58),
}

local OWNER_ATTRIBUTE = "ChocoChaosTownExpansionOwner"

local function ownedFolder(parent, name)
	local existing = parent:FindFirstChild(name)
	if existing and existing:GetAttribute(OWNER_ATTRIBUTE) ~= true then
		warn("[CHOCO] Preserving unowned folder:", existing:GetFullName())
		return nil
	end
	if not existing then
		existing = Instance.new("Folder")
		existing.Name = name
		existing:SetAttribute(OWNER_ATTRIBUTE, true)
		existing.Parent = parent
	else
		for _, child in ipairs(existing:GetChildren()) do child:Destroy() end
	end
	return existing
end

local function part(parent, name, size, cf, color, material, shape, collide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = color or COLORS.Cocoa
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = true
	p.CanCollide = collide == true
	p.CanTouch = false
	p.CanQuery = false
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function label(panel, heading, caption, accent)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Town Expansion Sign"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.LightInfluence = 0
	gui.Parent = panel

	local background = Instance.new("Frame")
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = COLORS.Dark
	background.BorderSizePixel = 0
	background.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color = accent or COLORS.Gold
	stroke.Thickness = 2
	stroke.Parent = background

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromScale(0.04, 0.12)
	title.Size = UDim2.fromScale(0.92, 0.46)
	title.BackgroundTransparency = 1
	title.Text = heading
	title.TextColor3 = COLORS.Cream
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = background

	local subtitle = Instance.new("TextLabel")
	subtitle.Position = UDim2.fromScale(0.04, 0.63)
	subtitle.Size = UDim2.fromScale(0.92, 0.25)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = caption
	subtitle.TextColor3 = accent or COLORS.Gold
	subtitle.Font = Enum.Font.GothamBold
	subtitle.TextScaled = true
	subtitle.TextTruncate = Enum.TextTruncate.AtEnd
	subtitle.Parent = background
end

local function addLight(host, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = true
	light.Parent = host
	return light
end

local function rod(parent, name, a, b, diameter, tint, material)
	local length = (b - a).Magnitude
	if length < 0.025 then return nil end
	local cf = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(math.rad(90), 0, 0)
	return part(parent, name, Vector3.new(diameter, length, diameter), cf, tint, material, Enum.PartType.Cylinder, false)
end

local function ring(parent, frame, name, radiusX, radiusZ, y, thickness, tint, material, segments)
	local previous
	for index = 0, segments do
		local angle = math.pi * 2 * index / segments
		local point = Vector3.new(math.cos(angle) * radiusX, y, math.sin(angle) * radiusZ)
		if previous then
			rod(parent, name, frame:PointToWorldSpace(previous), frame:PointToWorldSpace(point), thickness, tint, material)
		end
		previous = point
	end
end

local function movePart(partInstance, size, position)
	if partInstance and partInstance:IsA("BasePart") then
		partInstance.Size = size
		partInstance.CFrame = CFrame.new(position)
		return true
	end
	return false
end

-- 1) Expand the playable town ground and move the existing perimeter outward.
local ground = town:FindFirstChild("Town Ground")
local road = town:FindFirstChild("Main Road")
assert(ground and ground:IsA("BasePart"), "Town Ground is missing")
assert(road and road:IsA("BasePart"), "Main Road is missing")

ground.Size = Vector3.new(600, 4, 700)
ground.CFrame = CFrame.new(0, -2, 60)

-- Widen the original road instead of placing a second overlapping road on top of it.
road.Size = Vector3.new(54, 0.5, 650)
road.CFrame = CFrame.new(0, 0.25, 60)
road.Material = Enum.Material.Asphalt
road.Color = COLORS.Asphalt
road.CanCollide = true

local northWall = town:FindFirstChild("North Wall")
local westWall = town:FindFirstChild("West Wall")
local eastWall = town:FindFirstChild("East Wall")
local southWest = town:FindFirstChild("South Wall West")
local southEast = town:FindFirstChild("South Wall East")
assert(northWall and westWall and eastWall and southWest and southEast, "Existing town perimeter walls are incomplete")

movePart(northWall, Vector3.new(600, 34, 12), Vector3.new(0, 15, -279))
movePart(westWall, Vector3.new(12, 34, 678), Vector3.new(-294, 15, 60))
movePart(eastWall, Vector3.new(12, 34, 678), Vector3.new(294, 15, 60))
-- A 136-stud entrance opening remains between the two south wall sections.
movePart(southWest, Vector3.new(226, 34, 12), Vector3.new(-181, 15, 399))
movePart(southEast, Vector3.new(226, 34, 12), Vector3.new(181, 15, 399))

local paths = town:FindFirstChild("Sidewalks and Street Paths")
if paths then
	for _, item in ipairs(paths:GetChildren()) do
		if item:IsA("BasePart") then
			local side = item.Position.X < 0 and -1 or 1
			if item.Name == "Paved Sidewalk" then
				item.Size = Vector3.new(10, 0.24, 650)
				item.CFrame = CFrame.new(side * 36, 0.12, 60)
			elseif item.Name == "Raised Curb" then
				item.Size = Vector3.new(0.9, 0.45, 650)
				item.CFrame = CFrame.new(side * 28.5, 0.225, 60)
			end
		end
	end
end

-- Update transparent bounds so the expanded ground remains enclosed.
local bounds = root:FindFirstChild("Town Invisible Boundaries")
if bounds then
	for _, item in ipairs(bounds:GetChildren()) do
		if item:IsA("BasePart") then
			if item.Name == "Invisible Town Side Wall" then
				local side = item.Position.X < 0 and -1 or 1
				item.Size = Vector3.new(1, 120, 700)
				item.CFrame = CFrame.new(side * 310, 60, 60)
			elseif item.Name == "Invisible Town End Wall" then
				local side = item.Position.Z < 0 and -1 or 1
				item.Size = Vector3.new(600, 120, 1)
				item.CFrame = CFrame.new(0, 60, side < 0 and -300 or 420)
			end
		end
	end
end

-- Existing generated gate structures are shifted to the new south wall once.
local oldGateDetails = root:FindFirstChild("Expanded Phase 1 Gate Details")
if oldGateDetails and oldGateDetails:GetAttribute("TownExpansionGateShifted") ~= true then
	for _, item in ipairs(oldGateDetails:GetDescendants()) do
		if item:IsA("BasePart") then item.CFrame = item.CFrame + Vector3.new(0, 0, 44) end
	end
	oldGateDetails:SetAttribute("TownExpansionGateShifted", true)
end

-- Reposition and enlarge the original gate posts, arch and title sign.
local gateWest = town:FindFirstChild("Gate Pillar West")
local gateEast = town:FindFirstChild("Gate Pillar East")
local gateArch = town:FindFirstChild("Open Gate Arch")
local gateSign = town:FindFirstChild("Sign - SWEET TOWN")
movePart(gateWest, Vector3.new(22, 42, 20), Vector3.new(-62, 19, 399))
movePart(gateEast, Vector3.new(22, 42, 20), Vector3.new(62, 19, 399))
movePart(gateArch, Vector3.new(148, 9, 22), Vector3.new(0, 43, 399))
if gateSign and gateSign:IsA("BasePart") then
	gateSign.CFrame = CFrame.new(0, 39, 387)
end

-- Refresh the existing caps and battlements so they follow the expanded perimeter.
local fort = town:FindFirstChild("Wall Battlements and Corner Towers")
if fort then
	for _, item in ipairs(fort:GetChildren()) do
		if item:IsA("BasePart") then
			if string.find(item.Name, "Wall Cap") or string.find(item.Name, "Wall Merlon") then
				item:Destroy()
			elseif item.Name == "Corner Watchtower" or item.Name == "Watchtower Crown" then
				local sideX = item.Position.X < 0 and -1 or 1
				local sideZ = item.Position.Z < 0 and -1 or 1
				item.CFrame = CFrame.new(sideX * 284, item.Position.Y, sideZ < 0 and -270 or 390)
			end
		end
	end
	part(fort, "North Wall Cap", Vector3.new(580, 2, 14), CFrame.new(0, 33, -279), COLORS.Cocoa, Enum.Material.WoodPlanks)
	part(fort, "South Wall Cap West", Vector3.new(226, 2, 14), CFrame.new(-181, 33, 399), COLORS.Cocoa, Enum.Material.WoodPlanks)
	part(fort, "South Wall Cap East", Vector3.new(226, 2, 14), CFrame.new(181, 33, 399), COLORS.Cocoa, Enum.Material.WoodPlanks)
	for _, side in ipairs({-1, 1}) do
		part(fort, "Side Wall Cap", Vector3.new(14, 2, 678), CFrame.new(side * 294, 33, 60), COLORS.Cocoa, Enum.Material.WoodPlanks)
		for z = -266, 386, 28 do
			part(fort, "Side Wall Merlon", Vector3.new(14, 5, 7), CFrame.new(side * 294, 35.5, z), COLORS.Dark, Enum.Material.Brick)
		end
	end
	for x = -276, 276, 24 do
		part(fort, "North Wall Merlon", Vector3.new(7, 5, 14), CFrame.new(x, 35.5, -279), COLORS.Dark, Enum.Material.Brick)
	end
	for _, side in ipairs({-1, 1}) do
		for x = 80, 280, 24 do
			part(fort, "South Wall Merlon", Vector3.new(7, 5, 14), CFrame.new(side * x, 35.5, 399), COLORS.Dark, Enum.Material.Brick)
		end
	end
end

-- 2) Add eight more fully furnished homes in the new west/east residential strips.
local homes = town:FindFirstChild("NPC Homes - loot locations")
assert(homes, "NPC Homes - loot locations is missing")

local homeSpots = {
	{-260, -180}, {260, -180},
	{-260, -20}, {260, -20},
	{-260, 140}, {260, 140},
	{-260, 300}, {260, 300},
}
local wallColors = {
	Color3.fromRGB(231, 207, 171), Color3.fromRGB(194, 131, 97),
	Color3.fromRGB(218, 174, 139), Color3.fromRGB(178, 128, 108),
	Color3.fromRGB(237, 218, 185), Color3.fromRGB(201, 148, 115),
	Color3.fromRGB(218, 190, 159), Color3.fromRGB(179, 137, 112),
}
local roofColors = {
	Color3.fromRGB(64, 39, 36), Color3.fromRGB(93, 53, 43),
	Color3.fromRGB(77, 45, 42), Color3.fromRGB(105, 59, 44),
	Color3.fromRGB(61, 40, 40), Color3.fromRGB(90, 51, 45),
	Color3.fromRGB(70, 42, 38), Color3.fromRGB(99, 57, 46),
}
local accents = {COLORS.Pink, COLORS.Gold, COLORS.Mint, COLORS.Blue, COLORS.Purple, COLORS.Cream, COLORS.Gold, COLORS.Mint}
local addedHomes = 0
local skippedHomes = {}

local function candidateIsClear(sourceBox, size, candidatePivot, sourcePivot)
	-- Use the source model's measured bounds translated by the pivot movement,
	-- not the pivot itself; this matters when a house has an offset PrimaryPart.
	local candidateCenter = sourceBox.Position + (candidatePivot - sourcePivot)
	local candidateMinX = candidateCenter.X - size.X * 0.5
	local candidateMaxX = candidateCenter.X + size.X * 0.5
	local candidateMinZ = candidateCenter.Z - size.Z * 0.5
	local candidateMaxZ = candidateCenter.Z + size.Z * 0.5
	-- Keep a safe gap from the actual inner faces of the perimeter walls.
	if candidateMinX < -288 or candidateMaxX > 288 or candidateMinZ < -273 or candidateMaxZ > 393 then
		return false
	end
	for _, existing in ipairs(homes:GetChildren()) do
		if existing:IsA("Model") then
			local existingCf, existingSize = existing:GetBoundingBox()
			local overlapX = math.abs(existingCf.Position.X - candidateCenter.X) < (existingSize.X + size.X) * 0.5
			local overlapZ = math.abs(existingCf.Position.Z - candidateCenter.Z) < (existingSize.Z + size.Z) * 0.5
			if overlapX and overlapZ then return false end
		end
	end
	return true
end

for index, spot in ipairs(homeSpots) do
	local homeNumber = index + 32
	local homeName = string.format("NPC Home %02d", homeNumber)
	if not homes:FindFirstChild(homeName) then
		local templateName = string.format("NPC Home %02d", ((index - 1) % 8) + 1)
		local template = homes:FindFirstChild(templateName)
		assert(template and template:IsA("Model"), "Missing furnished template: " .. templateName)

		local templateBox, templateSize = template:GetBoundingBox()
		local templatePivot = template:GetPivot()
		local side = spot[1] < 0 and -1 or 1
		local selected
		for _, xMagnitude in ipairs({250, 255, 260}) do
			for _, zOffset in ipairs({0, -12, 12}) do
				local candidate = Vector3.new(side * xMagnitude, templatePivot.Position.Y, spot[2] + zOffset)
				if candidateIsClear(templateBox, templateSize, candidate, templatePivot.Position) then
					selected = candidate
					break
				end
			end
			if selected then break end
		end

		if not selected then
			table.insert(skippedHomes, homeName)
			warn("[CHOCO] Could not find a clear location for", homeName)
		else
			local clone = template:Clone()
			local delta = selected - templatePivot.Position
			clone:PivotTo(templatePivot + delta)
			clone.Name = homeName
			clone:SetAttribute("ResidentDisplayOnly", true)
			clone:SetAttribute("HomeNumber", homeNumber)
			clone:SetAttribute("TownExpansionAdded", true)

			for _, item in ipairs(clone:GetDescendants()) do
				if item:IsA("BasePart") then
					if item.Name == "House Volume" then
						item.Color = wallColors[index]
					elseif string.find(item.Name, "Roof") or string.find(item.Name, "Ridge") then
						item.Color = roofColors[index]
					end
				end
			end
			local resident = clone:FindFirstChild("NPC Resident Display", true)
			if resident then resident.Name = "Resident Display - Home " .. string.format("%02d", homeNumber) end
			clone.Parent = homes

			local x, z = selected.X, selected.Z
			local details = Instance.new("Folder")
			details.Name = "Town Expansion House Details"
			details:SetAttribute(OWNER_ATTRIBUTE, true)
			details.Parent = clone

			local plaque = part(details, "Home Number Enamel Plaque", Vector3.new(7, 2.2, 0.55),
				CFrame.new(x + 11, 8.5, z - 14.2), COLORS.Dark, Enum.Material.WoodPlanks)
			label(plaque, "HOME " .. string.format("%02d", homeNumber), "SWEET TOWN RESIDENCE", accents[index])

			part(details, "Chocolate Mailbox Post", Vector3.new(0.9, 3.1, 0.9),
				CFrame.new(x - 14, 1.55, z - 18), COLORS.Cocoa, Enum.Material.Wood)
			part(details, "Chocolate Mailbox", Vector3.new(3, 1.8, 2.1),
				CFrame.new(x - 14, 3.2, z - 18), accents[index], Enum.Material.Metal)
			part(details, "Mailbox Brass Flag", Vector3.new(0.15, 1.1, 0.15),
				CFrame.new(x - 12.3, 4, z - 18), COLORS.Gold, Enum.Material.Metal)

			part(details, "New Home Front Walk", Vector3.new(8, 0.16, 15),
				CFrame.new(x, 0.1, z - 25), COLORS.StoneLight, Enum.Material.Cobblestone)
			part(details, "Front Yard Garden Bed", Vector3.new(10, 0.8, 4),
				CFrame.new(x + 12, 0.4, z - 20), COLORS.Cocoa, Enum.Material.WoodPlanks)
			for flower = -1, 1 do
				local bloom = part(details, "Front Garden Bonbon Flower", Vector3.new(1.8, 1.5, 1.8),
					CFrame.new(x + 12 + flower * 3, 1.6, z - 20),
					flower == 0 and COLORS.Gold or accents[index], Enum.Material.Grass, Enum.PartType.Ball)
				bloom:SetAttribute("ChocoAmbientMotion", "Float")
			end

			local lantern = part(details, "New Home Porch Lantern", Vector3.new(1.8, 2.2, 1.8),
				CFrame.new(x + 15, 9.5, z - 18), COLORS.Gold, Enum.Material.Glass, Enum.PartType.Ball)
			addLight(lantern, Color3.fromRGB(255, 204, 137), 0.9, 16)
			addedHomes += 1
		end
	end
end

-- 3) Grand Avenue: lane markings, curb treatment, street trees, lamps and a crosswalk.
-- Remove old generated road-side art whose positions were based on the narrower road.
local oldStreetscape = town:FindFirstChild("Phase1 Realistic Streetscape")
if oldStreetscape then oldStreetscape:Destroy() end
local oldRoadDetails = town:FindFirstChild("Phase1 Main Road Details")
if oldRoadDetails then oldRoadDetails:Destroy() end
for _, item in ipairs(town:GetChildren()) do
	if item:IsA("BasePart") and item.Name == "Road Dashes" then item:Destroy() end
end

local roadDetails = ownedFolder(town, "Town Expansion Road Details")
assert(roadDetails, "Town Expansion Road Details folder is owned by another script")
for _, side in ipairs({-1, 1}) do
	part(roadDetails, "Grand Avenue Brass Edge Inlay", Vector3.new(0.28, 0.08, 620),
		CFrame.new(side * 25.5, 0.54, 60), COLORS.Gold, Enum.Material.Metal)
	part(roadDetails, "Grand Avenue White Edge Dash", Vector3.new(0.18, 0.07, 620),
		CFrame.new(side * 22.8, 0.54, 60), COLORS.Cream, Enum.Material.SmoothPlastic)
end
for z = -245, 350, 24 do
	part(roadDetails, "Grand Avenue Center Lane Dash", Vector3.new(0.42, 0.08, 10),
		CFrame.new(0, 0.54, z), COLORS.Gold, Enum.Material.Neon)
end
-- A wide zebra crossing announces the entry plaza before the town gate.
for index = -6, 6 do
	part(roadDetails, "Town Gate Zebra Crossing", Vector3.new(1.5, 0.08, 8),
		CFrame.new(index * 4, 0.54, 357), COLORS.Cream, Enum.Material.SmoothPlastic)
end

-- New lamp/tree line sits outside the walking side of the sidewalks.
for _, side in ipairs({-1, 1}) do
	for index, z in ipairs({-210, -100, 10, 120, 230, 335}) do
		local x = side * 49
		local pole = part(roadDetails, "Grand Avenue Streetlamp Pole", Vector3.new(0.75, 9, 0.75),
			CFrame.new(x, 4.5, z), COLORS.Dark, Enum.Material.Metal)
		part(roadDetails, "Grand Avenue Lamp Collar", Vector3.new(1.2, 0.35, 1.2),
			CFrame.new(x, 7.7, z), COLORS.Gold, Enum.Material.Metal)
		local glow = part(roadDetails, "Grand Avenue Warm Lantern", Vector3.new(1.8, 1.8, 1.8),
			CFrame.new(x, 9.2, z), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		addLight(glow, Color3.fromRGB(255, 202, 132), 1.05, 20)
		for layer = 1, 2 do
			local radius = layer == 1 and 3.1 or 2.4
			local crown = part(roadDetails, "Grand Avenue Layered Tree Canopy",
				Vector3.new(radius * 2, 2.8, radius * 2),
				CFrame.new(side * 70, 5 + layer * 2.1, z + 12),
				layer == 1 and COLORS.Leaf or COLORS.LeafLight, Enum.Material.Grass, Enum.PartType.Ball)
		end
		part(roadDetails, "Grand Avenue Tree Trunk", Vector3.new(1.1, 5.5, 1.1),
			CFrame.new(side * 70, 2.75, z + 12), COLORS.Wood, Enum.Material.Wood)
	end
end

-- 4) Build a larger, multi-tier Town Heart square around the existing functional model.
-- Keep the original Town Heart model and its health/upgrade prompts untouched.
local heart = town:FindFirstChild("Town Heart")
assert(heart and heart:IsA("Model"), "Town Heart model is missing")
local oldHeartPlaza = town:FindFirstChild("Phase1 Town Heart Plaza Upgrade")
if oldHeartPlaza then oldHeartPlaza:Destroy() end
local oldGrandPlaza = town:FindFirstChild("Phase1 Town Heart Grand Plaza")
if oldGrandPlaza then oldGrandPlaza:Destroy() end

local plaza = ownedFolder(town, "Town Grand Heart Plaza Upgrade")
assert(plaza, "Town Grand Heart Plaza Upgrade folder is owned by another script")
local heartPivot = heart:GetPivot()
local plazaCenter = Vector3.new(66, 0, heartPivot.Position.Z)

-- Low, broad stone tiers sit just above the existing town ground.
part(plaza, "Heart Plaza Lower Foundation", Vector3.new(1.0, 74, 84),
	CFrame.new(plazaCenter.X, 0.5, plazaCenter.Z) * CFrame.Angles(0, 0, math.rad(90)),
	COLORS.Dark, Enum.Material.Slate, Enum.PartType.Cylinder, true)
part(plaza, "Heart Plaza Brass Reveal Tier", Vector3.new(0.28, 70, 80),
	CFrame.new(plazaCenter.X, 0.86, plazaCenter.Z) * CFrame.Angles(0, 0, math.rad(90)),
	COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder, true)
part(plaza, "Heart Plaza Marble Walking Surface", Vector3.new(0.12, 66, 76),
	CFrame.new(plazaCenter.X, 1.06, plazaCenter.Z) * CFrame.Angles(0, 0, math.rad(90)),
	COLORS.StoneLight, Enum.Material.Marble, Enum.PartType.Cylinder, true)

local ringFrame = CFrame.new(plazaCenter.X, 0, plazaCenter.Z)
ring(plaza, ringFrame, "Heart Plaza Outer Brass Ring", 35, 40, 1.14, 0.26, COLORS.Gold, Enum.Material.Metal, 64)
ring(plaza, ringFrame, "Heart Plaza Inner Cocoa Ring", 28, 33, 1.16, 0.18, COLORS.Cocoa, Enum.Material.SmoothPlastic, 56)

-- Four low approaches face the main road and the side paths.
for step = 1, 4 do
	local x = 25 + step * 3.1
	part(plaza, "Heart Plaza West Entry Step", Vector3.new(3.2, 0.22, 18),
		CFrame.new(x, 0.16 + step * 0.11, plazaCenter.Z), COLORS.Stone, Enum.Material.Cobblestone, nil, true)
end

-- Carved corner pylons, warm lamps, seating and flower planters.
for _, sideX in ipairs({-1, 1}) do
	for _, sideZ in ipairs({-1, 1}) do
		local x = plazaCenter.X + sideX * 30
		local z = plazaCenter.Z + sideZ * 34
		part(plaza, "Heart Plaza Carved Pylon", Vector3.new(2.4, 8, 2.4),
			CFrame.new(x, 4, z), COLORS.Cocoa, Enum.Material.Marble)
		part(plaza, "Heart Plaza Pylon Capital", Vector3.new(3.5, 0.65, 3.5),
			CFrame.new(x, 8.3, z), COLORS.Gold, Enum.Material.Metal)
		local orb = part(plaza, "Heart Plaza Pylon Bonbon Lamp", Vector3.new(1.7, 1.7, 1.7),
			CFrame.new(x, 9.4, z), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		addLight(orb, Color3.fromRGB(255, 204, 139), 0.85, 15)
	end
end

for _, zSide in ipairs({-1, 1}) do
	local benchZ = plazaCenter.Z + zSide * 36
	part(plaza, "Town Heart Plaza Bench Seat", Vector3.new(15, 0.55, 2.2),
		CFrame.new(75, 2, benchZ), COLORS.Wood, Enum.Material.WoodPlanks)
	part(plaza, "Town Heart Plaza Bench Back", Vector3.new(15, 2, 0.55),
		CFrame.new(75, 3.2, benchZ + zSide * 0.85), COLORS.Dark, Enum.Material.WoodPlanks)
	for _, xOffset in ipairs({-5.5, 5.5}) do
		part(plaza, "Town Heart Plaza Bench Leg", Vector3.new(0.55, 1.8, 1.5),
			CFrame.new(75 + xOffset, 1, benchZ), COLORS.Dark, Enum.Material.Metal)
	end
end

for _, x in ipairs({40, 93}) do
	local bed = part(plaza, "Town Heart Plaza Raised Flower Bed", Vector3.new(8, 0.9, 4),
		CFrame.new(x, 0.45, 0), COLORS.Cocoa, Enum.Material.WoodPlanks)
	for bloom = -1, 1 do
		local flower = part(plaza, "Town Heart Plaza Bonbon Flower", Vector3.new(1.6, 1.5, 1.6),
			CFrame.new(x + bloom * 2.1, 1.55, 0), bloom == 0 and COLORS.Gold or COLORS.Pink,
			Enum.Material.Grass, Enum.PartType.Ball)
		flower:SetAttribute("ChocoAmbientMotion", "Float")
	end
end

local sign = part(plaza, "Town Heart Plaza Main Sign", Vector3.new(0.7, 3.8, 18),
	CFrame.new(31.5, 4.6, plazaCenter.Z), COLORS.Dark, Enum.Material.WoodPlanks)
label(sign, "THE TOWN HEART", "SWEET TOWN CENTRAL PLAZA", COLORS.Gold)

-- 5) Grand southern gate architecture. The center road remains completely open.
local gateDetails = ownedFolder(town, "Town Grand Gate Upgrade")
assert(gateDetails, "Town Grand Gate Upgrade folder is owned by another script")

for _, side in ipairs({-1, 1}) do
	local x = side * 62
	part(gateDetails, "Gate Tower Stone Footing", Vector3.new(28, 2, 26),
		CFrame.new(x, 1, 399), COLORS.Dark, Enum.Material.Slate)
	part(gateDetails, "Gate Tower Brass Lower Band", Vector3.new(24, 0.85, 22),
		CFrame.new(x, 3, 399), COLORS.Gold, Enum.Material.Metal)
	part(gateDetails, "Gate Tower Facade Inset", Vector3.new(0.24, 26, 16),
		CFrame.new(x - side * 11.2, 20, 399), COLORS.Milk, Enum.Material.Marble)

	for flute = -2, 2 do
		part(gateDetails, "Gate Tower Vertical Fluting", Vector3.new(0.28, 28, 0.5),
			CFrame.new(x - side * 11.38, 20, 399 + flute * 2.6), COLORS.Cream, Enum.Material.Marble)
	end

	local lantern = part(gateDetails, "Gate Tower Crystal Lantern", Vector3.new(3.2, 3.2, 3.2),
		CFrame.new(x, 42, 399), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
	addLight(lantern, Color3.fromRGB(255, 207, 140), 1.6, 28)

	-- Open gate leaves are turned along the wall line, outside the 54-stud roadway.
	local leafX = side * 77
	part(gateDetails, "Open Grand Gate Leaf", Vector3.new(3, 19, 18),
		CFrame.new(leafX, 11.5, 399), COLORS.Dark, Enum.Material.Metal)
	for rail = -1, 1 do
		part(gateDetails, "Open Gate Raised Enamel Rail", Vector3.new(3.2, 0.55, 18),
			CFrame.new(leafX, 5 + (rail + 1) * 6.5, 399), COLORS.Gold, Enum.Material.Metal)
	end
	for bar = -3, 3 do
		part(gateDetails, "Open Gate Vertical Bar", Vector3.new(3.25, 15, 0.42),
			CFrame.new(leafX, 12, 399 + bar * 2.25), COLORS.Steel, Enum.Material.Metal)
	end
end

part(gateDetails, "Grand Gate Header Crown", Vector3.new(156, 2.2, 25),
	CFrame.new(0, 48.8, 399), COLORS.Gold, Enum.Material.Metal)
part(gateDetails, "Grand Gate Header Cocoa Fascia", Vector3.new(148, 7, 22),
	CFrame.new(0, 43.6, 399), COLORS.Dark, Enum.Material.Slate)
part(gateDetails, "Grand Gate Header Frosting Reveal", Vector3.new(140, 0.7, 23),
	CFrame.new(0, 47.4, 399), COLORS.Cream, Enum.Material.Marble)

local gatePlaque = part(gateDetails, "Grand Gate Welcome Plaque", Vector3.new(82, 5.4, 0.7),
	CFrame.new(0, 43.5, 387.4), COLORS.Dark, Enum.Material.Metal)
label(gatePlaque, "WELCOME TO SWEET TOWN", "CHOCO CHAOS • TOWN ENTRANCE", COLORS.Pink)

local gateCrest = part(gateDetails, "Grand Gate Heart Crest", Vector3.new(5.5, 5.5, 1.4),
	CFrame.new(0, 52.4, 386.8), COLORS.Pink, Enum.Material.Glass, Enum.PartType.Ball)
addLight(gateCrest, Color3.fromRGB(255, 108, 150), 1.1, 18)

local threshold = part(gateDetails, "Grand Gate Cobblestone Threshold", Vector3.new(94, 0.18, 24),
	CFrame.new(0, 0.08, 390), COLORS.StoneLight, Enum.Material.Cobblestone, nil, true)
threshold.CanCollide = true
threshold.CanTouch = false
threshold.CanQuery = false

-- Mark the new town shape for structural auditing and make repeat runs predictable.
town:SetAttribute("ChocoChaosExpandedTown", true)
town:SetAttribute("ChocoChaosTownHomeTarget", 40)
town:SetAttribute("ChocoChaosGrandRoadWidth", road.Size.X)
town:SetAttribute("ChocoChaosGrandGateWidth", 136)

print(string.format(
	"[CHOCO] Town expansion complete: %d new homes added, %d home positions skipped, 54-stud avenue, grand Town Heart plaza and open 136-stud gate.",
	addedHomes, #skippedHomes
))
if #skippedHomes > 0 then
	warn("[CHOCO] Skipped home positions:", table.concat(skippedHomes, ", "))
end
print("[CHOCO] Original Town Heart model, shop, crafting station, prompts, match stats and inventory logic were preserved.")
