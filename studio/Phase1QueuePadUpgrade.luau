-- CHOCO CHAOS — queue-pad layout and visual upgrade.
-- Run in Roblox Studio Edit mode AFTER Phase1BakeOrDieLobbyPass.
-- Repositions the four existing pads from the actual ground mosaic bounds,
-- keeps them clear of the main market path, and adds cosmetic-only details.
local Workspace = game:GetService("Workspace")
local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby folder not found")

local ground = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
assert(ground, "Bake Or Die Lobby Ground Mosaic missing; run Phase1BakeOrDieLobbyPass first")

local minX, maxX = math.huge, -math.huge
local minZ, maxZ = math.huge, -math.huge
local tileCount = 0
for _, item in ipairs(ground:GetChildren()) do
	if item:IsA("BasePart") and item:GetAttribute("LobbyGroundTile") == true then
		local halfX, halfZ = item.Size.X / 2, item.Size.Z / 2
		minX = math.min(minX, item.Position.X - halfX)
		maxX = math.max(maxX, item.Position.X + halfX)
		minZ = math.min(minZ, item.Position.Z - halfZ)
		maxZ = math.max(maxZ, item.Position.Z + halfZ)
		tileCount += 1
	end
end
assert(tileCount >= 100, "Lobby ground mosaic is incomplete; found only " .. tileCount .. " ground tiles")

local centerX, centerZ = (minX + maxX) / 2, (minZ + maxZ) / 2
local width, depth = maxX - minX, maxZ - minZ
assert(width >= 320 and depth >= 280, "Lobby floor is too small for four separated queue pads")

local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
if not pads then
	pads = Instance.new("Folder")
	pads.Name = "Square Game Pads - Touch Queues"
	pads.Parent = lobby
end
pads:SetAttribute("QueuePadLayoutVersion", 2)

local CONFIG = {
	{Index = 1, Name = "Solo", Capacity = 1, OffsetX = -112, Accent = Color3.fromRGB(111, 210, 190)},
	{Index = 2, Name = "Duo", Capacity = 2, OffsetX = -38, Accent = Color3.fromRGB(235, 135, 150)},
	{Index = 3, Name = "Trio", Capacity = 3, OffsetX = 38, Accent = Color3.fromRGB(242, 190, 94)},
	{Index = 4, Name = "Squad", Capacity = 4, OffsetX = 112, Accent = Color3.fromRGB(163, 142, 226)},
}
local PAD_SIZE = Vector3.new(34, 1, 34)
local JOIN_SIZE = Vector3.new(16, 1, 10)
local PAD_Y = 1.5
-- Place the pads in the open southern courtyard, clear of the shops and Spin Pavilion path.
local PAD_Z = centerZ + 87

local function ensureFolder(parent, name)
	local folder = parent:FindFirstChild(name)
	if folder and not folder:IsA("Folder") then
		folder:Destroy()
		folder = nil
	end
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

local function ensurePart(parent, name, size, cf, color, material, shape)
	local item = parent:FindFirstChild(name)
	if item and not item:IsA("BasePart") then
		item:Destroy()
		item = nil
	end
	if not item then
		item = Instance.new("Part")
		item.Name = name
		item.Parent = parent
	end
	item.Size = size
	item.CFrame = cf
	item.Anchored = true
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	item.CastShadow = false
	if shape then item.Shape = shape end
	return item
end

local function decorateText(host, name, face, titleText, subtitleText, titleColor)
	local old = host:FindFirstChild(name)
	if old then old:Destroy() end
	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 34
	gui.LightInfluence = 0.15
	gui.Parent = host

	local background = Instance.new("Frame")
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromRGB(54, 34, 33)
	background.BackgroundTransparency = 0.08
	background.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = background

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Position = UDim2.fromScale(0.04, 0.07)
	title.Size = UDim2.fromScale(0.92, 0.55)
	title.BackgroundTransparency = 1
	title.Text = titleText
	title.TextColor3 = titleColor
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.Parent = background

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Position = UDim2.fromScale(0.04, 0.64)
	subtitle.Size = UDim2.fromScale(0.92, 0.25)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = subtitleText
	subtitle.TextColor3 = Color3.fromRGB(255, 231, 192)
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextScaled = true
	subtitle.Parent = background
end

