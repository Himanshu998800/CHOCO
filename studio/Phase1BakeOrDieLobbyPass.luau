-- Outdoor bakery-market lobby pass inspired by Bake or Die's compact service hub.
-- Removes the broad lobby slabs and the enclosed Chocolate Vault hall, preserves
-- all 100 chocolate designs in ServerStorage, and replaces the hall with one
-- open bakery kiosk and a small sample counter.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby folder not found")
local bounds = root:FindFirstChild("Lobby Invisible Boundaries")
assert(bounds, "Lobby Invisible Boundaries missing")
local centerX, centerZ = 900, -385

local function makePart(parent, name, size, position, color, material, shape)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame = name, size, CFrame.new(position)
	part.Anchored, part.Color, part.Material = true, color, material or Enum.Material.SmoothPlastic
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then part.Shape = shape end
	part.Parent = parent
	return part
end

-- Replace the two broad slab parts with a continuous mosaic of individual lobby
-- ground tiles. The mosaic ends exactly at the existing invisible border.
local oldGround = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
if oldGround then oldGround:Destroy() end
local mosaic = Instance.new("Folder")
mosaic.Name, mosaic.Parent = "Bake Or Die Lobby Ground Mosaic", lobby
for ix = 0, 17 do
	local x = 730 + ix * 20
	for iz = 0, 15 do
		local z = -535 + iz * 20
		local variation = (ix * 7 + iz * 11) % 5
		local colors = {
			Color3.fromRGB(177, 145, 103), Color3.fromRGB(166, 134, 95),
			Color3.fromRGB(185, 154, 112), Color3.fromRGB(158, 127, 91),
			Color3.fromRGB(172, 140, 99),
		}
		local tile = makePart(mosaic, "Packed Cocoa Earth Tile", Vector3.new(20, 6, 20), Vector3.new(x, -2, z), colors[variation + 1], Enum.Material.Sand)
		tile:SetAttribute("LobbyGroundTile", true)
	end
end
for _, name in ipairs({"Lobby Island", "Lobby Floor"}) do
	local old = lobby:FindFirstChild(name)
	if old then old:Destroy() end
end

-- Preserve all named chocolate designs, but remove their large enclosed hall.
local storage = game:GetService("ServerStorage"):FindFirstChild("ChocoChaosChocolateCatalog")
if not storage then
	storage = Instance.new("Folder")
	storage.Name, storage.Parent = "ChocoChaosChocolateCatalog", game:GetService("ServerStorage")
end
local exhibits = lobby:FindFirstChild("Phase1 Collections and Exhibits")
local vault = exhibits and exhibits:FindFirstChild("100 Chocolate Designs - Visual Catalog")
if vault then
	for _, case in ipairs(vault:GetChildren()) do
		if case:IsA("Model") then
			for _, item in ipairs(case:GetChildren()) do
				if item:IsA("Model") then
					item:SetAttribute("ChocolateFamily", case.Name)
					if not storage:FindFirstChild(item.Name) then item.Parent = storage end
				end
			end
		end
	end
	vault:Destroy()
end

-- Replace only this pass's paths and bakery kiosk on repeat runs.
for _, name in ipairs({"Bake Or Die Lobby Paths", "Choco Bakery Kiosk"}) do
	local old = lobby:FindFirstChild(name)
	if old then old:Destroy() end
