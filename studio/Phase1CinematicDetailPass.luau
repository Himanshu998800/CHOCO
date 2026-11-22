-- CHOCO CHAOS — cinematic streetscape, lobby and model detail pass.
-- Run in Roblox Studio Edit mode AFTER the existing Phase1PremiumVisualPass.
-- Additive/idempotent: this pass owns only its named detail folders.
-- No existing map geometry, gameplay triggers, prices, weapon balance or zombie stats are changed.

local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local COLORS = {
	Cocoa = Color3.fromRGB(57, 35, 32),
	Dark = Color3.fromRGB(37, 28, 29),
	Milk = Color3.fromRGB(132, 82, 57),
	Cream = Color3.fromRGB(236, 215, 181),
	Stone = Color3.fromRGB(153, 145, 132),
	Steel = Color3.fromRGB(91, 104, 108),
	Gold = Color3.fromRGB(217, 170, 94),
	Coral = Color3.fromRGB(209, 111, 111),
	Mint = Color3.fromRGB(119, 166, 139),
	Blue = Color3.fromRGB(118, 154, 190),
	Warm = Color3.fromRGB(255, 204, 132),
}

local function ownedFolder(parent, name)
	local found = parent:FindFirstChild(name)
	if found and not found:IsA("Folder") then
		found:Destroy()
		found = nil
	end
	if not found then
		found = Instance.new("Folder")
		found.Name = name
		found.Parent = parent
	else
		for _, child in ipairs(found:GetChildren()) do
			child:Destroy()
		end
	end
	return found
end

local function part(parent, name, size, cf, color, material, shape, transparency)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = cf
	item.Anchored = true
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.CastShadow = true
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Transparency = transparency or 0
	if shape then item.Shape = shape end
	item.Parent = parent
	return item
end

local function welded(parent, host, name, size, offset, color, material, shape)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = host.CFrame * CFrame.new(offset)
	item.Anchored = false
	item.Massless = true
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.CastShadow = true
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	if shape then item.Shape = shape end
	item.Parent = parent
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = host
	weld.Part1 = item
	weld.Parent = item
	return item
end

local function addSign(partObject, title, subtitle)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Cinematic Wayfinding"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.Parent = partObject

	local heading = Instance.new("TextLabel")
	heading.Name = "Heading"
	heading.Position = UDim2.fromScale(0.04, 0.08)
	heading.Size = UDim2.fromScale(0.92, 0.52)
	heading.BackgroundTransparency = 1
	heading.Text = title
	heading.TextColor3 = COLORS.Warm
	heading.Font = Enum.Font.GothamBlack
	heading.TextScaled = true
	heading.Parent = gui

	local caption = Instance.new("TextLabel")
	caption.Name = "Subtitle"
	caption.Position = UDim2.fromScale(0.04, 0.62)
	caption.Size = UDim2.fromScale(0.92, 0.25)
	caption.BackgroundTransparency = 1
	caption.Text = subtitle
	caption.TextColor3 = COLORS.Cream
	caption.Font = Enum.Font.GothamMedium
	caption.TextScaled = true
	caption.Parent = gui
end

local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found; open the existing Phase 1 place")
local town = root:FindFirstChild("Town")
local lobby = root:FindFirstChild("Lobby")
assert(town and lobby, "Town or Lobby folder is missing")

