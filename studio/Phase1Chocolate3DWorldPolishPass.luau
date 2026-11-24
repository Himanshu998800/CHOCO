-- CHOCO CHAOS — 3D chocolate-factory lobby polish.
-- Safe to rerun. Adds only non-collidable 3D decorations in clear side areas
-- and to existing building facades. Never creates paths or moves queue pads.
local Workspace = game:GetService("Workspace")

local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby folder not found")
local ground = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
assert(ground, "Lobby ground mosaic missing")

local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
local tileCount = 0
for _, tile in ipairs(ground:GetChildren()) do
	if tile:IsA("BasePart") and tile:GetAttribute("LobbyGroundTile") == true then
		minX = math.min(minX, tile.Position.X - tile.Size.X / 2)
		maxX = math.max(maxX, tile.Position.X + tile.Size.X / 2)
		minZ = math.min(minZ, tile.Position.Z - tile.Size.Z / 2)
		maxZ = math.max(maxZ, tile.Position.Z + tile.Size.Z / 2)
		tileCount += 1
	end
end
assert(tileCount >= 200, "Lobby ground mosaic incomplete")

local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
assert(pads and #pads:GetChildren() == 4, "Four queue pads are required")
local paths = lobby:FindFirstChild("Premium Cocoa Stone Footpaths")
assert(paths, "The one canonical footpath network is missing")
local pathPartCountBefore = 0
for _, item in ipairs(paths:GetDescendants()) do
	if item:IsA("BasePart") then pathPartCountBefore += 1 end
end

local bakery = lobby:FindFirstChild("Choco Bakery Kiosk")
local characterShop = lobby:FindFirstChild("Character Shop")
local spinPavilion = lobby:FindFirstChild("Daily Spin Pavilion")
assert(bakery and bakery:IsA("Model"), "Choco Bakery Kiosk is missing")
assert(characterShop and characterShop:IsA("Model"), "Character Shop is missing")
assert(spinPavilion and spinPavilion:IsA("Model"), "Daily Spin Pavilion is missing")

local previous = lobby:FindFirstChild("ChocoChaos 3D Chocolate Lobby Polish")
if previous then previous:Destroy() end
local generated = Instance.new("Folder")
generated.Name = "ChocoChaos 3D Chocolate Lobby Polish"
generated.Parent = lobby

local COLORS = {
	Dark = Color3.fromRGB(49, 27, 27),
	Cocoa = Color3.fromRGB(78, 42, 33),
	Milk = Color3.fromRGB(136, 79, 50),
	Caramel = Color3.fromRGB(211, 137, 64),
	Gold = Color3.fromRGB(242, 190, 100),
	Cream = Color3.fromRGB(255, 232, 191),
	Pink = Color3.fromRGB(220, 105, 139),
	Mint = Color3.fromRGB(111, 193, 160),
}

local function part(parent, name, size, cf, color, material, shape, motion)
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
	if motion then item:SetAttribute("ChocoAmbientMotion", motion) end
	return item
end

local function pointLight(host, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = true
	light.Parent = host
	return light
end

local function label(partObject, title, subtitle)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Chocolate 3D Sign Face"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 32
	gui.LightInfluence = 0
	gui.Parent = partObject

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Gold Raised Title"
	titleLabel.Position = UDim2.fromScale(0.04, 0.08)
	titleLabel.Size = UDim2.fromScale(0.92, 0.54)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = COLORS.Gold
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.TextScaled = true
	titleLabel.Parent = gui

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Name = "Cream Subtitle"
	subtitleLabel.Position = UDim2.fromScale(0.04, 0.64)
	subtitleLabel.Size = UDim2.fromScale(0.92, 0.26)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Text = subtitle
	subtitleLabel.TextColor3 = COLORS.Cream
	subtitleLabel.Font = Enum.Font.GothamBold
	subtitleLabel.TextScaled = true
	subtitleLabel.Parent = gui
end

local function buildMascot(name, basePosition, scale, palette)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = generated
	local x, y, z = basePosition.X, basePosition.Y, basePosition.Z
	local s = scale or 1
	local function piece(partName, size, offset, color, shape, material, motion)
		return part(
			model,
			partName,
			size * s,
			CFrame.new(x + offset.X * s, y + offset.Y * s, z + offset.Z * s),
			color,
			material,
			shape,
			motion
		)
	end

	local body = piece("Glossy Chocolate Mascot Body", Vector3.new(4.2, 4.2, 3.2), Vector3.new(0, 4.1, 0), palette.Body, Enum.PartType.Ball)
	piece("Rounded Fudge Head", Vector3.new(3.5, 3.4, 3.2), Vector3.new(0, 7.7, 0), palette.Head, Enum.PartType.Ball)
	piece("Chocolate Chef Hat Brim", Vector3.new(3.5, 0.65, 2.8), Vector3.new(0, 9.45, 0), COLORS.Cream, Enum.PartType.Block, Enum.Material.Marble)
	piece("Chocolate Chef Hat Puff", Vector3.new(2.5, 1.45, 2.3), Vector3.new(0, 10.3, 0), COLORS.Cream, Enum.PartType.Ball, Enum.Material.Marble)
	for side = -1, 1, 2 do
		piece("Friendly Dark Cocoa Eye", Vector3.new(0.43, 0.52, 0.24), Vector3.new(side * 0.74, 7.95, -1.5), COLORS.Dark, Enum.PartType.Ball)
		piece("Caramel Cheek", Vector3.new(0.55, 0.34, 0.2), Vector3.new(side * 1.04, 7.22, -1.43), COLORS.Pink, Enum.PartType.Ball)
		piece("Bonbon Shoulder", Vector3.new(1.25, 1.25, 1.25), Vector3.new(side * 2.15, 4.9, 0), palette.Accent, Enum.PartType.Ball, Enum.Material.Neon, "Pulse")
		piece("Chocolate Arm", Vector3.new(1.1, 2.7, 1.1), Vector3.new(side * 2.55, 3.7, 0), palette.Body, Enum.PartType.Ball)
		piece("Wafer Boot", Vector3.new(1.3, 1.25, 1.5), Vector3.new(side * 1.05, 1.25, -0.1), COLORS.Dark, Enum.PartType.Block, Enum.Material.WoodPlanks)
		piece("Golden Sugar Button", Vector3.new(0.38, 0.38, 0.22), Vector3.new(side * 0.58, 4.3, -1.58), COLORS.Gold, Enum.PartType.Ball, Enum.Material.Metal)
	end
	for index = 1, 3 do
		piece("Candy Coat Button", Vector3.new(0.48, 0.48, 0.25),
			Vector3.new(0, 4.8 - index * 0.8, -1.61), palette.Accent, Enum.PartType.Ball, Enum.Material.Neon)
	end
	model.PrimaryPart = body
	model:SetAttribute("ChocoChaosDecorativeMascot", true)
	return model
end

-- A pair of 3D bonbon entrance columns flanks the south spawn area.
-- They sit beside the center spine, not on top of a queue pad or paver.
for index, x in ipairs({846, 954}) do
	local column = Instance.new("Model")
	column.Name = string.format("Chocolate Entry Bonbon Column %02d", index)
	column.Parent = generated
	part(column, "Dark Cocoa Column Foot", Vector3.new(7, 1.1, 7),
		CFrame.new(x, 1.65, -270), COLORS.Dark, Enum.Material.Slate)
	part(column, "Caramel Column Plinth", Vector3.new(6.2, 0.65, 6.2),
		CFrame.new(x, 2.52, -270), COLORS.Caramel, Enum.Material.Metal)
	part(column, "Tall Wafer Column", Vector3.new(3.1, 8.4, 3.1),
		CFrame.new(x, 6.95, -270), COLORS.Milk, Enum.Material.WoodPlanks)
	for bandY = 3.4, 10.4, 3.5 do
		part(column, "Cream Icing Column Band", Vector3.new(4.2, 0.48, 4.2),
			CFrame.new(x, bandY, -270), COLORS.Cream, Enum.Material.Marble)
	end
	local orb = part(column, "Glowing Bonbon Crown", Vector3.new(3.3, 3.3, 3.3),
		CFrame.new(x, 13.1, -270), index == 1 and COLORS.Pink or COLORS.Mint,
		Enum.Material.Neon, Enum.PartType.Ball, "Pulse")
	pointLight(orb, orb.Color, 0.8, 18)
	part(column, "Gold Sugar Crown Cap", Vector3.new(4.4, 0.55, 4.4),
		CFrame.new(x, 15.0, -270), COLORS.Gold, Enum.Material.Metal)
end

-- One large friendly chocolate mascot stands in the open east-side display alcove.
-- Keep it well clear of the bakery deck, the paver spine and all three scoreboards.
local mascotBase = Vector3.new(968, 1.69, -500)
local statue = buildMascot("Choco Town Mascot Statue", mascotBase, 0.82, {
	Body = COLORS.Cocoa,
	Head = COLORS.Milk,
	Accent = COLORS.Mint,
})
local pedestal = Instance.new("Model")
pedestal.Name = "Choco Mascot Display Pedestal"
pedestal.Parent = generated
part(pedestal, "Pedestal Lower Cocoa Tier", Vector3.new(10, 1.0, 10),
	CFrame.new(968, 1.7, -500), COLORS.Dark, Enum.Material.Slate)
part(pedestal, "Pedestal Caramel Band", Vector3.new(9.2, 0.42, 9.2),
	CFrame.new(968, 2.4, -500), COLORS.Caramel, Enum.Material.Metal)
local plaque = part(pedestal, "Mascot Name Plaque", Vector3.new(8.2, 2.3, 0.55),
	CFrame.new(968, 4.0, -494.75) * CFrame.Angles(0, math.pi, 0), COLORS.Dark, Enum.Material.WoodPlanks)
label(plaque, "CHOCO", "THE TOWN MASCOT")
for index = 1, 6 do
	local angle = math.rad((index - 1) * 60)
	local candy = part(pedestal, "Floating Candy Orbit Gem",
		Vector3.new(0.72, 0.72, 0.72),
		CFrame.new(968 + math.cos(angle) * 6.3, 9.0 + math.sin(angle) * 1.5, -500 + math.sin(angle) * 6.3),
		({COLORS.Pink, COLORS.Mint, COLORS.Gold})[(index - 1) % 3 + 1],
		Enum.Material.Neon, Enum.PartType.Ball, "Float")
	candy:SetAttribute("ChocoAmbientAmplitude", 0.1)
end

-- Extra 3D glaze and caramel drip trim on the bakery fascia.
local bakeryCF, bakerySize = bakery:GetBoundingBox()
local bakeryFront = bakeryCF.Position.Z + bakerySize.Z / 2
local bakeryRoof = bakeryCF.Position.Y + bakerySize.Y / 2
for index = 1, 7 do
	local x = bakeryCF.Position.X + (index - 4) * (bakerySize.X * 0.105)
	local length = (index % 2 == 0) and 3.3 or 2.2
	local drip = part(generated, "Bakery Caramel Drip Trim",
		Vector3.new(0.85, length, 0.68),
		CFrame.new(x, bakeryRoof - 3.4 - length / 2, bakeryFront + 0.42),
		COLORS.Caramel, Enum.Material.SmoothPlastic)
	part(generated, "Bakery Drip Rounded Tip",
		Vector3.new(0.95, 0.95, 0.95),
		CFrame.new(x, drip.Position.Y - length / 2, bakeryFront + 0.42),
		COLORS.Gold, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
end
for side = -1, 1, 2 do
	local chimney = part(generated, "Bakery Cocoa Chimney",
		Vector3.new(3.2, 8.0, 3.2),
		CFrame.new(bakeryCF.Position.X + side * (bakerySize.X * 0.37), bakeryRoof + 3.7, bakeryCF.Position.Z - bakerySize.Z * 0.38),
		COLORS.Cocoa, Enum.Material.Brick)
	part(generated, "Bakery Chimney Caramel Rim",
		Vector3.new(4.0, 0.72, 4.0),
		CFrame.new(chimney.Position.X, chimney.Position.Y + 4.2, chimney.Position.Z),
		COLORS.Caramel, Enum.Material.Metal)
	for puff = 1, 2 do
		part(generated, "Vanilla Steam Puff",
			Vector3.new(1.7 + puff * 0.5, 1.7 + puff * 0.5, 1.7 + puff * 0.5),
			CFrame.new(chimney.Position.X, chimney.Position.Y + 5.2 + puff * 1.1, chimney.Position.Z),
			COLORS.Cream, Enum.Material.Neon, Enum.PartType.Ball, "Float")
	end
end

-- Small 3D enamel medallions on the existing Character Shop facade.
local shopCF, shopSize = characterShop:GetBoundingBox()
local shopFront = shopCF.Position.Z + shopSize.Z / 2
local shopRoof = shopCF.Position.Y + shopSize.Y / 2
for side = -1, 1, 2 do
	local x = shopCF.Position.X + side * (shopSize.X * 0.39)
	local mount = part(generated, "Character Shop Bonbon Wall Mount",
		Vector3.new(0.8, 3.5, 3.5),
		CFrame.new(x, shopRoof - 2.0, shopFront + 0.8) * CFrame.Angles(0, math.rad(90), 0),
		COLORS.Caramel, Enum.Material.Metal, Enum.PartType.Cylinder)
	local jewel = part(generated, "Character Shop Gem Center",
		Vector3.new(1.55, 1.55, 1.0),
		CFrame.new(x, shopRoof - 2.0, shopFront + 1.35),
		side < 0 and COLORS.Pink or COLORS.Mint,
		Enum.Material.Neon, Enum.PartType.Ball, "Pulse")
	pointLight(jewel, jewel.Color, 0.45, 12)
end

-- 3D sign caps and a floating cocoa swirl above the Daily Spin Pavilion.
local spinCF, spinSize = spinPavilion:GetBoundingBox()
local spinRoof = spinCF.Position.Y + spinSize.Y / 2
local signOrb = part(generated, "Daily Spin Roof Bonbon",
	Vector3.new(3.2, 3.2, 3.2),
	CFrame.new(spinCF.Position.X, spinRoof + 2.0, spinCF.Position.Z),
	COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball, "Pulse")
pointLight(signOrb, COLORS.Gold, 0.65, 18)
for side = -1, 1, 2 do
	part(generated, "Daily Spin Roof Caramel Fin",
		Vector3.new(1.2, 5.4, 1.2),
		CFrame.new(spinCF.Position.X + side * (spinSize.X * 0.42), spinRoof + 1.1, spinCF.Position.Z),
		COLORS.Caramel, Enum.Material.Metal)
end

-- A layered cocoa fountain fills the unused west-side display alcove.
-- Its full footprint stays outside the queue pads, bakery, shop and one existing paver route.
local fountain = Instance.new("Model")
fountain.Name = "3D Chocolate Fountain Display"
fountain.Parent = generated
local fountainX, fountainZ = 760, -470
local function verticalCylinder(parent, name, diameter, height, y, color, material)
	return part(parent, name, Vector3.new(height, diameter, diameter),
		CFrame.new(fountainX, y, fountainZ) * CFrame.Angles(0, 0, math.rad(90)),
		color, material, Enum.PartType.Cylinder)
end
verticalCylinder(fountain, "Cocoa Fountain Lower Foot", 8.4, 1.2, 1.7, COLORS.Dark, Enum.Material.Slate)
verticalCylinder(fountain, "Caramel Fountain Gold Plinth", 7.7, 0.5, 2.55, COLORS.Caramel, Enum.Material.Metal)
verticalCylinder(fountain, "Milk Chocolate Lower Bowl", 7.0, 1.1, 3.25, COLORS.Milk, Enum.Material.SmoothPlastic)
verticalCylinder(fountain, "Vanilla Bowl Rim", 7.5, 0.32, 3.88, COLORS.Cream, Enum.Material.Marble)
verticalCylinder(fountain, "Cocoa Fountain Middle Stem", 3.7, 2.3, 5.45, COLORS.Dark, Enum.Material.SmoothPlastic)
verticalCylinder(fountain, "Caramel Middle Bowl", 5.1, 0.8, 6.7, COLORS.Caramel, Enum.Material.Metal)
verticalCylinder(fountain, "Cocoa Fountain Upper Stem", 2.2, 1.7, 7.85, COLORS.Milk, Enum.Material.WoodPlanks)
verticalCylinder(fountain, "Cream Upper Bowl Rim", 3.6, 0.35, 8.75, COLORS.Cream, Enum.Material.Marble)
verticalCylinder(fountain, "Dark Chocolate Crown Bowl", 2.9, 0.72, 9.1, COLORS.Cocoa, Enum.Material.SmoothPlastic)
local crown = part(fountain, "Glowing Cocoa Fountain Bonbon",
	Vector3.new(1.5, 1.5, 1.5), CFrame.new(fountainX, 10.05, fountainZ),
	COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball, "Pulse")
pointLight(crown, COLORS.Gold, 0.75, 18)

for index = 1, 8 do
	local angle = math.rad((index - 1) * 45)
	local drip = part(fountain, "Cocoa Waterfall Drip",
		Vector3.new(0.52, 2.4, 0.52),
		CFrame.new(fountainX + math.cos(angle) * 2.85, 4.7, fountainZ + math.sin(angle) * 2.85),
		index % 2 == 0 and COLORS.Caramel or COLORS.Milk, Enum.Material.Neon, Enum.PartType.Ball, "Float")
	drip:SetAttribute("ChocoAmbientAmplitude", 0.035)
end

local fountainPlaque = part(fountain, "Chocolate Fountain Enamel Plaque",
	Vector3.new(7.5, 2.2, 0.55),
	CFrame.new(fountainX, 2.8, fountainZ + 4.25) * CFrame.Angles(0, math.pi, 0),
	COLORS.Dark, Enum.Material.WoodPlanks)
label(fountainPlaque, "COCOA FALLS", "A SWEET LITTLE LANDMARK")

-- World dressing validation: this pass must not add a single path/floor piece.
local pathPartCountAfter = 0
for _, item in ipairs(paths:GetDescendants()) do
	if item:IsA("BasePart") then pathPartCountAfter += 1 end
end
assert(pathPartCountAfter == pathPartCountBefore,
	string.format("This 3D polish pass changed the canonical path network (%d -> %d parts)", pathPartCountBefore, pathPartCountAfter))
assert(#pads:GetChildren() == 4, "Queue pad count changed unexpectedly")
assert(lobby:FindFirstChild("Premium Cocoa Stone Footpaths") == paths, "Canonical paver network was replaced")

return string.format(
	"3D chocolate lobby polish complete: 2 bonbon entry columns, 1 Choco mascot, bakery caramel trim and chimneys, Character Shop medallions, Daily Spin roof ornament. Path network unchanged (%d parts).",
	pathPartCountAfter
)