end
local paths = Instance.new("Folder")
paths.Name, paths.Parent = "Bake Or Die Lobby Paths", lobby
local pathColor = Color3.fromRGB(154, 122, 91)
local pathDark = Color3.fromRGB(84, 59, 47)
makePart(paths, "South Entry Cobble Walk", Vector3.new(14, .24, 44), Vector3.new(centerX, 1.15, -252), pathColor, Enum.Material.Cobblestone)
makePart(paths, "Main Market Walk", Vector3.new(12, .24, 108), Vector3.new(centerX, 1.15, -328), pathColor, Enum.Material.Cobblestone)
makePart(paths, "Bakery Walk", Vector3.new(10, .24, 38), Vector3.new(centerX, 1.15, -427), pathColor, Enum.Material.Cobblestone)
makePart(paths, "Character Shop Walk", Vector3.new(62, .24, 8), Vector3.new(854, 1.15, -390), pathColor, Enum.Material.Cobblestone)
makePart(paths, "Spin Wheel Walk", Vector3.new(54, .24, 8), Vector3.new(927, 1.15, -357), pathColor, Enum.Material.Cobblestone)
for _, x in ipairs({894, 906}) do
	makePart(paths, "Market Walk Cocoa Edge", Vector3.new(.5, .12, 44), Vector3.new(x, 1.32, -252), Color3.fromRGB(207, 163, 87), Enum.Material.Metal)
end

-- Bake/diner anchor: open sides, a service counter, oven, mixer and shelf.
local bakery = Instance.new("Model")
bakery.Name, bakery.Parent = "Choco Bakery Kiosk", lobby
local wood = Color3.fromRGB(104, 65, 47)
local woodLight = Color3.fromRGB(157, 104, 67)
local cocoa = Color3.fromRGB(63, 42, 39)
local gold = Color3.fromRGB(236, 183, 92)
local cream = Color3.fromRGB(245, 219, 172)
makePart(bakery, "Bakery Deck", Vector3.new(88, .5, 56), Vector3.new(900, 1.25, -470), pathDark, Enum.Material.Slate)
makePart(bakery, "Back Timber Wall", Vector3.new(82, 17, 2), Vector3.new(900, 9.75, -497), wood, Enum.Material.WoodPlanks)
for _, side in ipairs({-1, 1}) do
	makePart(bakery, "Open Stall Side Post", Vector3.new(3, 18, 3), Vector3.new(900 + side * 41, 10, -469), woodLight, Enum.Material.WoodPlanks)
	makePart(bakery, "Open Stall Side Rail", Vector3.new(3, 3, 34), Vector3.new(900 + side * 41, 3, -467), wood, Enum.Material.WoodPlanks)
end
makePart(bakery, "Bakery Roof", Vector3.new(94, 3, 62), Vector3.new(900, 20, -470), cocoa, Enum.Material.WoodPlanks)
makePart(bakery, "Front Awning", Vector3.new(90, 1.5, 12), Vector3.new(900, 16.5, -438), gold, Enum.Material.WoodPlanks)
makePart(bakery, "Service Counter Cocoa Base", Vector3.new(70, 4, 6), Vector3.new(900, 3.5, -444), wood, Enum.Material.WoodPlanks)
makePart(bakery, "Marble Counter Top", Vector3.new(74, .8, 7), Vector3.new(900, 5.9, -444), cream, Enum.Material.Marble)
makePart(bakery, "Counter Gold Front Trim", Vector3.new(70, .5, .35), Vector3.new(900, 2.2, -440.8), gold, Enum.Material.Metal)

-- Simple display tools reference the grinder/mixer/oven/shelf stations.
makePart(bakery, "Chocolate Mixer Bowl", Vector3.new(12, 7, 10), Vector3.new(872, 4.5, -481), Color3.fromRGB(104, 142, 132), Enum.Material.Metal)
makePart(bakery, "Mixer Gold Rim", Vector3.new(13, .7, 11), Vector3.new(872, 8.2, -481), gold, Enum.Material.Metal)
makePart(bakery, "Chocolate Mixer Paddle", Vector3.new(1, 9, 1), Vector3.new(872, 13, -481), woodLight, Enum.Material.WoodPlanks)
makePart(bakery, "Bakery Oven", Vector3.new(13, 12, 12), Vector3.new(896, 7, -482), cocoa, Enum.Material.Slate)
makePart(bakery, "Oven Door", Vector3.new(8, 7, .8), Vector3.new(896, 6.2, -475.6), gold, Enum.Material.Metal)
makePart(bakery, "Oven Window", Vector3.new(4.5, 3.5, .3), Vector3.new(896, 7, -475.1), Color3.fromRGB(255, 180, 83), Enum.Material.Neon)
makePart(bakery, "Cooling Shelf", Vector3.new(17, 1, 10), Vector3.new(922, 5, -482), woodLight, Enum.Material.WoodPlanks)
makePart(bakery, "Cooling Shelf Upper", Vector3.new(17, 1, 10), Vector3.new(922, 11, -482), woodLight, Enum.Material.WoodPlanks)
for _, y in ipairs({7, 13}) do
	for _, x in ipairs({916, 922, 928}) do makePart(bakery, "Candy Display Tray", Vector3.new(4, 1, 4), Vector3.new(x, y, -482), gold, Enum.Material.Metal) end
