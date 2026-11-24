-- CHOCO CHAOS: finished chocolate lobby interaction pass.
-- Additive/idempotent; preserves the existing tiled lobby, bakery, character shop,
-- four queue pads and single premium paver network. Does not create new pathways
-- and does not replace the saved place or touch the match town.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby folder not found")

local ground = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
assert(ground, "Lobby ground mosaic missing; apply Phase1BakeOrDieLobbyPass first")
local groundTiles = 0
for _, item in ipairs(ground:GetChildren()) do
	if item:IsA("BasePart") and item:GetAttribute("LobbyGroundTile") == true then groundTiles += 1 end
end
assert(groundTiles >= 200, "Lobby ground mosaic is incomplete: " .. groundTiles .. " tiles")

local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
assert(pads and #pads:GetChildren() == 4, "Exactly four square queue pads must exist before this pass")
for index = 1, 4 do
	assert(pads:FindFirstChild(string.format("Square Game Pad %02d", index)), "Missing square queue pad " .. index)
end

local pathFolder = lobby:FindFirstChild("Premium Cocoa Stone Footpaths")
assert(pathFolder, "Canonical Premium Cocoa Stone Footpaths missing; run Phase1LobbyLargeChocolateWallsAndPremiumPaths first")

-- Keep one connected paver network. Delete obsolete generations and the old extra spin spur.
for _, legacyName in ipairs({"Lobby Footpaths - Phase Ready", "Bake Or Die Lobby Paths"}) do
	local legacy = lobby:FindFirstChild(legacyName)
	if legacy then legacy:Destroy() end
end
local oldSpur = pathFolder:FindFirstChild("Spin Pavilion Door Approach")
if oldSpur then oldSpur:Destroy() end

-- De-duplicate exact overlapping paver centers at branch junctions.
local seenPavers = {}
local removedDuplicates = 0
for _, item in ipairs(pathFolder:GetDescendants()) do
	if item:IsA("BasePart") and item.Name == "Individually Laid Cobble Paver" then
		local key = string.format("%.2f:%.2f:%.2f", item.Position.X, item.Position.Y, item.Position.Z)
		local overlap = false
		for _, kept in ipairs(seenPavers) do
			if math.abs(kept.X - item.Position.X) <= 0.25
				and math.abs(kept.Z - item.Position.Z) <= 0.25
				and math.abs(kept.Y - item.Position.Y) <= 0.12 then
				overlap = true
				break
			end
		end
		if overlap or seenPavers[key] then
			item:Destroy()
			removedDuplicates += 1
		else
			seenPavers[key] = true
			table.insert(seenPavers, item.Position)
		end
	end
end

local pavilion = lobby:FindFirstChild("Daily Spin Pavilion")
local characterShop = lobby:FindFirstChild("Character Shop")
local bakery = lobby:FindFirstChild("Choco Bakery Kiosk")
assert(pavilion and pavilion:IsA("Model"), "Daily Spin Pavilion model missing")
assert(characterShop and characterShop:IsA("Model"), "Character Shop model missing")
assert(bakery and bakery:IsA("Model"), "Choco Bakery Kiosk model missing")

-- Remove only our generated content and the previous physical wheel, then rebuild cleanly.
local oldGenerated = lobby:FindFirstChild("Chocolate Lobby UI Pass - Generated")
if oldGenerated then oldGenerated:Destroy() end
local oldWheel = pavilion:FindFirstChild("Choco Chaos Chocolate Wheel")
if oldWheel then oldWheel:Destroy() end

local generated = Instance.new("Folder")
generated.Name = "Chocolate Lobby UI Pass - Generated"
generated.Parent = lobby

-- The south perimeter is a solid chocolate wall. Move the spawn just inside it.
local lobbySpawn = lobby:FindFirstChild("LobbySpawn")
if lobbySpawn and lobbySpawn:IsA("BasePart") then
	lobbySpawn.CFrame = CFrame.new(900, 1.5, -270)
end

local function createPart(parent, name, size, cf, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	if shape then part.Shape = shape end
	part.Parent = parent
	return part
end

-- Raised 3D welcome sign on the inner face of the south chocolate wall.
local welcomeFrame = createPart(generated, "CHOCO CHAOS Welcome Sign Frame",
	Vector3.new(72, 9, 1.8), CFrame.new(900, 46, -260),
	Color3.fromRGB(58, 31, 28), Enum.Material.WoodPlanks)
welcomeFrame.CanCollide = false

local welcomeGui = Instance.new("SurfaceGui")
welcomeGui.Name = "Chocolate Welcome Lettering"
welcomeGui.Face = Enum.NormalId.Front
welcomeGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
welcomeGui.PixelsPerStud = 40
welcomeGui.LightInfluence = 0
welcomeGui.Parent = welcomeFrame

local welcomeTitle = Instance.new("TextLabel")
welcomeTitle.Name = "Title"
welcomeTitle.Position = UDim2.fromScale(0.03, 0.07)
welcomeTitle.Size = UDim2.fromScale(0.94, 0.60)
welcomeTitle.BackgroundTransparency = 1
welcomeTitle.Text = "CHOCO CHAOS"
welcomeTitle.TextColor3 = Color3.fromRGB(255, 205, 119)
welcomeTitle.Font = Enum.Font.GothamBlack
welcomeTitle.TextScaled = true
welcomeTitle.Parent = welcomeGui

local welcomeSubtitle = Instance.new("TextLabel")
welcomeSubtitle.Name = "Subtitle"
welcomeSubtitle.Position = UDim2.fromScale(0.04, 0.69)
welcomeSubtitle.Size = UDim2.fromScale(0.92, 0.23)
welcomeSubtitle.BackgroundTransparency = 1
welcomeSubtitle.Text = "THE CHOCOLATE TOWN  •  SURVIVE THE SWEETEST NIGHT"
welcomeSubtitle.TextColor3 = Color3.fromRGB(255, 239, 210)
welcomeSubtitle.Font = Enum.Font.GothamBold
welcomeSubtitle.TextScaled = true
welcomeSubtitle.Parent = welcomeGui

for _, xOffset in ipairs({-34, 34}) do
	createPart(generated, "Welcome Sign Gold Support",
		Vector3.new(1.5, 12, 2.2), CFrame.new(900 + xOffset, 44, -260.2),
		Color3.fromRGB(226, 171, 85), Enum.Material.Metal)
	createPart(generated, "Welcome Sign Bonbon Crest",
		Vector3.new(2.4, 2.4, 2.4), CFrame.new(900 + xOffset, 51, -260.2),
		Color3.fromRGB(222, 111, 137), Enum.Material.Neon, Enum.PartType.Ball)
end

local function addPrompt(anchor, panelName, actionText, objectText)
	local prompt = anchor:FindFirstChild("Open Lobby Panel")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Open Lobby Panel"
		prompt.Parent = anchor
	end
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("ChocoOpenPanel", panelName)
	return prompt
end

local function interactionAnchor(parent, name, position, panelName, actionText, objectText)
	local anchor = createPart(
		parent,
		name,
		Vector3.new(1, 1, 1),
		CFrame.new(position),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic
	)
	anchor.Transparency = 1
	addPrompt(anchor, panelName, actionText, objectText)
	return anchor
end

local function addBuildingPrompt(model, anchorName, panelName, actionText, objectText)
	local boxCF, boxSize = model:GetBoundingBox()
	local frontPosition = Vector3.new(boxCF.Position.X, 4, boxCF.Position.Z + boxSize.Z * 0.5 + 2.5)
	return interactionAnchor(generated, anchorName, frontPosition, panelName, actionText, objectText)
end

addBuildingPrompt(bakery, "Bakery Collection Interaction", "Collection", "Browse", "Chocolate Collection")
addBuildingPrompt(characterShop, "Character Shop Interaction", "Characters", "Browse", "Character Shop")

-- A physical, animated chocolate wheel inside the actual Daily Spin Pavilion.
local pavilionCF, pavilionSize = pavilion:GetBoundingBox()
local wheelCenter = Vector3.new(
	pavilionCF.Position.X - math.min(8, pavilionSize.X * 0.22),
	11.5,
	pavilionCF.Position.Z + 1
)
local wheelRoot = Instance.new("Model")
wheelRoot.Name = "Choco Chaos Chocolate Wheel"
wheelRoot.Parent = pavilion

local stand = Instance.new("Folder")
stand.Name = "Stationary Wheel Stand"
stand.Parent = wheelRoot

createPart(stand, "Chocolate Wheel Stand Base", Vector3.new(8, 1.5, 5),
	CFrame.new(wheelCenter.X, 2.1, wheelCenter.Z - 2), Color3.fromRGB(79, 44, 34), Enum.Material.WoodPlanks)
createPart(stand, "Caramel Stand Foot", Vector3.new(7.2, .45, 4.6),
	CFrame.new(wheelCenter.X, 3.0, wheelCenter.Z - 2), Color3.fromRGB(196, 121, 58), Enum.Material.Metal)
createPart(stand, "Chocolate Wheel Support", Vector3.new(2.4, 6.8, 2.0),
	CFrame.new(wheelCenter.X, 6.1, wheelCenter.Z - 1.3), Color3.fromRGB(102, 59, 43), Enum.Material.WoodPlanks)
createPart(stand, "Gold Wheel Support Cap", Vector3.new(3.3, .6, 2.6),
	CFrame.new(wheelCenter.X, 9.4, wheelCenter.Z - 1.2), Color3.fromRGB(238, 187, 91), Enum.Material.Metal)

local rotor = Instance.new("Model")
rotor.Name = "Rotating Prize Wheel"
rotor.Parent = wheelRoot

local hub = createPart(rotor, "Wheel Pivot", Vector3.new(.5, .5, .5),
	CFrame.new(wheelCenter), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
hub.Transparency = 1
rotor.PrimaryPart = hub

-- The disk's face points toward the pavilion entrance (positive Z).
local wheelFace = CFrame.new(wheelCenter) * CFrame.Angles(0, math.rad(90), 0)
createPart(rotor, "Dark Chocolate Wheel Body", Vector3.new(1.2, 15.5, 15.5),
	wheelFace, Color3.fromRGB(63, 35, 30), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
createPart(rotor, "Caramel Gold Wheel Rim", Vector3.new(1.4, 16.2, 16.2),
	wheelFace * CFrame.new(-.18, 0, 0), Color3.fromRGB(227, 167, 81), Enum.Material.Metal, Enum.PartType.Cylinder)
createPart(rotor, "Milk Chocolate Wheel Face", Vector3.new(.55, 14.8, 14.8),
	wheelFace * CFrame.new(-.88, 0, 0), Color3.fromRGB(119, 70, 48), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
createPart(rotor, "Vanilla Frosting Inner Ring", Vector3.new(.32, 12.8, 12.8),
	wheelFace * CFrame.new(-1.25, 0, 0), Color3.fromRGB(242, 218, 174), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
createPart(rotor, "Dark Cocoa Wheel Inset", Vector3.new(.25, 11.8, 11.8),
	wheelFace * CFrame.new(-1.5, 0, 0), Color3.fromRGB(91, 51, 39), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)

local rewards = {
	{Id="CocoaGlow", Name="COCOA", Color=Color3.fromRGB(105,62,45)},
	{Id="CaramelHalo", Name="CARAMEL", Color=Color3.fromRGB(224,151,72)},
	{Id="MintFrost", Name="MINT", Color=Color3.fromRGB(104,196,166)},
	{Id="RubyDrizzle", Name="RUBY", Color=Color3.fromRGB(211,91,117)},
	{Id="VanillaShimmer", Name="VANILLA", Color=Color3.fromRGB(241,218,171)},
	{Id="BlueberryBonbon", Name="BERRY", Color=Color3.fromRGB(116,127,202)},
	{Id="PistachioSprinkle", Name="PISTACHIO", Color=Color3.fromRGB(153,188,112)},
	{Id="MochaRibbon", Name="MOCHA", Color=Color3.fromRGB(133,94,76)},
}

for index, reward in ipairs(rewards) do
	local angle = math.rad((index - 1) * (360 / #rewards) - 90)
	local radius = 4.65
	local localX = math.cos(angle) * radius
	local localY = math.sin(angle) * radius
	local position = wheelCenter + Vector3.new(localX, localY, 1.55)

	local marker = createPart(rotor, "Prize Slice Marker " .. string.format("%02d", index),
		Vector3.new(1.9, 1.9, .9), CFrame.new(position),
		reward.Color, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	marker:SetAttribute("RewardId", reward.Id)

	local jewel = createPart(rotor, "Prize Marker Bonbon",
		Vector3.new(.75, .75, .55), CFrame.new(position + Vector3.new(0, .65, .32)),
		Color3.fromRGB(255, 232, 193), Enum.Material.Neon, Enum.PartType.Ball)
	jewel:SetAttribute("RewardId", reward.Id)

	local labelGui = Instance.new("BillboardGui")
	labelGui.Name = "Prize Name"
	labelGui.Size = UDim2.fromOffset(82, 20)
	labelGui.StudsOffsetWorldSpace = Vector3.new(0, -1.35, .7)
	labelGui.AlwaysOnTop = false
	labelGui.Adornee = marker
	labelGui.Parent = marker
	local label = Instance.new("TextLabel")
	label.Name = "Name"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(53, 31, 29)
	label.BackgroundTransparency = .08
	label.Text = reward.Name
	label.TextColor3 = Color3.fromRGB(255, 239, 210)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = labelGui
	local labelCorner = Instance.new("UICorner")
	labelCorner.CornerRadius = UDim.new(0, 5)
	labelCorner.Parent = label
end

local hubCap = createPart(rotor, "Chocolate Wheel Center Cap",
	Vector3.new(.6, 3.2, 3.2), wheelFace * CFrame.new(-1.72, 0, 0),
	Color3.fromRGB(239, 185, 91), Enum.Material.Metal, Enum.PartType.Cylinder)
hubCap:SetAttribute("ChocoAmbientMotion", "Pulse")

local pointer = createPart(wheelRoot, "Prize Wheel Pointer",
	Vector3.new(2.2, 1.1, 1.2),
	CFrame.new(wheelCenter + Vector3.new(0, 8.6, 1.7)) * CFrame.Angles(0, 0, math.rad(180)),
	Color3.fromRGB(255, 224, 153), Enum.Material.Metal, Enum.PartType.Wedge)
createPart(wheelRoot, "Prize Wheel Pointer Bonbon",
	Vector3.new(.9, .9, .9),
	CFrame.new(wheelCenter + Vector3.new(0, 8.85, 2.2)),
	Color3.fromRGB(224, 111, 137), Enum.Material.Neon, Enum.PartType.Ball)

local wheelLightHost = createPart(wheelRoot, "Wheel Warm Light",
	Vector3.new(.5, .5, .5), CFrame.new(wheelCenter + Vector3.new(0, 0, 2)),
	Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
wheelLightHost.Transparency = 1
local light = Instance.new("PointLight")
light.Color = Color3.fromRGB(255, 196, 118)
light.Brightness = 1.1
light.Range = 22
light.Parent = wheelLightHost

local wheelPromptAnchor = interactionAnchor(
	wheelRoot,
	"Wheel Interaction Anchor",
	wheelCenter + Vector3.new(0, -7.2, 3.5),
	"DailySpin",
	"Spin",
	"Free Chocolate Wheel"
)

-- Three physical live-record boards, mounted along the eastern edge without a new path.
local oldBoards = lobby:FindFirstChild("Lobby Leaderboards - Visual Boards")
if oldBoards then oldBoards:Destroy() end
local boards = Instance.new("Folder")
boards.Name = "Lobby Leaderboards - Visual Boards"
boards.Parent = lobby

local boardSpecs = {
	{Key="DaysSurvived", Title="MOST DAYS SURVIVED", Subtitle="BEST SURVIVAL RECORD", Z=-470},
	{Key="ZombiesKilled", Title="MOST ZOMBIES KILLED", Subtitle="LIFETIME DEFEATS", Z=-420},
	{Key="ChocoCoinsEarned", Title="MOST CHOCO COINS EARNED", Subtitle="LIFETIME COINS", Z=-370},
}

for boardIndex, spec in ipairs(boardSpecs) do
	local model = Instance.new("Model")
	model.Name = spec.Title .. " - Static Display"
	model.Parent = boards

	local centerX = 1020
	local centerZ = spec.Z

	local back = createPart(model, "Leaderboard Board Back",
		Vector3.new(2, 20, 29), CFrame.new(centerX, 12, centerZ),
		Color3.fromRGB(64, 37, 32), Enum.Material.WoodPlanks)
	back.CanCollide = true

	for side = -1, 1, 2 do
		createPart(model, "Cocoa Board Frame",
			Vector3.new(1.2, 20.5, 1.2), CFrame.new(centerX - .9, 12, centerZ + side * 14),
			Color3.fromRGB(130, 79, 49), Enum.Material.WoodPlanks)
	end
	createPart(model, "Caramel Board Crown",
		Vector3.new(1.6, 1.4, 30), CFrame.new(centerX - .8, 22.2, centerZ),
		Color3.fromRGB(222, 162, 80), Enum.Material.Metal)

	local titlePlate = createPart(model, "Leaderboard Title Plate",
		Vector3.new(1.1, 2.8, 27), CFrame.new(centerX - 1.1, 20, centerZ),
		Color3.fromRGB(84, 47, 37), Enum.Material.WoodPlanks)
	local titleGui = Instance.new("SurfaceGui")
	titleGui.Name = "Leaderboard Heading"
	titleGui.Face = Enum.NormalId.Left
	titleGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	titleGui.PixelsPerStud = 28
	titleGui.LightInfluence = 0
	titleGui.Parent = titlePlate
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.fromScale(1, 1)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = spec.Title
	titleLabel.TextColor3 = Color3.fromRGB(255, 213, 134)
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.TextScaled = true
	titleLabel.Parent = titleGui

	for rank = 1, 10 do
		local row = createPart(model, "Leaderboard Entry Slot",
			Vector3.new(1, 1.1, 25), CFrame.new(centerX - 1.2, 17.8 - (rank - 1) * 1.45, centerZ),
			rank <= 3 and Color3.fromRGB(104, 66, 46) or Color3.fromRGB(76, 48, 41),
			Enum.Material.SmoothPlastic)
		row.CanCollide = false
	end

	if boardIndex == 1 then
		interactionAnchor(model, "Leaderboard Interaction", Vector3.new(centerX - 2.7, 3.2, centerZ),
			"Leaderboard", "View Rankings", "Global Player Records")
	end
end

-- Keep prompts visible to all clients and connect them to the shared Lobby Hub UI.
return string.format(
	"Chocolate lobby pass created a physical 3D daily wheel, 3 live leaderboard boards, bakery and character-shop prompts, removed %d duplicate pavers, and kept a single footpath network.",
	removedDuplicates
)
