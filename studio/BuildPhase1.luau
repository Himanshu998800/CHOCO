-- CHOCO CHAOS — Phase 1 visual foundation generator
-- One-shot base builder. It replaces Workspace.ChocoChaos_Phase1; do not run on a scene with saved art passes.
-- Geometry is visual blockout, not a finished production art pass or gameplay system.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local old = Workspace:FindFirstChild("ChocoChaos_Phase1")
if old then old:Destroy() end
local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
local defaultSpawn = Workspace:FindFirstChild("SpawnLocation")
if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn:Destroy() end

-- A warm evening palette keeps cocoa browns readable against the cream highlights.
Lighting.ClockTime = 17.2
Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(104, 78, 82)
Lighting.OutdoorAmbient = Color3.fromRGB(144, 124, 119)
Lighting.FogColor = Color3.fromRGB(237, 184, 151)
Lighting.FogStart, Lighting.FogEnd = 800, 2200
local oldAtmosphere = Lighting:FindFirstChild("ChocoChaosAtmosphere")
if oldAtmosphere then oldAtmosphere:Destroy() end
local atmosphere = Instance.new("Atmosphere")
atmosphere.Name, atmosphere.Density = "ChocoChaosAtmosphere", 0.06
atmosphere.Offset, atmosphere.Color = 0.12, Color3.fromRGB(255, 207, 176)
atmosphere.Decay, atmosphere.Glare, atmosphere.Haze = Color3.fromRGB(111, 69, 83), 0.12, 0.45
atmosphere.Parent = Lighting
local oldBloom = Lighting:FindFirstChild("ChocoChaosBloom")
if oldBloom then oldBloom:Destroy() end
local bloom = Instance.new("BloomEffect")
bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "ChocoChaosBloom", 0.18, 28, 1.25
bloom.Parent = Lighting

local root = Instance.new("Model")
root.Name = "ChocoChaos_Phase1"

local palette = {
	Dark = Color3.fromRGB(62, 31, 34),
	Cocoa = Color3.fromRGB(105, 54, 43),
	Milk = Color3.fromRGB(164, 100, 65),
	Cream = Color3.fromRGB(255, 226, 174),
	Pink = Color3.fromRGB(235, 111, 139),
	Mint = Color3.fromRGB(114, 206, 167),
	Gold = Color3.fromRGB(255, 190, 74),
	Stone = Color3.fromRGB(91, 75, 74),
	Road = Color3.fromRGB(63, 51, 55),
	Grass = Color3.fromRGB(83, 137, 91),
}