end

-- A compact chocolate sample case replaces the full exhibition hall.
makePart(bakery, "Small Chocolate Sample Case Base", Vector3.new(42, 2, 5), Vector3.new(900, 7.2, -438.5), cocoa, Enum.Material.Slate)
makePart(bakery, "Sample Case Glass Top", Vector3.new(42, .4, 5), Vector3.new(900, 11, -438.5), Color3.fromRGB(206, 242, 241), Enum.Material.Glass)
for _, x in ipairs({879, 921}) do makePart(bakery, "Glass Case Support", Vector3.new(.5, 4, 5), Vector3.new(x, 9, -438.5), cream, Enum.Material.Glass) end

-- Raised 3D sign strokes keep the front sign readable in Edit captures.
local sign = makePart(bakery, "CHOCO BAKERY Signboard", Vector3.new(64, 5, .8), Vector3.new(900, 24, -436), cocoa, Enum.Material.WoodPlanks)
local lettering = Instance.new("Folder")
lettering.Name, lettering.Parent = "Bakery Raised 3D Lettering", sign
local glyphs = {A="abcefg", B="cdefg", C="adef", D="bcdeg", E="adefg", H="bcefg", K="bcefg", L="def", O="abcdef", R="abcefg", S="acdfg", T="defg", Y="bcdfg"}
local seg = {a={0,.55,.68,.1}, g={0,0,.68,.1}, d={0,-.55,.68,.1}, f={-.34,.28,.1,.5}, b={.34,.28,.1,.5}, e={-.34,-.28,.1,.5}, c={.34,-.28,.1,.5}}
local title, scale = "CHOCO BAKERY", 2.7
local gap = 4.2
for i = 1, #title do
	local ch = title:sub(i, i)
	local pattern = glyphs[ch] or ""
	local cx = 900 + (i - (#title + 1) / 2) * gap
	for j = 1, #pattern do
		local s = seg[pattern:sub(j, j)]
		local stroke = makePart(lettering, "Raised Letter Stroke " .. ch, Vector3.new(s[3] * scale, s[4] * scale, .18), Vector3.new(cx + s[1] * scale, 24 + s[2] * scale, -435.55), Color3.fromRGB(255, 220, 142), Enum.Material.Neon)
		stroke.CanCollide, stroke.CanTouch = false, false
	end
end

-- Static daily quest/badge board near the queue entrance, matching the reference hub's lobby navigation.
local oldBoard = lobby:FindFirstChild("Lobby Quest Board")
if oldBoard then oldBoard:Destroy() end
local questBoard = Instance.new("Model")
questBoard.Name, questBoard.Parent = "Lobby Quest Board", lobby
local boardX, boardZ = 1060, -315
makePart(questBoard, "Quest Board Backing", Vector3.new(24, 13, 2), Vector3.new(boardX, 10, boardZ), wood, Enum.Material.WoodPlanks)
for _, x in ipairs({boardX - 10, boardX + 10}) do
	makePart(questBoard, "Quest Board Post", Vector3.new(2, 13, 2), Vector3.new(x, 8, boardZ), woodLight, Enum.Material.WoodPlanks)
	makePart(questBoard, "Post Gold Cap", Vector3.new(3, 1, 3), Vector3.new(x, 15, boardZ), gold, Enum.Material.Metal)
end
for i, color in ipairs({Color3.fromRGB(234, 205, 140), Color3.fromRGB(205, 224, 194), Color3.fromRGB(235, 190, 184)}) do
	local card = makePart(questBoard, "Static Quest Card " .. i, Vector3.new(6, 5, .35), Vector3.new(boardX - 7 + (i - 1) * 7, 9, boardZ + 1.2), color, Enum.Material.SmoothPlastic)
	card.CanCollide = false
end
makePart(questBoard, "Quest Board Header", Vector3.new(22, 2, 1), Vector3.new(boardX, 16.5, boardZ + 1), gold, Enum.Material.Metal)
local questGuiPart = makePart(questBoard, "Daily Quest Title Plate", Vector3.new(23, 3, .6), Vector3.new(boardX, 17, boardZ + 1.5), cocoa, Enum.Material.WoodPlanks)
local questLettering = Instance.new("Folder")
questLettering.Name, questLettering.Parent = "Daily Quest Raised Lettering", questGuiPart
local questGlyphs = {A="abcefg", D="bcdeg", I="bc", L="def", Q="abcdfg", S="acdfg", T="defg", U="bcdef", Y="bcdfg"}
local questSegments = {a={0,.55,.68,.1}, g={0,0,.68,.1}, d={0,-.55,.68,.1}, f={-.34,.28,.1,.5}, b={.34,.28,.1,.5}, e={-.34,-.28,.1,.5}, c={.34,-.28,.1,.5}}
local questTitle, questScale, questGap = "QUESTS", 2.15, 3.1
for i = 1, #questTitle do
	local ch = questTitle:sub(i, i)
	local pattern = questGlyphs[ch] or ""
	local cx = boardX + (i - (#questTitle + 1) / 2) * questGap
	for j = 1, #pattern do
		local s = questSegments[pattern:sub(j, j)]
		local stroke = makePart(questLettering, "Raised Quest Letter Stroke " .. ch, Vector3.new(s[3] * questScale, s[4] * questScale, .16), Vector3.new(cx + s[1] * questScale, 17 + s[2] * questScale, boardZ + 1.85), Color3.fromRGB(255, 224, 159), Enum.Material.Neon)
		stroke.CanCollide, stroke.CanTouch = false, false
	end
end

-- Put six sample designs on the compact counter and keep the full design set hidden for later.
local samples = Instance.new("Folder")
samples.Name, samples.Parent = "Chocolate Counter Samples", bakery
local sampleNames = {"Classic Cocoa Chocolate Bar", "Caramel Praline", "Mint Truffle", "Raspberry Bonbon", "Orange Lollipop", "Hazelnut Heart Chocolate"}
for i, name in ipairs(sampleNames) do
	local source = storage:FindFirstChild(name)
	if source and source:IsA("Model") then
		local clone = source:Clone()
		clone.Name = name .. " - Bakery Sample"
		clone.Parent = samples
		local x = 882 + (i - 1) * 7.2
		clone:PivotTo(CFrame.new(x, 9.1, -438.5))
	end
end

-- The southern chocolate wall is continuous. Keep the spawn inside its inner face.
local spawn = lobby:FindFirstChild("LobbySpawn")
if spawn and spawn:IsA("BasePart") then spawn.CFrame = CFrame.new(centerX, 1.5, centerZ + 115) end

local hiddenCount = 0
for _, item in ipairs(storage:GetChildren()) do if item:IsA("Model") then hiddenCount += 1 end end
return string.format("Replaced the broad lobby slabs with tiled ground, removed the Chocolate Vault hall, staged %d chocolate designs in ServerStorage, and built a compact open Choco Bakery kiosk.", hiddenCount)
