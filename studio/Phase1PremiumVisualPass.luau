-- CHOCO CHAOS — premium world and catalog visual pass.
-- Run in Roblox Studio Edit mode AFTER the base map, lobby, creature, chocolate,
-- weapon and existing polish generators have been applied.
-- Additive/idempotent: only folders owned by this pass are refreshed.
-- Existing map geometry, gameplay prompts, custom assets and balance values stay untouched.

local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local PALETTE = {
	Cocoa = Color3.fromRGB(66, 38, 34),
	Dark = Color3.fromRGB(42, 28, 28),
	Milk = Color3.fromRGB(139, 86, 59),
	Cream = Color3.fromRGB(245, 221, 183),
	Gold = Color3.fromRGB(221, 174, 94),
	Coral = Color3.fromRGB(215, 119, 116),
	Mint = Color3.fromRGB(137, 190, 165),
	Blue = Color3.fromRGB(132, 174, 203),
	Warm = Color3.fromRGB(255, 207, 139),
}

local function refreshFolder(parent, name)
	local current = parent:FindFirstChild(name)
	if current and not current:IsA("Folder") then
		current:Destroy()
		current = nil
	end
	if not current then
		current = Instance.new("Folder")
		current.Name = name
		current.Parent = parent
	else
		for _, child in ipairs(current:GetChildren()) do
			child:Destroy()
		end
	end
	return current
end

local function makePart(parent, name, size, cf, color, material, shape)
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
	if shape then item.Shape = shape end
	item.Parent = parent
	return item
end

local function makeAttached(parent, host, name, size, offset, color, material, shape)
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

local function addSurfaceText(part, text, color)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Premium Sign Surface"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 48
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Name = "Sign Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or PALETTE.Cream
	label.TextStrokeTransparency = 0.65
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = surface
end