-- 1) Road realism: crossing paint, stop line, drains, manhole and curb lighting.
local road = town:FindFirstChild("Main Road")
local roadDetailCount = 0
if road and road:IsA("BasePart") then
	local detail = ownedFolder(town, "ChocoChaos Cinematic Road Dressing")
	local topY = road.Position.Y + road.Size.Y / 2 + 0.055
	local forecourt = town:FindFirstChild("Chocolate Shop Forecourt")
	local crossingZ = forecourt and (forecourt.Position.Z + forecourt.Size.Z / 2 + 5) or -137
	local roadWidth = math.max(24, road.Size.X - 5)
	local roadX = road.Position.X

	-- The existing chocolate shop forecourt sits near the north end of the road.
	-- These flat markings are decorative and never block player movement.
	for index = -3, 3 do
		part(detail, "Pedestrian Crossing Stripe",
			Vector3.new(roadWidth, 0.075, 0.86),
			CFrame.new(roadX, topY, crossingZ + index * 1.75),
			Color3.fromRGB(239, 226, 200), Enum.Material.Concrete)
		roadDetailCount += 1
	end

	part(detail, "Pedestrian Crossing Stop Line",
		Vector3.new(roadWidth, 0.06, 0.24),
		CFrame.new(roadX, topY + 0.008, crossingZ - 7.2),
		COLORS.Cream, Enum.Material.Concrete)
	roadDetailCount += 1

	-- Fine reflective road-edge paint, recessed storm drains and a manhole cover.
	for _, side in ipairs({-1, 1}) do
		local edgeX = roadX + side * (road.Size.X / 2 - 1.15)
		part(detail, "Reflective Road Edge Paint",
			Vector3.new(0.18, 0.045, math.max(20, road.Size.Z - 10)),
			CFrame.new(edgeX, topY + 0.015, road.Position.Z),
			Color3.fromRGB(220, 207, 179), Enum.Material.Concrete)
		for _, zOffset in ipairs({-115, -40, 35, 110, 205}) do
			local grate = part(detail, "Storm Drain Recess",
				Vector3.new(2.4, 0.065, 0.78),
				CFrame.new(roadX + side * (road.Size.X / 2 - 2.1), topY + 0.02, road.Position.Z + zOffset),
				COLORS.Steel, Enum.Material.Metal)
			for bar = -2, 2 do
				part(detail, "Storm Drain Grille Bar",
					Vector3.new(0.1, 0.035, 0.65),
					grate.CFrame * CFrame.new(bar * 0.42, 0.05, 0),
					COLORS.Dark, Enum.Material.Metal)
			end
			roadDetailCount += 1
		end
	end

	local manhole = part(detail, "Town Utility Manhole",
		Vector3.new(2.8, 0.11, 2.8),
		CFrame.new(roadX + 8.5, topY + 0.03, road.Position.Z + 55),
		COLORS.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
	for ring = 1, 2 do
		part(detail, "Manhole Brass Rim " .. ring,
			Vector3.new(3.0 - ring * 0.16, 0.055, 3.0 - ring * 0.16),
			manhole.CFrame * CFrame.new(0, 0.08 + ring * 0.01, 0),
			ring == 1 and COLORS.Dark or COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
	end
	for bar = -2, 2 do
		part(detail, "Manhole Grip Slot",
			Vector3.new(0.09, 0.025, 0.38),
			manhole.CFrame * CFrame.new(bar * 0.36, 0.15, 0),
			COLORS.Dark, Enum.Material.Metal)
	end
	roadDetailCount += 1

	-- Rain-darkened asphalt catches a little light near the road edges.
	-- These shallow, non-collidable glints stay clear of the crosswalk and drain grates.
	local puddleSpecs = {
		{-1, -0.39, 2.4, 5.8}, {1, -0.30, 3.1, 4.6},
		{-1, -0.13, 2.0, 4.2}, {1, 0.08, 2.7, 5.4},
		{-1, 0.25, 3.0, 4.8}, {1, 0.39, 2.2, 5.9},
	}
	for _, spec in ipairs(puddleSpecs) do
		local puddleZ = road.Position.Z + road.Size.Z * spec[2]
		-- Nudge any candidate away from the crossing, stop line and drain grates.
		for _ = 1, 2 do
			if math.abs(puddleZ - crossingZ) < 10 then
				puddleZ += puddleZ < crossingZ and -12 or 12
			end
			for _, drainOffset in ipairs({-115, -40, 35, 110, 205}) do
				local drainZ = road.Position.Z + drainOffset
				if math.abs(puddleZ - drainZ) < 7 then
					puddleZ += puddleZ < drainZ and -9 or 9
				end
			end
		end
		puddleZ = math.clamp(puddleZ, road.Position.Z - road.Size.Z / 2 + 8, road.Position.Z + road.Size.Z / 2 - 8)
		local puddle = part(detail, "Rainwater Asphalt Reflection",
			Vector3.new(spec[3], 0.035, spec[4]),
			CFrame.new(roadX + spec[1] * (road.Size.X * 0.35), topY + 0.012, puddleZ),
			Color3.fromRGB(104, 132, 140), Enum.Material.Glass, Enum.PartType.Ball, 0.42)
		puddle.Reflectance = 0.16
		puddle.CastShadow = false
		roadDetailCount += 1
	end
end

-- 2) Give the current NPC homes some believable utility details without changing them.
local homes = town:FindFirstChild("NPC Homes - loot locations")
local homesDressed = 0
if homes then
	for index, house in ipairs(homes:GetChildren()) do
		if house:IsA("Model") then
			local previousDressing = house:FindFirstChild("ChocoChaos Cinematic Utility Dressing")
			if previousDressing then previousDressing:Destroy() end
			local volume = house:FindFirstChild("House Volume")
			local boxCf, boxSize
			if volume and volume:IsA("BasePart") then
				boxCf, boxSize = volume.CFrame, volume.Size
			else
				boxCf, boxSize = house:GetBoundingBox()
			end
			local center = boxCf.Position
			local baseY = center.Y - boxSize.Y / 2
			local width = boxSize.X
			local depth = boxSize.Z
			local details = ownedFolder(house, "ChocoChaos Cinematic Utility Dressing")

			-- Slim rainwater downpipe along the rear corner, away from the front door.
			local pipeX = center.X + width / 2 - 0.7
			local pipeZ = center.Z + depth / 2 - 0.45
			local pipeHeight = math.clamp(boxSize.Y * 0.72, 7, 11)
			local pipe = part(details, "Copper Rainwater Downpipe",
				Vector3.new(0.42, pipeHeight, 0.42),
				CFrame.new(pipeX, baseY + pipeHeight / 2 + 0.25, pipeZ),
				COLORS.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
			for bracketIndex = 1, 3 do
				local y = baseY + 1.3 + bracketIndex * (pipeHeight - 2) / 3
				part(details, "Rainpipe Wall Bracket",
					Vector3.new(0.9, 0.16, 0.16),
					CFrame.new(pipeX - 0.24, y, pipeZ),
					COLORS.Gold, Enum.Material.Metal)
			end
			part(details, "Rainwater Drain Shoe",
				Vector3.new(0.7, 0.42, 0.7),
				pipe.CFrame * CFrame.new(0, -pipeHeight / 2 - 0.13, 0),
				COLORS.Dark, Enum.Material.Metal, Enum.PartType.Cylinder)

			-- Compact outdoor condenser and vent fins on the rear wall.
			if index % 2 == 0 then
				local unitX = center.X - width * 0.2
				local unitZ = center.Z + depth / 2 + 0.72
				local unit = part(details, "Outdoor Utility Condenser",
					Vector3.new(3.6, 2.5, 1.15),
					CFrame.new(unitX, baseY + 1.65, unitZ),
					COLORS.Steel, Enum.Material.Metal)
				part(details, "Condenser Front Panel",
					Vector3.new(3.2, 2.1, 0.08),
					unit.CFrame * CFrame.new(0, 0, 0.62),
					COLORS.Dark, Enum.Material.Metal)
				for fin = -3, 3 do
					part(details, "Condenser Vent Slat",
						Vector3.new(0.08, 1.72, 0.06),
						unit.CFrame * CFrame.new(fin * 0.38, 0, 0.69),
						COLORS.Steel, Enum.Material.Metal)
				end
				local fan = part(details, "Condenser Fan Hub",
					Vector3.new(0.36, 0.36, 0.2),
					unit.CFrame * CFrame.new(0, 0, 0.76),
					COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
				fan:SetAttribute("ChocoAmbientMotion", "Pulse")
			end

			-- Rear-side service box and conduit create a lived-in utility silhouette.
			if index % 3 == 0 then
				local boxX = center.X - width / 2 + 1.0
				local boxZ = center.Z + depth / 2 + 0.62
				local utilityBox = part(details, "Exterior Utility Junction Box",
					Vector3.new(1.6, 2.3, 0.75),
					CFrame.new(boxX, baseY + 2.1, boxZ),
					COLORS.Milk, Enum.Material.Metal)
				part(details, "Utility Box Label Plate",
					Vector3.new(1.1, 0.54, 0.055),
					utilityBox.CFrame * CFrame.new(0, 0.45, 0.42),
					COLORS.Cream, Enum.Material.SmoothPlastic)
				for indicator = 1, 2 do
					local lamp = part(details, "Utility Status Lamp " .. indicator,
						Vector3.new(0.16, 0.16, 0.08),
						utilityBox.CFrame * CFrame.new(-0.32 + indicator * 0.52, -0.38, 0.44),
						indicator == 1 and COLORS.Mint or COLORS.Coral,
						Enum.Material.Neon, Enum.PartType.Ball)
					lamp:SetAttribute("ChocoAmbientMotion", "Pulse")
				end
			end
			house:SetAttribute("ChocoChaosCinematicDressing", true)
			homesDressed += 1
		end
	end
end

-- 3) Dress the actual lobby perimeter.
-- BakeOrDieLobbyPass replaces the legacy Lobby Floor with marked ground tiles,
-- so derive placement from the tile mosaic when the old floor part is absent.
local lobbyFloor = lobby:FindFirstChild("Lobby Floor")
local lobbyFrame
local floorSize
if lobbyFloor and lobbyFloor:IsA("BasePart") then
	lobbyFrame = lobbyFloor.CFrame
	floorSize = lobbyFloor.Size
else
	local mosaic = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
	assert(mosaic, "Lobby Floor and Bake Or Die Lobby Ground Mosaic are both missing")
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	local topY, thickness, tileCount = -math.huge, nil, 0
	for _, tile in ipairs(mosaic:GetChildren()) do
		if tile:IsA("BasePart") and tile:GetAttribute("LobbyGroundTile") == true then
			minX = math.min(minX, tile.Position.X - tile.Size.X / 2)
			maxX = math.max(maxX, tile.Position.X + tile.Size.X / 2)
			minZ = math.min(minZ, tile.Position.Z - tile.Size.Z / 2)
			maxZ = math.max(maxZ, tile.Position.Z + tile.Size.Z / 2)
			topY = math.max(topY, tile.Position.Y + tile.Size.Y / 2)
			thickness = thickness or tile.Size.Y
			tileCount += 1
		end
	end
	assert(tileCount >= 100, "Lobby ground mosaic is incomplete; found only " .. tileCount .. " marked tiles")
	floorSize = Vector3.new(maxX - minX, thickness or 6, maxZ - minZ)
	lobbyFrame = CFrame.new((minX + maxX) / 2, topY - floorSize.Y / 2, (minZ + maxZ) / 2)
end

local lobbyDetail = ownedFolder(lobby, "ChocoChaos Cinematic Lobby Dressing")
local lobbyProps = 0
local promenadeX = math.max(10, math.min(floorSize.X * 0.39, floorSize.X / 2 - 16))

local function lobbyAnchor(localX, localZ, yaw)
	return lobbyFrame
		* CFrame.new(localX, floorSize.Y / 2 + 0.025, localZ)
		* CFrame.Angles(0, yaw or 0, 0)
end

local function bench(anchor)
	part(lobbyDetail, "Cocoa Market Bench Seat",
		Vector3.new(9, 0.48, 2.2), anchor * CFrame.new(0, 1.9, 0),
		COLORS.Milk, Enum.Material.WoodPlanks)
	part(lobbyDetail, "Cocoa Market Bench Back",
		Vector3.new(9, 2.0, 0.48), anchor * CFrame.new(0, 3.0, 0.86),
		COLORS.Cocoa, Enum.Material.WoodPlanks)
	for _, x in ipairs({-3.5, 3.5}) do
		part(lobbyDetail, "Bench Forged Support",
			Vector3.new(0.45, 1.8, 1.5), anchor * CFrame.new(x, 0.9, 0),
			COLORS.Steel, Enum.Material.Metal)
	end
	lobbyProps += 3
end

local function planter(anchor)
	part(lobbyDetail, "Market Planter Stone Base",
		Vector3.new(6, 1.4, 5), anchor * CFrame.new(0, 0.7, 0),
		COLORS.Cocoa, Enum.Material.WoodPlanks)
	for _, offset in ipairs({
		Vector3.new(-1.2, 2.3, 0), Vector3.new(1.1, 2.4, 0.25),
		Vector3.new(0, 2.8, -0.65), Vector3.new(0.1, 2.2, 0.8),
	}) do
		local leaf = part(lobbyDetail, "Market Planter Foliage",
			Vector3.new(2.6, 2.5, 2.6), anchor * CFrame.new(offset),
			COLORS.Mint, Enum.Material.Grass, Enum.PartType.Ball)
		leaf:SetAttribute("ChocoAmbientMotion", "Sway")
		leaf:SetAttribute("ChocoAmbientAmplitude", 0.045)
	end
	lobbyProps += 1
end

local function wayfinding(anchor, title, subtitle)
	local post = part(lobbyDetail, "Market Wayfinding Sign Post",
		Vector3.new(0.55, 9, 0.55), anchor * CFrame.new(0, 4.5, 0),
		COLORS.Dark, Enum.Material.Metal)
	local board = part(lobbyDetail, "Market Wayfinding Enamel Board",
		Vector3.new(8.5, 3.4, 0.72), post.CFrame * CFrame.new(0, 3.1, 0),
		COLORS.Cocoa, Enum.Material.Metal)
	addSign(board, title, subtitle)
	part(lobbyDetail, "Market Sign Gold Cap",
		Vector3.new(1.0, 0.2, 1.0), post.CFrame * CFrame.new(0, 5.15, 0),
		COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	lobbyProps += 2
end

-- Side promenades remain clear of the central queues, bakery counter and showroom.
-- X spacing is relative to the floor size; Z offsets distribute seating, planting and signs.
bench(lobbyAnchor(-promenadeX, floorSize.Z * 0.02, math.rad(-90)))
bench(lobbyAnchor(promenadeX, floorSize.Z * 0.02, math.rad(90)))
planter(lobbyAnchor(-promenadeX, floorSize.Z * 0.29))
planter(lobbyAnchor(promenadeX, floorSize.Z * 0.29))
wayfinding(lobbyAnchor(-promenadeX, floorSize.Z * 0.43, math.rad(-90)), "MARKET", "BAKERY  •  COLLECTION")
wayfinding(lobbyAnchor(promenadeX, floorSize.Z * 0.43, math.rad(90)), "PLAY", "MATCH QUEUES  •  REWARDS")

-- 4) Add profile-specific candy armor/face details to the generated character rigs.
local rigFolders = {
	"ChocoChaosZombieTemplates",
	"ChocoChaosBossTemplates",
	"ChocoChaosCharacterTemplates",
	"ChocoChaosCustomerTemplates",
}
local rigsEnhanced = 0
for _, folderName in ipairs(rigFolders) do
	local source = ServerStorage:FindFirstChild(folderName)
	if source then
		for _, model in ipairs(source:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedRig") == true then
				local head = model:FindFirstChild("Head")
				local torso = model:FindFirstChild("Torso")
				if head and torso and head:IsA("BasePart") and torso:IsA("BasePart") then
					local detail = ownedFolder(model, "ChocoChaosRoleDetailUpgrade")
					local scale = math.clamp(tonumber(model:GetAttribute("ChocoChaosRigScale")) or 1, 0.55, 2.5)
					local profile = model:GetAttribute("ChocoAnimationProfile") or model:GetAttribute("RigCategory") or "Walker"
					local hash = 0
					for index = 1, #model.Name do hash += string.byte(model.Name, index) end
					local accent = ({COLORS.Gold, COLORS.Coral, COLORS.Mint, COLORS.Blue})[(hash % 4) + 1]

					-- Brow ridge, tiny icing teeth and cheek studs are stylized, not graphic.
					welded(detail, head, "Candy Brow Ridge",
						Vector3.new(1.12, 0.17, 0.16) * scale,
						Vector3.new(0, 0.26, -0.53) * scale,
						COLORS.Dark, Enum.Material.SmoothPlastic)
					for side = -1, 1, 2 do
						welded(detail, head, "Bonbon Cheek Stud " .. side,
							Vector3.new(0.16, 0.16, 0.14) * scale,
							Vector3.new(side * 0.72, -0.12, -0.51) * scale,
							accent, Enum.Material.Neon, Enum.PartType.Ball)
					end

					if profile == "Runner" then
						-- A candy racing band gives the quick silhouette an unmistakable identity.
						welded(detail, head, "Runner Cocoa Racing Band",
							Vector3.new(1.9, 0.2, 0.48) * scale,
							Vector3.new(0, 0.38, -0.16) * scale,
							COLORS.Coral, Enum.Material.Fabric)
						welded(detail, torso, "Runner Shoulder Strap",
							Vector3.new(0.16, 1.55, 0.13) * scale,
							Vector3.new(0.48, 0.05, -0.55) * scale,
							COLORS.Gold, Enum.Material.Metal)
					elseif profile == "Heavy" then
						for side = -1, 1, 2 do
							welded(detail, torso, "Heavy Cocoa Pauldron " .. side,
								Vector3.new(0.92, 0.52, 1.12) * scale,
								Vector3.new(side * 0.84, 0.68, 0) * scale,
								COLORS.Steel, Enum.Material.Metal)
							welded(detail, torso, "Heavy Shoulder Candy Rivet " .. side,
								Vector3.new(0.2, 0.2, 0.16) * scale,
								Vector3.new(side * 0.84, 0.72, -0.58) * scale,
								COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball)
						end
					elseif profile == "Crawler" then
						for side = -1, 1, 2 do
							local arm = model:FindFirstChild(side < 0 and "Left Arm" or "Right Arm")
							if arm and arm:IsA("BasePart") then
								welded(detail, arm, "Crawler Wrist Wrap " .. side,
									Vector3.new(1.06, 0.28, 1.06) * scale,
									Vector3.new(0, -0.62, 0) * scale,
									COLORS.Coral, Enum.Material.Fabric)
							end
						end
						welded(detail, torso, "Crawler Shoulder Spine",
							Vector3.new(1.35, 0.28, 0.26) * scale,
							Vector3.new(0, 0.66, 0.45) * scale,
							COLORS.Dark, Enum.Material.Metal)
					elseif profile == "Exploder" then
						local core = welded(detail, torso, "Exploder Glazed Cocoa Core",
							Vector3.new(0.86, 0.86, 0.34) * scale,
							Vector3.new(0, 0.12, -0.62) * scale,
							COLORS.Coral, Enum.Material.Neon, Enum.PartType.Ball)
						for stud = 1, 4 do
							local angle = math.pi * 2 * stud / 4
							welded(detail, torso, "Exploder Core Frame Stud " .. stud,
								Vector3.new(0.18, 0.18, 0.15) * scale,
								Vector3.new(math.cos(angle) * 0.62, 0.12 + math.sin(angle) * 0.62, -0.6) * scale,
								COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
						end
					elseif profile == "Boss" then
						for side = -1, 1, 2 do
							welded(detail, head, "Boss Crown Side Crest " .. side,
								Vector3.new(0.28, 0.95, 0.3) * scale,
								Vector3.new(side * 0.66, 0.66, 0) * scale,
								accent, Enum.Material.Metal, Enum.PartType.Ball)
						end
						welded(detail, torso, "Boss Mantle Gold Edge",
							Vector3.new(1.75, 0.16, 1.0) * scale,
							Vector3.new(0, 0.82, 0.44) * scale,
							COLORS.Gold, Enum.Material.Metal)
					end
					model:SetAttribute("ChocoChaosRoleVisuals", true)
					rigsEnhanced += 1
				end
			end
		end
	end
end

-- 5) Give generated fantasy weapons a stronger candy-tech identity. Decorative only.
local weaponFolder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
local weaponsEnhanced = 0
if weaponFolder then
	for _, tool in ipairs(weaponFolder:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosGeneratedTemplate") == true then
			local handle = tool:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				local detail = ownedFolder(tool, "ChocoChaosCandyTechDetailUpgrade")
				local class = tool:GetAttribute("WeaponClass") or "Blaster"
				local accent = class == "Magic" and COLORS.Blue
					or class == "Energy" and COLORS.Mint
					or class == "HeavyEnergy" and COLORS.Coral
					or class == "Melee" and COLORS.Gold
					or COLORS.Coral

				if class == "Melee" then
					welded(detail, handle, "Candy Guard Jewel",
						Vector3.new(0.34, 0.34, 0.18), Vector3.new(0, 0.42, -0.74),
						COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball)
					welded(detail, handle, "Wafer Grip Inlay",
						Vector3.new(0.18, 0.72, 0.14), Vector3.new(0, -0.18, 0.12),
						accent, Enum.Material.Metal)
				else
					welded(detail, handle, "Candy-Tech Core Window",
						Vector3.new(0.42, 0.1, 0.62), Vector3.new(0, 0.7, -1.12),
						accent, Enum.Material.Neon)
					-- Four slim rails form an open frame without covering the glowing window.
					for side = -1, 1, 2 do
						welded(detail, handle, "Enamel Crest Side Rail " .. side,
							Vector3.new(0.08, 0.13, 0.78), Vector3.new(side * 0.25, 0.7, -1.12),
							COLORS.Gold, Enum.Material.Metal)
						welded(detail, handle, "Wafer Inlay Rail " .. side,
							Vector3.new(0.1, 0.1, 1.2), Vector3.new(side * 0.58, 0.36, -1.48),
							COLORS.Cream, Enum.Material.SmoothPlastic)
					end
					for edge = -1, 1, 2 do
						welded(detail, handle, "Enamel Crest Edge Rail " .. edge,
							Vector3.new(0.58, 0.12, 0.08), Vector3.new(0, 0.7 + edge * 0.25, -1.12),
							COLORS.Gold, Enum.Material.Metal)
					end
				end
				for pearl = 1, 3 do
					welded(detail, handle, "Candy Status Pearl " .. pearl,
						Vector3.new(0.14, 0.14, 0.14),
						Vector3.new((pearl - 2) * 0.28, 0.9, -1.12),
						accent, Enum.Material.Neon, Enum.PartType.Ball)
				end
				tool:SetAttribute("ChocoChaosRoleVisuals", true)
				weaponsEnhanced += 1
			end
		end
	end
end

-- 6) Add premium foil seals to generated chocolate catalog models and visible samples.
local chocolateEnhanced = 0
local function detailChocolate(container)
	for _, model in ipairs(container:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedChocolate") == true then
			local previousFoil = model:FindFirstChild("ChocoChaosFoilSealUpgrade")
			if previousFoil then previousFoil:Destroy() end
			local boxCf, boxSize = model:GetBoundingBox()
			if boxSize.Magnitude > 0 then
				local detail = ownedFolder(model, "ChocoChaosFoilSealUpgrade")
				local index = tonumber(model:GetAttribute("CatalogIndex")) or 1
				local accent = ({COLORS.Gold, COLORS.Coral, COLORS.Mint, COLORS.Blue})[((index - 1) % 4) + 1]
				local center = boxCf.Position
				local y = center.Y + boxSize.Y / 2 + 0.11
				local z = center.Z - boxSize.Z / 2 - 0.02
				local seal = part(detail, "Raised Bonbon Foil Seal",
					Vector3.new(0.32, 0.16, 0.32),
					CFrame.new(center.X, y, center.Z),
					accent, Enum.Material.Metal, Enum.PartType.Cylinder)
				seal:SetAttribute("ChocoAmbientMotion", "Spin")
				for side = -1, 1, 2 do
					part(detail, "Gold Foil Wrapper Fold",
						Vector3.new(0.17, math.max(0.4, boxSize.Y * 0.55), math.min(0.32, boxSize.Z)),
						CFrame.new(center.X + side * (boxSize.X / 2 + 0.07), center.Y, center.Z),
						COLORS.Gold, Enum.Material.Metal)
				end
				part(detail, "Chocolate Maker's Mark",
					Vector3.new(math.clamp(boxSize.X * 0.32, 0.36, 0.85), 0.055, 0.05),
					CFrame.new(center.X, center.Y, z),
					COLORS.Cream, Enum.Material.Metal)
				model:SetAttribute("ChocoChaosRoleVisuals", true)
				chocolateEnhanced += 1
			end
		end
	end
end

local catalog = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
if catalog then detailChocolate(catalog) end
local kiosk = lobby:FindFirstChild("Choco Bakery Kiosk")
local samples = kiosk and kiosk:FindFirstChild("Chocolate Counter Samples")
if samples then detailChocolate(samples) end

-- 7) Finish pickup items, salvage props and the Town Scrapper with readable visual labels.
local pickupModelsEnhanced = 0
local itemModelsFolder = ServerStorage:FindFirstChild("ChocoChaosItemModels")
local pickupIds = {
	"Bandage", "FirstAidKit", "RevivalKit", "HealingPotion",
	"SpeedBoostPotion", "JumpBoostPotion", "DamageBoostPotion", "TurretAmmoBox",
}
local pickupAccents = {COLORS.Cream, COLORS.Coral, COLORS.Blue, COLORS.Mint, COLORS.Gold, COLORS.Blue, COLORS.Coral, COLORS.Gold}
if itemModelsFolder then
	for index, id in ipairs(pickupIds) do
		local model = itemModelsFolder:FindFirstChild(id)
		if model and model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedItemModel") == true then
			local previous = model:FindFirstChild("ChocoChaosPickupDetailUpgrade")
			if previous then previous:Destroy() end
			local boxCf, boxSize = model:GetBoundingBox()
			if boxSize.Magnitude > 0 then
				local detail = ownedFolder(model, "ChocoChaosPickupDetailUpgrade")
				local center = boxCf.Position
				local badgeWidth = math.clamp(boxSize.X * 0.9, 0.9, 2.5)
				local badgeHeight = math.clamp(boxSize.Y * 0.28, 0.38, 0.72)
				local plaque = part(detail, "Pickup Enamel Nameplate",
					Vector3.new(badgeWidth, badgeHeight, 0.09),
					CFrame.new(center.X, center.Y, center.Z - boxSize.Z / 2 - 0.08),
					COLORS.Cocoa, Enum.Material.Metal)
				local displayName = tostring(model:GetAttribute("DisplayName") or id)
				addSign(plaque, string.upper(displayName), "SUPPLY PICKUP")
				local topper = part(detail, "Pickup Candy Signal Gem",
					Vector3.new(0.24, 0.24, 0.24),
					CFrame.new(center.X, center.Y + boxSize.Y / 2 + 0.15, center.Z),
					pickupAccents[index], Enum.Material.Neon, Enum.PartType.Ball)
				topper:SetAttribute("ChocoAmbientMotion", "Float")
				topper:SetAttribute("ChocoAmbientAmplitude", 0.025)
				model:SetAttribute("ChocoChaosRoleVisuals", true)
				pickupModelsEnhanced += 1
			end
		end
	end
end

local salvageModelsEnhanced = 0
local salvageIds = {"WoodenChair", "WoodenTable", "WallPainting", "MetalCan", "MetalLamp", "MetalShelf"}
local function decorateSalvageModel(model)
	if not model:IsA("Model") or model:GetAttribute("Salvageable") ~= true then return end
	local previous = model:FindFirstChild("ChocoChaosSalvageDetailUpgrade")
	if previous then previous:Destroy() end
	local boxCf, boxSize = model:GetBoundingBox()
	if boxSize.Magnitude <= 0 then return end
	local detail = ownedFolder(model, "ChocoChaosSalvageDetailUpgrade")
	local center = boxCf.Position
	local scrapType = tostring(model:GetAttribute("ScrapType") or "Wood")
	local yieldAmount = tonumber(model:GetAttribute("ScrapYield")) or 1
	local accent = scrapType == "Metal" and COLORS.Mint or COLORS.Gold
	local plaque = part(detail, "Salvage Enamel Label",
		Vector3.new(math.clamp(boxSize.X * 0.45, 0.8, 1.9), 0.42, 0.08),
		CFrame.new(center.X, center.Y + boxSize.Y * 0.12, center.Z - boxSize.Z / 2 - 0.06),
		COLORS.Dark, Enum.Material.Metal)
	addSign(plaque, string.upper(scrapType), "+" .. tostring(yieldAmount) .. " MATERIAL")
	for side = -1, 1, 2 do
		part(detail, "Salvage Brass Corner Cap " .. side,
			Vector3.new(0.12, 0.18, 0.12),
			CFrame.new(center.X + side * math.min(boxSize.X * 0.4, 0.9), center.Y + boxSize.Y / 2 + 0.04, center.Z),
			accent, Enum.Material.Metal, Enum.PartType.Ball)
	end
	model:SetAttribute("ChocoChaosRoleVisuals", true)
	salvageModelsEnhanced += 1
end

local salvageFolder = ServerStorage:FindFirstChild("ChocoChaosSalvageTemplates")
if salvageFolder then
	for _, id in ipairs(salvageIds) do
		local model = salvageFolder:FindFirstChild(id)
		if model then decorateSalvageModel(model) end
	end
end
if homes then
	for _, home in ipairs(homes:GetChildren()) do
		local props = home:IsA("Model") and home:FindFirstChild("ChocoChaosSalvageProps")
		if props then
			for _, model in ipairs(props:GetChildren()) do decorateSalvageModel(model) end
		end
	end
end

local scrapperEnhanced = 0
local scrapper = town:FindFirstChild("ChocoChaosScrapper")
if scrapper and scrapper:IsA("Model") then
	local previous = scrapper:FindFirstChild("ChocoChaosScrapperVisualUpgrade")
	if previous then previous:Destroy() end
	local boxCf, boxSize = scrapper:GetBoundingBox()
	if boxSize.Magnitude > 0 then
		local detail = ownedFolder(scrapper, "ChocoChaosScrapperVisualUpgrade")
		local center = boxCf.Position
		local sign = part(detail, "Town Scrapper Enamel Sign",
			Vector3.new(math.max(4.5, boxSize.X * 0.85), 1.15, 0.18),
			CFrame.new(center.X, center.Y + boxSize.Y / 2 + 0.85, center.Z - boxSize.Z / 2 - 0.12),
			COLORS.Cocoa, Enum.Material.Metal)
		addSign(sign, "TOWN SCRAPPER", "WOOD  +  METAL")
		for side = -1, 1, 2 do
			local lamp = part(detail, "Scrapper Status Jewel " .. side,
				Vector3.new(0.26, 0.26, 0.26),
				CFrame.new(center.X + side * math.min(boxSize.X * 0.38, 2.6), center.Y + boxSize.Y / 2 + 0.12, center.Z - boxSize.Z / 2 - 0.16),
				side == -1 and COLORS.Mint or COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball)
			lamp:SetAttribute("ChocoAmbientMotion", "Pulse")
		end
		scrapper:SetAttribute("ChocoChaosRoleVisuals", true)
		scrapperEnhanced += 1
	end
end

print(string.format(
	"[CHOCO CHAOS] Cinematic detail pass complete: %d road details, %d NPC homes, %d lobby props, %d rigs, %d fantasy weapons, %d chocolates, %d pickup models, %d salvage props/templates and %d scrapper models enhanced.",
	roadDetailCount, homesDressed, lobbyProps, rigsEnhanced, weaponsEnhanced, chocolateEnhanced, pickupModelsEnhanced, salvageModelsEnhanced, scrapperEnhanced
))