local function part(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

-- Roblox cylinders are oriented along local X, so rotate them to make flat, Y-up disks.
local function disk(parent, name, diameter, thickness, cf, color, material)
	return part(parent, name, Vector3.new(thickness, diameter, diameter), cf * CFrame.Angles(0, 0, math.pi/2), color, material, Enum.PartType.Cylinder)
end

local function folder(parent, name)
	local f = Instance.new("Folder")
	f.Name, f.Parent = name, parent
	return f
end

local glyphs = {
	A="abcefg", B="cdefg", C="adef", D="bcdeg", E="adefg", F="aefg", G="acdefg", H="bcefg", I="bc", J="bcde", K="bcefg", L="def",
	M="abcefg", N="bcefg", O="abcdef", P="abefg", Q="abcdfg", R="abcefg", S="acdfg", T="defg", U="bcdef", V="bcdef", W="bcdef", X="bcefg", Y="bcdfg", Z="abdeg",
	["0"]="abcdef", ["1"]="bc", ["2"]="abdeg", ["3"]="abcdg", ["4"]="bcfg", ["5"]="acdfg", ["6"]="acdefg", ["7"]="abc", ["8"]="abcdefg", ["9"]="abcdfg", ["&"]="acdefg", ["-"]="g",
}
local glyphSegments = {a={0,.55,.68,.1},g={0,0,.68,.1},d={0,-.55,.68,.1},f={-.34,.28,.1,.5},b={.34,.28,.1,.5},e={-.34,-.28,.1,.5},c={.34,-.28,.1,.5}}

local function label(parent, text, size, cf, color, faceSign)
	local p = part(parent, "Sign - " .. text, size, cf, palette.Dark, Enum.Material.WoodPlanks)
	local front = faceSign or -1
	local scale = math.min(size.Y*.78, size.X*.88/math.max(#text-.32,1))
	local z = cf.Position.Z + front*(size.Z/2+.09)
	local letters = folder(p, "Raised 3D Lettering")
	for i = 1, #text do
		local character = text:sub(i,i)
		local pattern = glyphs[character] or ""
		local centerX = cf.Position.X + front*((i-(#text+1)/2)*scale)
		for j = 1, #pattern do
			local seg = glyphSegments[pattern:sub(j,j)]
			if seg then
				local stroke = part(letters, "Letter Stroke " .. character, Vector3.new(seg[3]*scale,seg[4]*scale,.16*scale), CFrame.new(centerX+front*seg[1]*scale,cf.Position.Y+seg[2]*scale,z), color or palette.Cream, Enum.Material.Neon)
				stroke.CanCollide, stroke.CanTouch, stroke.CanQuery, stroke.CastShadow = false, false, false, false
			end
		end
	end
	return p
end

local function gableRoof(parent, x, z, width, depth, eaveY, color)
	local pitch = math.rad(22)
	local horizontalRun = (width + 4) / 4
	local rise = horizontalRun * math.tan(pitch)
	local panelLength = horizontalRun / math.cos(pitch)
	for side = -1, 1, 2 do
		local cf = CFrame.new(x + side*horizontalRun/2, eaveY + rise/2, z) * CFrame.Angles(0,0,-side*pitch)
		part(parent, "Pitched Roof Panel", Vector3.new(panelLength,1.5,depth+8), cf, color, Enum.Material.RoofShingles)
	end
	part(parent, "Roof Ridge Cap", Vector3.new(4,2,depth+10), CFrame.new(x,eaveY+rise,z), palette.Dark, Enum.Material.WoodPlanks)
end

local function building(parent, name, x, z, w, d, wallColor, roofColor, signText, faceSign, signY)
	local face = faceSign or -1
	local turn = face == 1 and CFrame.Angles(0, math.pi, 0) or CFrame.identity
	local m = Instance.new("Model")
	m.Name, m.Parent = name, parent
	part(m, "Foundation", Vector3.new(w + 3, 1, d + 3), CFrame.new(x, 1, z), palette.Stone, Enum.Material.Cobblestone)
	part(m, "Main Volume", Vector3.new(w, 13, d), CFrame.new(x, 7.5, z), wallColor, Enum.Material.SmoothPlastic)
	part(m, "Roof", Vector3.new(w + 4, 2, d + 4), CFrame.new(x, 15, z), roofColor, Enum.Material.WoodPlanks)
	gableRoof(m, x, z, w, d, 16, roofColor)
	part(m, "Awning", Vector3.new(w + 2, 1, 4), CFrame.new(x, 11, z + face*(d/2 + 2)), palette.Pink, Enum.Material.Fabric)
	part(m, "Door", Vector3.new(6, 9, 1), CFrame.new(x, 5.5, z + face*(d/2 + .55))*turn, palette.Dark, Enum.Material.Wood)
	part(m, "Door Handle", Vector3.new(.6,1.4,.5), CFrame.new(x+1.6,5.3,z+face*(d/2+1.2)), palette.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	for side = -1, 1, 2 do
		local wx = x + side*w*.29
		part(m, "Window Frame", Vector3.new(8, 6, .8), CFrame.new(wx, 7, z+face*(d/2+.5))*turn, palette.Cocoa, Enum.Material.Wood)
		local window = part(m, "Display Window", Vector3.new(6.5, 4.5, .5), CFrame.new(wx, 7, z+face*(d/2+.95))*turn, Color3.fromRGB(255,215,139), Enum.Material.Glass)
		window.Transparency, window.Reflectance, window.CastShadow = .28, .12, false
		part(m, "Window Mullion", Vector3.new(.5,4.5,.3), CFrame.new(wx,7,z+face*(d/2+1.25))*turn, palette.Cream, Enum.Material.Wood)
		for shutterSide = -1,1,2 do
			part(m, "Window Shutter", Vector3.new(1.2,5,.6), CFrame.new(wx+shutterSide*4.4,7,z+face*(d/2+1.05))*turn, palette.Cocoa, Enum.Material.WoodPlanks)
		end
	end
	for stripe = -2, 2 do
		part(m, "Awning Stripe", Vector3.new(2,1.15,4.1), CFrame.new(x+stripe*math.min(w/6,6),11,z+face*(d/2+2)), stripe%2==0 and palette.Cream or palette.Pink, Enum.Material.Fabric)
	end
	local titleY = signY or 17
	part(m, "Roof Sign Crest", Vector3.new(10,3,3), CFrame.new(x,math.max(18,titleY-3),z), palette.Gold, Enum.Material.Metal)
	label(m, signText, Vector3.new(math.min(w*.9, 42), 3, 1), CFrame.new(x, titleY, z + face*(d/2 + 4)), palette.Cream, face)
	return m
end

local function stylizedCharacter(parent, name, pos, bodyColor, accent, scale)
	local m = Instance.new("Model")
	m.Name, m.Parent = name, parent
	local s = scale or 1
	local function piece(n, size, offset, color, mat, shape)
		return part(m, n, size*s, CFrame.new(pos + offset*s), color, mat, shape)
	end
	local torso = piece("Cocoa Tunic", Vector3.new(4, 5, 2.4), Vector3.new(0, 6.2, 0), bodyColor, Enum.Material.SmoothPlastic)
	piece("Head", Vector3.new(3.3, 3.3, 3), Vector3.new(0, 10.5, 0), palette.Milk, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	piece("Left Eye", Vector3.new(.35,.45,.2), Vector3.new(-.65,10.8,-1.43), palette.Dark, Enum.Material.SmoothPlastic)
	piece("Right Eye", Vector3.new(.35,.45,.2), Vector3.new(.65,10.8,-1.43), palette.Dark, Enum.Material.SmoothPlastic)
	piece("Left Arm", Vector3.new(1.3,4.7,1.4), Vector3.new(-2.7,6.3,0), bodyColor, Enum.Material.SmoothPlastic)
	piece("Right Arm", Vector3.new(1.3,4.7,1.4), Vector3.new(2.7,6.3,0), bodyColor, Enum.Material.SmoothPlastic)
	piece("Left Boot", Vector3.new(1.6,3.4,1.8), Vector3.new(-1,2.2,0), palette.Dark, Enum.Material.SmoothPlastic)
	piece("Right Boot", Vector3.new(1.6,3.4,1.8), Vector3.new(1,2.2,0), palette.Dark, Enum.Material.SmoothPlastic)
	piece("Chest Emblem", Vector3.new(1.3,1.3,.3), Vector3.new(0,6.4,-1.35), accent, Enum.Material.Neon, Enum.PartType.Ball)
	piece("Hero Cape", Vector3.new(3.8,6.8,.6), Vector3.new(0,6.7,1.55), palette.Pink, Enum.Material.Fabric)
	piece("Chocolate Hair Crest", Vector3.new(3.8,1.2,2.4), Vector3.new(0,12.1,0), palette.Dark, Enum.Material.SmoothPlastic)
	piece("Utility Belt", Vector3.new(4.1,.75,2.5), Vector3.new(0,4.2,0), palette.Gold, Enum.Material.Metal)
	for side = -1, 1, 2 do
		piece("Cocoa Shoulder Guard", Vector3.new(1.7,1.5,1.8), Vector3.new(side*2.5,8.5,0), accent, Enum.Material.Metal, Enum.PartType.Ball)
		piece("Glove", Vector3.new(1.5,1.5,1.6), Vector3.new(side*2.7,4.1,-.1), palette.Gold, Enum.Material.SmoothPlastic)
	end
	local head = m:FindFirstChild("Head")
	local b = Instance.new("BillboardGui")
	b.Size, b.StudsOffset, b.AlwaysOnTop, b.Parent = UDim2.fromOffset(220,42), Vector3.new(0,14,0), true, head
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text = UDim2.fromScale(1,1), 1, name
	t.Font, t.TextScaled, t.TextColor3, t.Parent = Enum.Font.GothamBold, true, palette.Cream, b
	m.PrimaryPart = torso
	return m
end

-- Distinct, readable character concepts; deliberately assembled from low-part-count primitives.
local lobby = folder(root, "Lobby")
part(lobby, "Lobby Island", Vector3.new(240, 6, 210), CFrame.new(0, -3, -360), palette.Dark, Enum.Material.Slate)
part(lobby, "Lobby Floor", Vector3.new(226, 1, 196), CFrame.new(0, .5, -360), Color3.fromRGB(230, 197, 161), Enum.Material.SmoothPlastic)
part(lobby, "Chocolate Plaza", Vector3.new(88, 1, 66), CFrame.new(0, 1.25, -360), palette.Milk, Enum.Material.Cobblestone)
local lobbySpawn = Instance.new("SpawnLocation")
lobbySpawn.Name, lobbySpawn.Size = "LobbySpawn", Vector3.new(8,1,8)
lobbySpawn.CFrame, lobbySpawn.Anchored, lobbySpawn.Neutral = CFrame.new(0,1.5,-435), true, true
lobbySpawn.Duration, lobbySpawn.Transparency, lobbySpawn.CanCollide = 0, 1, false
lobbySpawn.Parent = lobby
part(lobby, "Welcome Arch Left", Vector3.new(8, 28, 8), CFrame.new(-30, 14, -447), palette.Cocoa, Enum.Material.WoodPlanks)
part(lobby, "Welcome Arch Right", Vector3.new(8, 28, 8), CFrame.new(30, 14, -447), palette.Cocoa, Enum.Material.WoodPlanks)
part(lobby, "Welcome Arch Top", Vector3.new(68, 7, 9), CFrame.new(0, 29, -447), palette.Dark, Enum.Material.WoodPlanks)
label(lobby, "CHOCO CHAOS", Vector3.new(42, 6, 1), CFrame.new(0, 29, -452), palette.Gold)
local pads = folder(lobby, "Matchmaking Pads - visual only")
local padColors = {palette.Mint, palette.Gold, palette.Pink, Color3.fromRGB(147,132,241)}
for i = 1, 4 do
	local x = (i - 2.5) * 28
	disk(pads, string.format("Match Pad %02d", i), 20, 2, CFrame.new(x, 2.5, -360), padColors[i], Enum.Material.Neon)
	disk(pads, string.format("Pad Inner %02d", i), 14, .5, CFrame.new(x, 3.8, -360), palette.Dark, Enum.Material.SmoothPlastic)
	label(pads, string.format("MATCH %d", i), Vector3.new(12, 2, 1), CFrame.new(x, 5, -368), palette.Cream)
end
building(lobby, "Character Gallery", -76, -405, 70, 28, palette.Cocoa, palette.Dark, "CHARACTER GALLERY", 1, 27)
local display = folder(lobby, "Character Displays")
disk(display, "Chocoman Display Stand", 16, 2, CFrame.new(-25,2,-379), palette.Gold, Enum.Material.Marble)
disk(display, "Chocogolem Display Stand", 16, 2, CFrame.new(25,2,-379), palette.Pink, Enum.Material.Marble)
local chocoman = stylizedCharacter(display, "Chocoman - display concept", Vector3.new(-25, 2.7, -379), palette.Dark, palette.Gold, 1.1)
chocoman:PivotTo(chocoman:GetPivot() * CFrame.Angles(0, math.pi, 0))
local golem = Instance.new("Model")
golem.Name, golem.Parent = "Chocogolem - display concept", display
local golemPos = Vector3.new(25, 6.3, -379)
local function golemPart(name, size, offset, color, material, shape)
	return part(golem, name, size, CFrame.new(golemPos + offset), color, material, shape)
end
local golemTorso = golemPart("Massive Golem Core", Vector3.new(11,10,7), Vector3.new(0,7,0), palette.Stone, Enum.Material.Slate)
golemPart("Cocoa Face", Vector3.new(6,5,5), Vector3.new(0,15,0), palette.Cocoa, Enum.Material.SmoothPlastic)
for side = -1, 1, 2 do
	golemPart("Glowing Golem Eye", Vector3.new(1,1,.4), Vector3.new(side*1.5,15.5,-2.6), palette.Pink, Enum.Material.Neon, Enum.PartType.Ball)
	golemPart("Wafer Shoulder", Vector3.new(6,6,7), Vector3.new(side*7,10,0), palette.Milk, Enum.Material.WoodPlanks)
	golemPart("Chunky Arm", Vector3.new(4,8,4), Vector3.new(side*8,4,0), palette.Stone, Enum.Material.Slate)
	golemPart("Chunky Leg", Vector3.new(4,6,5), Vector3.new(side*3,0,0), palette.Dark, Enum.Material.Slate)
	for band = 1, 2 do
		golemPart("Cocoa Armor Band", Vector3.new(6.2,1,7.2), Vector3.new(side*7,9+band*2,0), palette.Cocoa, Enum.Material.Metal)
	end
end
golemPart("Pink Core Gem", Vector3.new(3,3,1), Vector3.new(0,8,-3.7), palette.Pink, Enum.Material.Neon, Enum.PartType.Ball)
local golemTag = Instance.new("BillboardGui")
golemTag.Size, golemTag.StudsOffset, golemTag.AlwaysOnTop, golemTag.Parent = UDim2.fromOffset(220,42), Vector3.new(0,20,0), true, golemTorso
local golemText = Instance.new("TextLabel")
golemText.Size, golemText.BackgroundTransparency, golemText.Text = UDim2.fromScale(1,1), 1, "CHOCOGOLEM"
golemText.Font, golemText.TextScaled, golemText.TextColor3, golemText.Parent = Enum.Font.GothamBlack, true, palette.Cream, golemTag
golem.PrimaryPart = golemTorso
golem:PivotTo(golem:GetPivot() * CFrame.Angles(0, math.pi, 0))
for i = -1, 1, 2 do
	part(lobby, "Candy Lantern", Vector3.new(2, 14, 2), CFrame.new(i*62, 7, -360), palette.Cocoa, Enum.Material.Wood)
	local glow = part(lobby, "Lantern Glow", Vector3.new(5, 5, 5), CFrame.new(i*62, 15, -360), palette.Gold, Enum.Material.Neon, Enum.PartType.Ball)
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Parent = Color3.fromRGB(255,202,133), 1.5, 30, glow
end
building(lobby, "Recipe Collection Pavilion", -77, -360, 34, 28, palette.Milk, palette.Pink, "RECIPE COLLECTION")
building(lobby, "Daily Spin Pavilion", 77, -360, 34, 28, palette.Cocoa, palette.Gold, "DAILY SPIN")

-- Commit the completed lobby as a bounded subtree before building the town chunk.
lobby.Parent = nil
root.Parent = Workspace
lobby.Parent = root

-- Town blockout. Gate at south end, chocolate shop at north end, central heart, straight road.
local town = Instance.new("Folder")
town.Name = "Town"
part(town, "Town Ground", Vector3.new(360, 4, 470), CFrame.new(0, -2, 0), palette.Grass, Enum.Material.Grass)
part(town, "Main Road", Vector3.new(34, .5, 380), CFrame.new(0, .25, 20), palette.Road, Enum.Material.Asphalt)
local roadFurniture = folder(town, "Sidewalks and Street Paths")
for _, side = ipairs({-1,1}) do
	part(roadFurniture, "Paved Sidewalk", Vector3.new(8,.24,380), CFrame.new(side*22,.12,20), Color3.fromRGB(166,151,135), Enum.Material.Concrete)
	part(roadFurniture, "Raised Curb", Vector3.new(1,.45,380), CFrame.new(side*17.5,.225,20), palette.Cream, Enum.Material.Concrete)
end
part(town, "Chocolate Shop Forecourt", Vector3.new(82,.3,30), CFrame.new(0,.15,-154), Color3.fromRGB(175,137,112), Enum.Material.Cobblestone)
for z = -190, 190, 30 do
	part(town, "Road Dashes", Vector3.new(1, .15, 13), CFrame.new(0, .6, z), palette.Cream, Enum.Material.Neon)
end
-- Enclosing perimeter and the single open gate: southern wall is split around the opening.
part(town, "North Wall", Vector3.new(360, 34, 12), CFrame.new(0, 15, -229), palette.Stone, Enum.Material.Cobblestone)
part(town, "West Wall", Vector3.new(12, 34, 470), CFrame.new(-174, 15, 0), palette.Stone, Enum.Material.Cobblestone)
part(town, "East Wall", Vector3.new(12, 34, 470), CFrame.new(174, 15, 0), palette.Stone, Enum.Material.Cobblestone)
part(town, "South Wall West", Vector3.new(142, 34, 12), CFrame.new(-109, 15, 229), palette.Stone, Enum.Material.Cobblestone)
part(town, "South Wall East", Vector3.new(142, 34, 12), CFrame.new(109, 15, 229), palette.Stone, Enum.Material.Cobblestone)
part(town, "Gate Pillar West", Vector3.new(18, 42, 18), CFrame.new(-38, 19, 229), palette.Dark, Enum.Material.Brick)
part(town, "Gate Pillar East", Vector3.new(18, 42, 18), CFrame.new(38, 19, 229), palette.Dark, Enum.Material.Brick)
part(town, "Open Gate Arch", Vector3.new(92, 8, 18), CFrame.new(0, 40, 229), palette.Cocoa, Enum.Material.WoodPlanks)
label(town, "SWEET TOWN", Vector3.new(36, 5, 1), CFrame.new(0, 40, 219), palette.Gold)
local fortifications = folder(town, "Wall Battlements and Corner Towers")
for _, x in ipairs({-164,164}) do
	for _, z in ipairs({-219,219}) do
		part(fortifications, "Corner Watchtower", Vector3.new(24,42,24), CFrame.new(x,21,z), palette.Dark, Enum.Material.Brick)
		part(fortifications, "Watchtower Crown", Vector3.new(30,3,30), CFrame.new(x,43.5,z), palette.Gold, Enum.Material.Metal)
	end
end
part(fortifications, "North Wall Cap", Vector3.new(330,2,14), CFrame.new(0,33,-229), palette.Cocoa, Enum.Material.WoodPlanks)
part(fortifications, "South Wall Cap West", Vector3.new(142,2,14), CFrame.new(-109,33,229), palette.Cocoa, Enum.Material.WoodPlanks)
part(fortifications, "South Wall Cap East", Vector3.new(142,2,14), CFrame.new(109,33,229), palette.Cocoa, Enum.Material.WoodPlanks)
for _, x in ipairs({-174,174}) do
	part(fortifications, "Side Wall Cap", Vector3.new(14,2,440), CFrame.new(x,33,0), palette.Cocoa, Enum.Material.WoodPlanks)
	for z = -190,190,28 do
		part(fortifications, "Side Wall Merlon", Vector3.new(14,5,7), CFrame.new(x,35.5,z), palette.Dark, Enum.Material.Brick)
	end
end
for x = -150,150,24 do
	part(fortifications, "North Wall Merlon", Vector3.new(7,5,14), CFrame.new(x,35.5,-229), palette.Dark, Enum.Material.Brick)
end
for _, x in ipairs({-154,-132,-110,-88,-66,-44,44,66,88,110,132,154}) do
	part(fortifications, "South Wall Merlon", Vector3.new(7,5,14), CFrame.new(x,35.5,229), palette.Dark, Enum.Material.Brick)
end
building(town, "Chocolate Shop", 0, -192, 76, 42, palette.Milk, palette.Pink, "CHOCOLATE SHOP", 1)
local shop = folder(town, "Chocolate Shop Starting Facilities")
for i, spec in ipairs({
	{"Creature Scrapper", -27, -158, palette.Stone},
	{"Chocolate Mixer", 27, -158, palette.Gold},
	{"Chocolate Stock Tables", 27, -143, palette.Pink},
}) do
	local x = spec[2]
	local z = spec[3]
	part(shop, spec[1] .. " Base", Vector3.new(15, 5, 11), CFrame.new(x, 4, z), spec[4], Enum.Material.Metal)
	part(shop, spec[1] .. " Top", Vector3.new(11, 2, 8), CFrame.new(x, 7.5, z), palette.Dark, Enum.Material.SmoothPlastic)
	part(shop, spec[1] .. " Bowl", Vector3.new(7, 4, 7), CFrame.new(x, 10, z), palette.Cocoa, Enum.Material.Metal, Enum.PartType.Ball)
	label(shop, spec[1], Vector3.new(15, 2.5, 1), CFrame.new(x, 13, z-6), palette.Cream)
end
building(town, "Gun and Weapons Shop", -102, -92, 46, 34, palette.Dark, palette.Stone, "GUNS & WEAPONS")
building(town, "Healing Shop", 102, -92, 46, 34, palette.Mint, palette.Cream, "HEALING")
local heart = folder(town, "Town Heart")
disk(heart, "Heart Pedestal Base", 40, 3, CFrame.new(0, 2.5, 0), palette.Stone, Enum.Material.Marble)
disk(heart, "Heart Pedestal Crown", 31, 2, CFrame.new(0, 5, 0), palette.Gold, Enum.Material.Metal)
local heartCore = folder(heart, "Heart Sculpted Core")
for i, tier in ipairs({{9,4,2.2},{11.2,8,2.6},{13.8,12,2.8},{16.3,15,3},{18.2,13.5,2.8},{19.7,9,2.2}}) do
	part(heartCore, "Heart Body Tier " .. i, Vector3.new(tier[2], tier[3], 6.5), CFrame.new(0, tier[1], 0), i%2==0 and Color3.fromRGB(231,66,112) or Color3.fromRGB(213,52,99), Enum.Material.SmoothPlastic)
end
for _, side in ipairs({-1,1}) do
	part(heartCore, "Heart Rounded Lobe", Vector3.new(8.2,8.2,6.5), CFrame.new(side*4.6,21,0), Color3.fromRGB(238,78,125), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
end
local heartGem = part(heartCore, "Heart Gold Core Gem", Vector3.new(3,3,1.5), CFrame.new(0,17,-4.2)*CFrame.Angles(0,0,math.rad(45)), palette.Gold, Enum.Material.Neon)
local heartGlow = Instance.new("PointLight")
heartGlow.Color, heartGlow.Brightness, heartGlow.Range, heartGlow.Parent = palette.Pink, 2.4, 38, heartGem
local heartOutline = folder(heartCore, "Heart Gold Outline")
local heartPoints = {{0,20.8},{2,23.5},{4.5,25},{7.2,24.4},{8.7,22.2},{8.6,19.7},{7,17.2},{4.7,14.3},{2.4,11.4},{0,8.6},{-2.4,11.4},{-4.7,14.3},{-7,17.2},{-8.6,19.7},{-8.7,22.2},{-7.2,24.4},{-4.5,25},{-2,23.5},{0,20.8}}
for i = 1, #heartPoints-1 do
	local a, b = heartPoints[i], heartPoints[i+1]
	local dx, dy = b[1]-a[1], b[2]-a[2]
	local length = math.sqrt(dx*dx+dy*dy)
	local trim = part(heartOutline, "Gold Heart Inlay", Vector3.new(length,.32,.34), CFrame.new((a[1]+b[1])/2,(a[2]+b[2])/2,-3.55)*CFrame.Angles(0,0,math.atan2(dy,dx)), palette.Gold, Enum.Material.Metal)
	trim.CanCollide = false
end
label(heart, "TOWN HEART", Vector3.new(22, 3, 1), CFrame.new(0, 34, -12), palette.Cream)

local homes = folder(town, "NPC Homes - loot locations")
local houseSpots = {{-115,-170},{112,-157},{-115,-35},{112,-25},{-115,55},{112,70},{-110,155},{108,155}}
for i, v in ipairs(houseSpots) do
	local x, z = v[1], v[2]
	local wall = (i % 2 == 0) and palette.Cream or palette.Milk
	local accents = {palette.Pink, palette.Gold, palette.Mint, palette.Cocoa}
	local accent = accents[((i-1)%#accents)+1]
	local m = Instance.new("Model")
	m.Name, m.Parent = string.format("NPC Home %02d", i), homes
	part(m, "Foundation", Vector3.new(38, 1, 32), CFrame.new(x, .5, z), palette.Stone, Enum.Material.Cobblestone)
	part(m, "House Volume", Vector3.new(32, 15, 26), CFrame.new(x, 8.5, z), wall, Enum.Material.SmoothPlastic)
	local roofColor = i%3==0 and palette.Dark or palette.Cocoa
	part(m, "Chocolate Roof", Vector3.new(38, 3, 32), CFrame.new(x, 17.5, z), roofColor, Enum.Material.WoodPlanks)
	gableRoof(m, x, z, 32, 26, 19, roofColor)
	part(m, "Roof Chimney", Vector3.new(5,8,5), CFrame.new(x+10,23,z+5), palette.Dark, Enum.Material.Brick)
	part(m, "Door", Vector3.new(5, 9, .7), CFrame.new(x, 5.5, z-13.4), palette.Dark, Enum.Material.Wood)
	part(m, "Doorstep", Vector3.new(10,1,5), CFrame.new(x,1,z-16), palette.Stone, Enum.Material.Cobblestone)
	local side = x < 0 and -1 or 1
	part(roadFurniture, "Home Footpath", Vector3.new(math.abs(x)-25,.18,6), CFrame.new(side*(25+math.abs(x))/2,.09,z-22), Color3.fromRGB(183,163,143), Enum.Material.Concrete)
	part(roadFurniture, "Porch Walkway", Vector3.new(6,.18,15), CFrame.new(x,.09,z-13), Color3.fromRGB(183,163,143), Enum.Material.Concrete)
	part(m, "Porch Canopy", Vector3.new(20,1,7), CFrame.new(x,11,z-17), accent, Enum.Material.WoodPlanks)
	for side = -1, 1, 2 do
		part(m, "Porch Post", Vector3.new(1.5,8,1.5), CFrame.new(x+side*8,6.5,z-17), palette.Cocoa, Enum.Material.Wood)
		part(m, "Window Frame", Vector3.new(7,6,.8), CFrame.new(x+side*9,9,z-13.5), palette.Cocoa, Enum.Material.Wood)
		local glass = part(m, "Window", Vector3.new(5.5,4.5,.5), CFrame.new(x+side*9,9,z-14), Color3.fromRGB(255,218,151), Enum.Material.Glass)
		glass.Transparency, glass.Reflectance, glass.CastShadow = .28, .1, false
	end
end

-- Initial creature and boss silhouettes; no AI or combat behavior.
local creatures = folder(town, "Creature Gallery - visual concepts")

local function monster(name, pos, scale, bodyColor, accent, style)
	local m = Instance.new("Model")
	m.Name, m.Parent = name, creatures
	local s = scale
	local function piece(n, size, offset, color, mat, shape, rot)
		return part(m, n, size*s, CFrame.new(pos + offset*s) * (rot or CFrame.identity), color, mat, shape)
	end
	local torsoSize = style == "boss" and Vector3.new(10, 12, 6) or (style == "brute" and Vector3.new(9,9,6) or (style == "slime" and Vector3.new(7,6,6) or (style == "crawler" and Vector3.new(8,3,6) or Vector3.new(6,7,4))))
	local torsoY = style == "boss" and 10 or (style == "crawler" and 3 or 7)
	local headSize = style == "boss" and Vector3.new(7, 6, 6) or Vector3.new(4, 4, 4)
	local headY = style == "boss" and 19 or (style == "crawler" and 5 or 13)
	local torso = piece("Ribbed Cocoa Torso", torsoSize, Vector3.new(0,torsoY,0), bodyColor, Enum.Material.SmoothPlastic, style == "slime" and Enum.PartType.Ball or nil)
	if style ~= "slime" then
		piece("Angular Head", headSize, Vector3.new(0,headY,0), palette.Cocoa, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	local eyeY = style == "slime" and 7.4 or headY + (style == "boss" and .4 or .2)
	local eyeZ = style == "boss" and -2.8 or (style == "slime" and -2.8 or -1.9)
	local eye = style == "boss" and 1.2 or .65
	for side = -1, 1, 2 do
		piece("Glowing Eye", Vector3.new(eye,eye, .3), Vector3.new(side*(style == "boss" and 1.5 or .95),eyeY,eyeZ), accent, Enum.Material.Neon, Enum.PartType.Ball)
		if style ~= "slime" and style ~= "crawler" then
			local armX = style == "boss" and 7 or (style == "brute" and 6 or 4)
			local armY = style == "boss" and 9 or 7
			local armSize = style == "boss" and Vector3.new(4,10,4) or (style == "brute" and Vector3.new(4,8,4) or Vector3.new(2.5,7,2.5))
			piece(side < 0 and "Left Arm" or "Right Arm", armSize, Vector3.new(side*armX,armY,0), bodyColor, Enum.Material.SmoothPlastic)
			local legX = style == "boss" and 3 or 1.7
			piece(side < 0 and "Left Leg" or "Right Leg", Vector3.new(style == "boss" and 3.5 or 2.4, style == "boss" and 8 or 5, 3),
				Vector3.new(side*legX,style == "boss" and 3.5 or 2.5,0), palette.Dark, Enum.Material.SmoothPlastic)
		end
	end
	if style == "walker" then
		-- Asymmetric shoulder growth and dripping cocoa make the silhouette lopsided.
		piece("Raised Shoulder", Vector3.new(3,4,4), Vector3.new(-4.3,10,0), palette.Milk, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		piece("Cocoa Drip", Vector3.new(1.2,4,1.2), Vector3.new(2.8,3,-2), palette.Dark, Enum.Material.SmoothPlastic)
	elseif style == "runner" then
		piece("Forward Crest", Vector3.new(1,4,4), Vector3.new(0,17,-1), accent, Enum.Material.Neon)
		piece("Long Jaw", Vector3.new(2,1,3), Vector3.new(0,11,-2), palette.Dark, Enum.Material.SmoothPlastic)
	elseif style == "boss" then
		for i = -2, 2 do
			piece("Crown Spike", Vector3.new(1.6,6,1.6), Vector3.new(i*2,24 + (math.abs(i)%2)*2,0), palette.Gold, Enum.Material.Metal)
		end
		piece("Boss Mantle", Vector3.new(17,3,8), Vector3.new(0,14,1), palette.Dark, Enum.Material.Metal)
		piece("Cocoa Scepter", Vector3.new(2,19,2), Vector3.new(10,9,-1), palette.Gold, Enum.Material.Metal)
		piece("Scepter Orb", Vector3.new(4,4,4), Vector3.new(10,20,-1), accent, Enum.Material.Neon, Enum.PartType.Ball)
	elseif style == "brute" then
		piece("Oversized Fist", Vector3.new(6,6,6), Vector3.new(-8,3,-1), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		piece("Shoulder Plate", Vector3.new(7,3,7), Vector3.new(5,12,0), accent, Enum.Material.Metal)
	elseif style == "slime" then
		piece("Slime Crown Bubble", Vector3.new(4,4,4), Vector3.new(0,13,0), accent, Enum.Material.Neon, Enum.PartType.Ball)
		for side = -1, 1, 2 do
			piece("Slime Droplet", Vector3.new(2,3,2), Vector3.new(side*4,4,-1), accent, Enum.Material.Neon, Enum.PartType.Ball)
		end
	elseif style == "toxic" then
		for i = 1, 3 do
			piece("Toxic Cocoa Blister", Vector3.new(2.5,2.5,2.5), Vector3.new((i-2)*2.5,10+(i%2)*2,-2.5), accent, Enum.Material.Neon, Enum.PartType.Ball)
		end
	elseif style == "frozen" then
		for i = -1, 1 do
			piece("Fudge Ice Spike", Vector3.new(2,7,2), Vector3.new(i*3,16,0), accent, Enum.Material.Ice, Enum.PartType.Block, CFrame.Angles(0,0,math.rad(i*12)))
		end
		piece("Frozen Jaw", Vector3.new(3,1.2,1), Vector3.new(0,11,-2.3), palette.Cream, Enum.Material.Ice)
	elseif style == "skeleton" then
		for rib = 1, 4 do
			piece("Sugar Bone Rib", Vector3.new(6,.75,.7), Vector3.new(0,4.5+rib*1.2,-2.15), palette.Cream, Enum.Material.SmoothPlastic)
		end
		piece("Skull Brow", Vector3.new(4.5,1.3,.8), Vector3.new(0,14.2,-2), palette.Cream, Enum.Material.SmoothPlastic)
	elseif style == "crawler" then
		for side = -1,1,2 do
			for foreAft = -1,1,2 do
				piece("Crawler Leg Segment", Vector3.new(2,2,6), Vector3.new(side*4,2,foreAft*2), bodyColor, Enum.Material.SmoothPlastic, nil, CFrame.Angles(0,side*foreAft*math.rad(24),math.rad(side*8)))
			end
		end
		piece("Crawler Mandibles", Vector3.new(5,1,1.2), Vector3.new(0,3.2,-3), palette.Gold, Enum.Material.Metal)
	end
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffset, bb.AlwaysOnTop = UDim2.fromOffset(230,40), Vector3.new(0,(style == "boss" and 31 or 20)*s,0), true
	bb.Parent = torso
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency, text.Text = UDim2.fromScale(1,1), 1, name
	text.Font, text.TextScaled, text.TextColor3, text.Parent = Enum.Font.GothamBlack, true, palette.Cream, bb
	m.PrimaryPart = torso
	return m
end

monster("Chocolate Walker - original concept", Vector3.new(-62,1,82), 1.2, palette.Cocoa, palette.Pink, "walker")
monster("Cocoa Runner - original concept", Vector3.new(60,1,82), 1, palette.Dark, palette.Mint, "runner")
monster("Chocolate King - boss concept", Vector3.new(0,1,126), 1.6, palette.Dark, palette.Gold, "boss")
-- Additional roster exploration concepts only; this is not an approved spawn list or schedule.
monster("Choco Brute - roster concept", Vector3.new(-124,1,150), 1.25, palette.Dark, palette.Gold, "brute")
monster("Caramel Slime - roster concept", Vector3.new(126,1,150), 1.25, palette.Gold, palette.Pink, "slime")
monster("Toxic Cocoa - roster concept", Vector3.new(0,1,187), 1.1, palette.Dark, palette.Mint, "toxic")
monster("Frozen Fudge - roster concept", Vector3.new(-98,1,102), 1.05, palette.Cocoa, Color3.fromRGB(154,225,255), "frozen")
monster("Choco Skeleton - roster concept", Vector3.new(92,1,108), 1, palette.Dark, palette.Gold, "skeleton")
monster("Cocoa Crawler - roster concept", Vector3.new(0,1,210), 1, palette.Dark, palette.Pink, "crawler")

-- Additional lobby dressing makes the lobby read as a destination, not only a pad area.
local lobbyDetail = folder(lobby, "Lobby Architectural Details")
for side = -1, 1, 2 do
	part(lobbyDetail, "Gallery Fluted Column", Vector3.new(3,24,3), CFrame.new(side*36,13,-405), palette.Gold, Enum.Material.Metal)
	part(lobbyDetail, "Column Capital", Vector3.new(7,2,7), CFrame.new(side*36,26,-405), palette.Pink, Enum.Material.SmoothPlastic)
	part(lobbyDetail, "Plaza Bench Seat", Vector3.new(22,2,5), CFrame.new(side*76,3,-326), palette.Cocoa, Enum.Material.WoodPlanks)
	for x = -1, 1, 2 do
		part(lobbyDetail, "Bench Leg", Vector3.new(2,4,5), CFrame.new(side*76+x*8,1,-326), palette.Dark, Enum.Material.Wood)
	end
end
local fountain = folder(lobby, "Chocolate Fountain Landmark")
disk(fountain, "Fountain Basin", 28, 4, CFrame.new(0,3,-326), palette.Dark, Enum.Material.Marble)
disk(fountain, "Fountain Pool", 22, 1, CFrame.new(0,5.5,-326), palette.Cocoa, Enum.Material.SmoothPlastic)
part(fountain, "Fountain Column", Vector3.new(5,16,5), CFrame.new(0,12,-326), palette.Gold, Enum.Material.Metal)
disk(fountain, "Fountain Crown", 16, 3, CFrame.new(0,21,-326), palette.Pink, Enum.Material.SmoothPlastic)
local fountainGlow = Instance.new("PointLight")
fountainGlow.Color, fountainGlow.Brightness, fountainGlow.Range = Color3.fromRGB(255,173,110), 1.2, 24
fountainGlow.Parent = fountain:FindFirstChild("Fountain Crown")

-- A compact, consistent streetscape pass: lanterns and planter beds along the main route.
local streetscape = folder(town, "Street Furniture and Planters")
for z = -150, 150, 75 do
	for _, x in ipairs({-52,52}) do
		part(streetscape, "Streetlamp Post", Vector3.new(2,17,2), CFrame.new(x,8,z), palette.Dark, Enum.Material.Metal)
		part(streetscape, "Streetlamp Hood", Vector3.new(6,2,6), CFrame.new(x,17,z), palette.Gold, Enum.Material.Metal)
		local lantern = part(streetscape, "Warm Lantern", Vector3.new(4,4,4), CFrame.new(x,14,z), palette.Cream, Enum.Material.Neon, Enum.PartType.Ball)
		local light = Instance.new("PointLight")
		light.Color, light.Brightness, light.Range, light.Parent = Color3.fromRGB(255,201,142), 1.8, 26, lantern
		local planterX = x + (x > 0 and 13 or -13)
		part(streetscape, "Planter", Vector3.new(16,3,12), CFrame.new(planterX,1,z), palette.Cocoa, Enum.Material.WoodPlanks)
		part(streetscape, "Shrub", Vector3.new(10,5,8), CFrame.new(planterX,5,z), palette.Mint, Enum.Material.Grass, Enum.PartType.Ball)
	end
end

town.Parent = root
print("CHOCO CHAOS Phase 1 visual blockout generated. Inspect Workspace.ChocoChaos_Phase1 and save as .rbxlx.")