-- 1. Give every generated zombie, boss and character a stronger silhouette.
local rigFolderNames = {
	"ChocoChaosZombieTemplates",
	"ChocoChaosBossTemplates",
	"ChocoChaosCharacterTemplates",
	"ChocoChaosCustomerTemplates",
}
local rigsEnhanced = 0
for _, folderName in ipairs(rigFolderNames) do
	local source = ServerStorage:FindFirstChild(folderName)
	if source then
		for _, model in ipairs(source:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedRig") == true then
				local torso = model:FindFirstChild("Torso")
				local head = model:FindFirstChild("Head")
				if torso and torso:IsA("BasePart") and head and head:IsA("BasePart") then
					local details = refreshFolder(model, "ChocoChaosPremiumModelPolish")
					local scale = tonumber(model:GetAttribute("ChocoChaosRigScale")) or 1
					local hash = 0
					for index = 1, #model.Name do
						hash += string.byte(model.Name, index)
					end
					local accents = {PALETTE.Gold, PALETTE.Coral, PALETTE.Mint, PALETTE.Blue}
					local accent = accents[(hash % #accents) + 1]
					local category = model:GetAttribute("RigCategory") or "Walker"

					-- Off-centre armour and a utility pack create a distinct, readable outline.
					local side = hash % 2 == 0 and -1 or 1
					makeAttached(details, torso, "Asymmetric Cocoa Shoulder Guard",
						Vector3.new(0.82, 0.48, 1.08) * scale,
						Vector3.new(side * 0.83, 0.72, 0.02) * scale,
						PALETTE.Cocoa, Enum.Material.Metal)
					makeAttached(details, torso, "Shoulder Enamel Crest",
						Vector3.new(0.34, 0.34, 0.18) * scale,
						Vector3.new(side * 0.83, 0.74, -0.57) * scale,
						accent, Enum.Material.Neon, Enum.PartType.Ball)
					makeAttached(details, torso, "Diagonal Wafer Sash",
						Vector3.new(0.18, 1.38, 0.16) * scale,
						Vector3.new(-side * 0.47, -0.02, -0.57) * scale,
						PALETTE.Gold, Enum.Material.Metal)
					makeAttached(details, torso, "Small Chest Candy Seal",
						Vector3.new(0.25, 0.25, 0.12) * scale,
						Vector3.new(side * 0.48, 0.05, -0.61) * scale,
						accent, Enum.Material.Neon, Enum.PartType.Ball)

					if category == "Runner" or category == "Heavy" or category == "Exploder" or category == "Boss" then
						makeAttached(details, torso, "Back Cocoa Canister",
							Vector3.new(0.76, 0.92, 0.42) * scale,
							Vector3.new(0, 0.06, 0.68) * scale,
							PALETTE.Dark, Enum.Material.Metal)
						makeAttached(details, torso, "Canister Signal Gem",
							Vector3.new(0.28, 0.28, 0.18) * scale,
							Vector3.new(0, 0.2, 0.91) * scale,
							accent, Enum.Material.Neon, Enum.PartType.Ball)
					end

					makeAttached(details, head, "Premium Candy Forehead Stud",
						Vector3.new(0.3, 0.22, 0.16) * scale,
						Vector3.new(0, 0.38, -0.51) * scale,
						PALETTE.Warm, Enum.Material.Neon, Enum.PartType.Ball)

					if category == "Boss" then
						for crownSide = -1, 1, 2 do
							makeAttached(details, head, "Boss Crown Flare " .. crownSide,
								Vector3.new(0.25, 0.82, 0.28) * scale,
								Vector3.new(crownSide * 0.58, 0.74, 0) * scale,
								accent, Enum.Material.Metal, Enum.PartType.Wedge)
						end
					end
					model:SetAttribute("ChocoChaosPremiumVisuals", true)
					rigsEnhanced += 1
				end
			end
		end
	end
end

-- 2. Add individual enamel details to generated fantasy blasters and melee tools.
-- These are decorative, not mechanical or balance changes.
local weaponFolder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
local weaponsEnhanced = 0
if weaponFolder then
	for _, tool in ipairs(weaponFolder:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosGeneratedTemplate") == true then
			local handle = tool:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				local details = refreshFolder(tool, "ChocoChaosPremiumWeaponPolish")
				local id = string.lower(tool.Name)
				local accent = string.find(id, "frost") and PALETTE.Blue
					or string.find(id, "syrup") and PALETTE.Coral
					or string.find(id, "cocoa") and PALETTE.Gold
					or PALETTE.Mint

				makeAttached(details, handle, "Raised Enamel Weapon Crest",
					Vector3.new(0.42, 0.1, 0.58), Vector3.new(0, 0.54, -0.92),
					PALETTE.Cream, Enum.Material.Metal, Enum.PartType.Ball)
				for rivet = -1, 1, 2 do
					makeAttached(details, handle, "Side Candy Rivet " .. rivet,
						Vector3.new(0.16, 0.16, 0.16), Vector3.new(rivet * 0.52, 0.16, -0.86),
						accent, Enum.Material.Neon, Enum.PartType.Ball)
				end

				if tool.Name == "Knife" or tool.Name == "Sword" then
					makeAttached(details, handle, "Wafer Guard Gold Inlay",
						Vector3.new(0.9, 0.1, 0.12), Vector3.new(0, 0.3, -0.67),
						PALETTE.Gold, Enum.Material.Metal)
				else
					makeAttached(details, handle, "Candy Power Cell Window",
						Vector3.new(0.28, 0.08, 0.58), Vector3.new(0, -0.63, -1.04),
						accent, Enum.Material.Neon)
					for lightIndex = 1, 3 do
						makeAttached(details, handle, "Energy Status Pearl " .. lightIndex,
							Vector3.new(0.13, 0.13, 0.13),
							Vector3.new((lightIndex - 2) * 0.22, 0.52, -1.22),
							PALETTE.Warm, Enum.Material.Neon, Enum.PartType.Ball)
					end
				end
				tool:SetAttribute("ChocoChaosPremiumVisuals", true)
				weaponsEnhanced += 1
			end
		end
	end
end

-- 3. Finish all generated chocolate models with a signature topper and foil mark.
local chocolateFolder = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
local chocolatesEnhanced = 0
if chocolateFolder then
	for _, model in ipairs(chocolateFolder:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedChocolate") == true then
			local baseParts = {}
			for _, child in ipairs(model:GetChildren()) do
				if child:IsA("BasePart") then table.insert(baseParts, child) end
			end
			if #baseParts > 0 then
				local minX, maxX = math.huge, -math.huge
				local minY, maxY = math.huge, -math.huge
				local minZ, maxZ = math.huge, -math.huge
				for _, item in ipairs(baseParts) do
					local half = item.Size / 2
					minX, maxX = math.min(minX, item.Position.X - half.X), math.max(maxX, item.Position.X + half.X)
					minY, maxY = math.min(minY, item.Position.Y - half.Y), math.max(maxY, item.Position.Y + half.Y)
					minZ, maxZ = math.min(minZ, item.Position.Z - half.Z), math.max(maxZ, item.Position.Z + half.Z)
				end
				local details = refreshFolder(model, "ChocoChaosPremiumChocolatePolish")
				local index = tonumber(model:GetAttribute("CatalogIndex")) or 1
				local accents = {PALETTE.Gold, PALETTE.Coral, PALETTE.Mint, PALETTE.Blue}
				local accent = accents[((index - 1) % #accents) + 1]
				local centerX = (minX + maxX) / 2
				local frontZ = minZ - 0.055
				local topY = maxY + 0.07
				local topper = makePart(details, "Signature Bonbon Topper",
					Vector3.new(0.3, 0.3, 0.3),
					CFrame.new(centerX, topY + 0.12, (minZ + maxZ) / 2),
					accent, Enum.Material.Neon, Enum.PartType.Ball)
				topper:SetAttribute("ChocoAmbientMotion", "Float")
				topper:SetAttribute("ChocoAmbientAmplitude", 0.035)
				makePart(details, "Front Foil Flavor Mark",
					Vector3.new(math.clamp((maxX - minX) * 0.38, 0.35, 0.9), 0.07, 0.045),
					CFrame.new(centerX, minY + (maxY - minY) * 0.58, frontZ),
					PALETTE.Gold, Enum.Material.Metal)
				for pearl = -1, 1 do
					makePart(details, "Sugar Pearl Accent " .. pearl,
						Vector3.new(0.13, 0.13, 0.13),
						CFrame.new(centerX + pearl * 0.25, topY + 0.08, (minZ + maxZ) / 2 + 0.2),
						PALETTE.Cream, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
				end
				model:SetAttribute("ChocoChaosPremiumVisuals", true)
				chocolatesEnhanced += 1
			end
		end
	end
end

-- The lobby kiosk already contains separately cloned display chocolates from the
-- earlier lobby pass. Polish those visible samples too; the ServerStorage catalog
-- is not a live source for clones that were created before this pass ran.
local workspaceRoot = Workspace:FindFirstChild("ChocoChaos_Phase1")
local workspaceLobby = workspaceRoot and workspaceRoot:FindFirstChild("Lobby")
local workspaceBakery = workspaceLobby and workspaceLobby:FindFirstChild("Choco Bakery Kiosk")
local sampleFolder = workspaceBakery and workspaceBakery:FindFirstChild("Chocolate Counter Samples")
local visibleSamplesEnhanced = 0
if sampleFolder then
	for _, model in ipairs(sampleFolder:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedChocolate") == true then
			local boxCf, boxSize = model:GetBoundingBox()
			if boxSize.Magnitude > 0 then
				local details = refreshFolder(model, "ChocoChaosPremiumChocolatePolish")
				local index = tonumber(model:GetAttribute("CatalogIndex")) or visibleSamplesEnhanced + 1
				local accents = {PALETTE.Gold, PALETTE.Coral, PALETTE.Mint, PALETTE.Blue}
				local accent = accents[((index - 1) % #accents) + 1]
				local center = boxCf.Position
				local topper = makePart(details, "Signature Bonbon Topper",
					Vector3.new(0.3, 0.3, 0.3),
					CFrame.new(center.X, center.Y + boxSize.Y / 2 + 0.2, center.Z),
					accent, Enum.Material.Neon, Enum.PartType.Ball)
				topper:SetAttribute("ChocoAmbientMotion", "Float")
				topper:SetAttribute("ChocoAmbientAmplitude", 0.025)
				makePart(details, "Front Foil Flavor Mark",
					Vector3.new(math.clamp(boxSize.X * 0.38, 0.35, 0.9), 0.07, 0.045),
					CFrame.new(center.X, center.Y, center.Z - boxSize.Z / 2 - 0.055),
					PALETTE.Gold, Enum.Material.Metal)
				for pearl = -1, 1 do
					makePart(details, "Sugar Pearl Accent " .. pearl,
						Vector3.new(0.13, 0.13, 0.13),
						CFrame.new(center.X + pearl * 0.25, center.Y + boxSize.Y / 2 + 0.12, center.Z + 0.2),
						PALETTE.Cream, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
				end
				model:SetAttribute("ChocoChaosPremiumVisuals", true)
				visibleSamplesEnhanced += 1
			end
		end
	end
end

-- 4. Add believable home-front details to the existing town houses.
local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
local town = root and root:FindFirstChild("Town")
local homes = town and town:FindFirstChild("NPC Homes - loot locations")
local homesEnhanced = 0
if homes then
	for _, house in ipairs(homes:GetChildren()) do
		if house:IsA("Model") then
			local volume = house:FindFirstChild("House Volume")
			if volume and volume:IsA("BasePart") then
				local details = refreshFolder(house, "ChocoChaosPremiumHomeDressing")
				local center = volume.Position
				local width = volume.Size.X
				local depth = volume.Size.Z
				local baseY = center.Y - volume.Size.Y / 2
				local frontZ = center.Z - depth / 2 - 6.5
				local side = (homesEnhanced % 2 == 0) and 1 or -1

				-- House-number plaque and parcel mailbox, both kept clear of the doorway.
				local plaque = makePart(details, "Enamel House Number Plaque",
					Vector3.new(3.4, 2.0, 0.22),
					CFrame.new(center.X + side * width * 0.27, baseY + 5.2, frontZ + 0.4),
					PALETTE.Cocoa, Enum.Material.Metal)
				addSurfaceText(plaque, string.format("%02d", homesEnhanced + 1), PALETTE.Warm)

				makePart(details, "Mailbox Post",
					Vector3.new(0.42, 3.2, 0.42),
					CFrame.new(center.X + side * (width * 0.43), baseY + 1.6, frontZ - 1.4),
					PALETTE.Dark, Enum.Material.Wood)
				local mailbox = makePart(details, "Cocoa Enamel Mailbox",
					Vector3.new(2.0, 1.1, 1.25),
					CFrame.new(center.X + side * (width * 0.43), baseY + 3.0, frontZ - 1.4),
					side == 1 and PALETTE.Blue or PALETTE.Coral, Enum.Material.Metal)
				makePart(details, "Mailbox Brass Flag",
					Vector3.new(0.12, 0.7, 0.12),
					mailbox.CFrame * CFrame.new(side * 1.02, 0.14, 0),
					PALETTE.Gold, Enum.Material.Metal)

				-- Small stacked supply crates make the houses feel occupied.
				local crateX = center.X - side * (width * 0.43)
				local crateZ = center.Z + depth * 0.31
				makePart(details, "Lower Supply Crate",
					Vector3.new(2.8, 2.1, 2.4),
					CFrame.new(crateX, baseY + 1.05, crateZ),
					PALETTE.Milk, Enum.Material.WoodPlanks)
				makePart(details, "Upper Supply Crate",
					Vector3.new(2.2, 1.7, 2.0),
					CFrame.new(crateX + side * 0.25, baseY + 2.95, crateZ - 0.1),
					PALETTE.Cocoa, Enum.Material.WoodPlanks)
				for stripe = -1, 1, 2 do
					makePart(details, "Crate Brass Corner Strap",
						Vector3.new(0.12, 2.0, 2.48),
						CFrame.new(crateX + stripe * 1.32, baseY + 1.05, crateZ),
						PALETTE.Gold, Enum.Material.Metal)
				end
				homesEnhanced += 1
			end
		end
	end
end

-- 5. Upgrade the existing open bakery kiosk with a market canopy, warm bulbs and props.
local lobby = root and root:FindFirstChild("Lobby")
local bakery = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
local lobbyItemsEnhanced = 0
if lobby then
	local details = refreshFolder(lobby, "ChocoChaosPremiumMarketDressing")
	local kiosk = bakery and bakery:FindFirstChild("Bakery Deck")
	if kiosk and kiosk:IsA("BasePart") then
		local center = kiosk.Position
		local frontZ = center.Z + kiosk.Size.Z / 2 + 0.5
		-- Warm hanging lights make the bakery look open without changing its service layout.
		local firstBulb
		for index = 1, 9 do
			local x = center.X - 34 + (index - 1) * 8.5
			local bulb = makePart(details, "Bakery Hanging Bonbon Bulb",
				Vector3.new(0.72, 0.72, 0.72),
				CFrame.new(x, center.Y + 13.2, frontZ - 2),
				index % 2 == 0 and PALETTE.Warm or PALETTE.Coral,
				Enum.Material.Neon, Enum.PartType.Ball)
			bulb:SetAttribute("ChocoAmbientMotion", "Pulse")
			local glow = Instance.new("PointLight")
			glow.Color = bulb.Color
			glow.Brightness = 0.7
			glow.Range = 11
			glow.Parent = bulb
			if not firstBulb then firstBulb = bulb end
		end

		-- Awning pennants and two potted plants frame the front entrance.
		local flagColors = {PALETTE.Coral, PALETTE.Cream, PALETTE.Mint, PALETTE.Gold, PALETTE.Blue}
		for index = 1, 5 do
			local x = center.X - 24 + (index - 1) * 12
			local flag = makePart(details, "Bakery Market Pennant",
				Vector3.new(3.8, 3.3, 0.22),
				CFrame.new(x, center.Y + 10.6, frontZ - 1.6) * CFrame.Angles(0, 0, math.rad(180)),
				flagColors[index], Enum.Material.Fabric, Enum.PartType.Wedge)
			flag:SetAttribute("ChocoAmbientMotion", "Float")
			flag:SetAttribute("ChocoAmbientAmplitude", 0.025)
		end

		for side = -1, 1, 2 do
			local x = center.X + side * (kiosk.Size.X / 2 - 5)
			local planter = makePart(details, "Bakery Timber Planter",
				Vector3.new(5.2, 2.0, 4.2),
				CFrame.new(x, center.Y + 1.25, frontZ - 6),
				PALETTE.Cocoa, Enum.Material.WoodPlanks)
			makePart(details, "Planter Mint Foliage",
				Vector3.new(4.0, 2.8, 3.4),
				planter.CFrame * CFrame.new(0, 2.2, 0),
				PALETTE.Mint, Enum.Material.Grass, Enum.PartType.Ball)
		end

		-- Ingredient barrels and cloth sacks sit at the back corners, away from the counter.
		for side = -1, 1, 2 do
			local x = center.X + side * 34
			local barrel = makePart(details, "Cocoa Ingredient Barrel",
				Vector3.new(4.2, 4.2, 4.2),
				CFrame.new(x, center.Y + 2.3, center.Z - 19),
				PALETTE.Milk, Enum.Material.Wood, Enum.PartType.Cylinder)
			makePart(details, "Barrel Brass Band",
				Vector3.new(4.35, 0.32, 4.35),
				barrel.CFrame * CFrame.new(0, -0.7, 0),
				PALETTE.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
			local sack = makePart(details, "Flour Sack",
				Vector3.new(3.3, 3.0, 2.8),
				CFrame.new(x - side * 3, center.Y + 1.8, center.Z - 19),
				PALETTE.Cream, Enum.Material.Fabric, Enum.PartType.Ball)
			sack:SetAttribute("ChocoAmbientMotion", "Float")
			sack:SetAttribute("ChocoAmbientAmplitude", 0.018)
		end
		lobbyItemsEnhanced += 1
	end

	-- A welcoming arch uses the existing LobbySpawn transform and leaves the approach open.
	local spawn = lobby:FindFirstChild("LobbySpawn")
	if spawn and spawn:IsA("BasePart") then
		local basis = spawn.CFrame
		local floor = spawn.Position
		local postHeight = 13
		for side = -1, 1, 2 do
			local post = makePart(details, "Lobby Entrance Cocoa Pillar",
				Vector3.new(2.8, postHeight, 2.8),
				basis * CFrame.new(side * 16, postHeight / 2, 0),
				PALETTE.Cocoa, Enum.Material.WoodPlanks)
			makePart(details, "Entrance Pillar Gold Cap",
				Vector3.new(3.6, 0.7, 3.6),
				post.CFrame * CFrame.new(0, postHeight / 2 + 0.3, 0),
				PALETTE.Gold, Enum.Material.Metal)
			local jewel = makePart(details, "Entrance Pillar Bonbon",
				Vector3.new(1.2, 1.2, 1.2),
				post.CFrame * CFrame.new(0, 6.1, 0),
				PALETTE.Coral, Enum.Material.Neon, Enum.PartType.Ball)
			jewel:SetAttribute("ChocoAmbientMotion", "Pulse")
		end
		local header = makePart(details, "Lobby Entrance Header",
			Vector3.new(34, 3.2, 2.4),
			basis * CFrame.new(0, postHeight + 1.6, 0),
			PALETTE.Dark, Enum.Material.WoodPlanks)
		addSurfaceText(header, "CHOCO CHAOS", PALETTE.Warm)
		makePart(details, "Lobby Entry Ground Medallion",
			Vector3.new(18, 0.18, 8),
			CFrame.new(floor.X, floor.Y - 0.45, floor.Z - 9),
			PALETTE.Gold, Enum.Material.Metal)
	end
end

-- 6. Add restrained post-processing; leave the active day/night clock alone.
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.55

local bloom = Lighting:FindFirstChild("ChocoChaosPremiumBloom")
if not bloom then
	bloom = Instance.new("BloomEffect")
	bloom.Name = "ChocoChaosPremiumBloom"
	bloom.Parent = Lighting
end
bloom.Intensity = 0.16
bloom.Size = 22
bloom.Threshold = 1.15

local grade = Lighting:FindFirstChild("ChocoChaosPremiumColorGrade")
if not grade then
	grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "ChocoChaosPremiumColorGrade"
	grade.Parent = Lighting
end
grade.Brightness = 0.015
grade.Contrast = 0.08
grade.Saturation = 0.08
grade.TintColor = Color3.fromRGB(255, 242, 224)

print(string.format(
	"[CHOCO CHAOS] Premium visual pass complete: %d character rigs, %d weapons, %d chocolates, %d homes, %d lobby zones enhanced. Existing geometry and gameplay settings preserved.",
	rigsEnhanced, weaponsEnhanced, chocolatesEnhanced, homesEnhanced, lobbyItemsEnhanced
))