local function decoratePad(model, floor, sign, join, config)
	local old = model:FindFirstChild("ChocoChaos Queue Pad Visuals")
	if old then old:Destroy() end
	local visuals = ensureFolder(model, "ChocoChaos Queue Pad Visuals")
	local accent = config.Accent

	local medallion = ensurePart(
		visuals,
		"Queue Cocoa Medallion",
		Vector3.new(0.16, 10, 10),
		floor.CFrame * CFrame.new(0, 0.58, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(229, 188, 113),
		Enum.Material.Metal,
		Enum.PartType.Cylinder
	)
	medallion.CanCollide, medallion.CanTouch, medallion.CanQuery = false, false, false
	medallion:SetAttribute("ChocoAmbientMotion", "Spin")

	for sideX = -1, 1, 2 do
		for sideZ = -1, 1, 2 do
			local x, z = sideX * 13.5, sideZ * 13.5
			local base = ensurePart(
				visuals,
				"Queue Corner Pylon " .. sideX .. " " .. sideZ,
				Vector3.new(1.15, 1.35, 1.15),
				floor.CFrame * CFrame.new(x, 1.15, z),
				Color3.fromRGB(75, 48, 42),
				Enum.Material.Metal
			)
			base.CanCollide, base.CanTouch, base.CanQuery = false, false, false
			local jewel = ensurePart(
				visuals,
				"Queue Corner Bonbon " .. sideX .. " " .. sideZ,
				Vector3.new(0.62, 0.62, 0.62),
				floor.CFrame * CFrame.new(x, 2.05, z),
				accent,
				Enum.Material.Neon,
				Enum.PartType.Ball
			)
			jewel.CanCollide, jewel.CanTouch, jewel.CanQuery = false, false, false
			jewel:SetAttribute("ChocoAmbientMotion", "Float")
			jewel:SetAttribute("ChocoAmbientAmplitude", 0.035)
		end
	end

	local beaconBase = ensurePart(
		visuals,
		"Queue Beacon Stem",
		Vector3.new(1.05, 3.4, 1.05),
		floor.CFrame * CFrame.new(0, 2.2, -11.5),
		Color3.fromRGB(68, 44, 39),
		Enum.Material.Metal
	)
	beaconBase.CanCollide, beaconBase.CanTouch, beaconBase.CanQuery = false, false, false
	local beacon = ensurePart(
		visuals,
		"Queue Beacon Crystal",
		Vector3.new(1.5, 1.5, 1.5),
		floor.CFrame * CFrame.new(0, 4.65, -11.5),
		accent,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	beacon.CanCollide, beacon.CanTouch, beacon.CanQuery = false, false, false
	beacon:SetAttribute("ChocoAmbientMotion", "Pulse")
	local light = Instance.new("PointLight")
	light.Name = "Queue Beacon Glow"
	light.Color = accent
	light.Brightness = 0.55
	light.Range = 13
	light.Parent = beacon

	decorateText(sign, "ChocoChaos Queue Mode Face", Enum.NormalId.Front,
		string.upper(config.Name), "MATCH QUEUE  •  " .. config.Capacity .. " PLAYER" .. (config.Capacity == 1 and "" or "S"),
		accent)
	decorateText(join, "ChocoChaos Join Surface Text", Enum.NormalId.Top,
		"TOUCH TO JOIN", "OR PRESS E", accent)

	model:SetAttribute("QueuePadIndex", config.Index)
	model:SetAttribute("QueueMode", config.Name)
	model:SetAttribute("QueueCapacity", config.Capacity)
	model:SetAttribute("ChocoChaosQueueVisuals", true)
end

local padCount = 0
for _, config in ipairs(CONFIG) do
	local modelName = string.format("Square Game Pad %02d", config.Index)
	local model = pads:FindFirstChild(modelName)
	if not model then
		model = Instance.new("Model")
		model.Name = modelName
		model.Parent = pads
	end
	assert(model:IsA("Model"), modelName .. " must be a Model")

	local pivot = model:GetPivot()
	local targetX = centerX + config.OffsetX
	local targetPivot = CFrame.new(targetX, pivot.Position.Y == 0 and PAD_Y or pivot.Position.Y, PAD_Z) * pivot.Rotation
	model:PivotTo(targetPivot)

	local floor = ensurePart(model, "Square Pad Floor", PAD_SIZE,
		CFrame.new(targetX, PAD_Y, PAD_Z), Color3.fromRGB(58, 43, 43), Enum.Material.Slate)
	floor.CanCollide, floor.CanTouch, floor.CanQuery = true, true, true
	floor.CastShadow = true

	local center = ensurePart(model, "Square Pad Center", Vector3.new(28, 0.35, 28),
		CFrame.new(targetX, PAD_Y + 0.68, PAD_Z), config.Accent, Enum.Material.Neon)
	center.CanCollide, center.CanTouch, center.CanQuery = false, false, false

	for _, item in ipairs(model:GetChildren()) do
		if item:IsA("BasePart") and item.Name == "Candy Gold Square Border" then
			item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
		end
	end

	local join = ensurePart(model, "Touch to Join " .. config.Index, JOIN_SIZE,
		floor.CFrame * CFrame.new(0, 0, 11.5), config.Accent, Enum.Material.Neon)
	join.CanCollide, join.CanTouch, join.CanQuery = true, true, true

	local sign = ensurePart(model, "Queue Status Sign", Vector3.new(10, 4.5, 0.8),
		floor.CFrame * CFrame.new(0, 5, 0), Color3.fromRGB(54, 35, 34), Enum.Material.WoodPlanks)
	sign.CanCollide, sign.CanTouch, sign.CanQuery = false, false, true
	local legacyBillboard = sign:FindFirstChild("Queue Status")
	if legacyBillboard and legacyBillboard:IsA("BillboardGui") then
		legacyBillboard:Destroy()
	end

	local walls = ensureFolder(model, "Invisible Queue Walls")
	local wallSpecs = {
		{"Queue Wall 1", Vector3.new(1, 26, 36), floor.CFrame * CFrame.new(-17.5, 13.5, 0)},
		{"Queue Wall 2", Vector3.new(1, 26, 36), floor.CFrame * CFrame.new(17.5, 13.5, 0)},
		{"Queue Wall 3", Vector3.new(36, 26, 1), floor.CFrame * CFrame.new(0, 13.5, -17.5)},
		{"Queue Wall 4", Vector3.new(36, 26, 1), floor.CFrame * CFrame.new(0, 13.5, 17.5)},
	}
	for _, spec in ipairs(wallSpecs) do
		local wall = ensurePart(walls, spec[1], spec[2], spec[3], config.Accent, Enum.Material.SmoothPlastic)
		wall.Transparency = 1
		wall.CanCollide, wall.CanTouch, wall.CanQuery = false, false, false
		wall.CastShadow = false
	end

	local joinPrompt = join:FindFirstChild("JoinQueuePrompt")
	if joinPrompt and not joinPrompt:IsA("ProximityPrompt") then joinPrompt:Destroy(); joinPrompt = nil end
	if not joinPrompt then
		joinPrompt = Instance.new("ProximityPrompt")
		joinPrompt.Name = "JoinQueuePrompt"
		joinPrompt.Parent = join
	end
	joinPrompt.ActionText = "Join Queue"
	joinPrompt.ObjectText = config.Name .. " Match"
	joinPrompt.HoldDuration = 0
	joinPrompt.MaxActivationDistance = 12
	joinPrompt.RequiresLineOfSight = false

	local leavePrompt = sign:FindFirstChildOfClass("ProximityPrompt")
	if not leavePrompt then
		leavePrompt = Instance.new("ProximityPrompt")
		leavePrompt.Parent = sign
	end
	leavePrompt.Name = "LeaveQueuePrompt"
	leavePrompt.ActionText = "Leave Queue"
	leavePrompt.ObjectText = config.Name .. " Queue"
	leavePrompt.HoldDuration = 0
	leavePrompt.MaxActivationDistance = 12
	leavePrompt.RequiresLineOfSight = false

	model.PrimaryPart = floor
	decoratePad(model, floor, sign, join, config)
	padCount += 1
end

assert(padCount == 4, "Expected exactly four queue pads")

for _, model in ipairs(pads:GetChildren()) do
	if model:IsA("Model") and model:GetAttribute("QueuePadIndex") then
		local boxCf, boxSize = model:GetBoundingBox()
		local clearance = math.min(
			boxCf.Position.X - boxSize.X / 2 - minX,
			maxX - (boxCf.Position.X + boxSize.X / 2),
			boxCf.Position.Z - boxSize.Z / 2 - minZ,
			maxZ - (boxCf.Position.Z + boxSize.Z / 2)
		)
		assert(clearance >= 45, model.Name .. " is too close to the lobby wall (" .. math.floor(clearance) .. " studs)")
		model:SetAttribute("QueueWallClearanceStuds", math.floor(clearance))
	end
end

return "Four Solo/Duo/Trio/Squad queue pads repositioned into the southern courtyard with at least 45 studs of edge clearance; join plates sit on the near edge of each pad, with touch surfaces, prompts, queue walls and decorative visuals rebuilt safely."
