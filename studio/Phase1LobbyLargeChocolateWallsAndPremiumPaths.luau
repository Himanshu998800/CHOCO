-- Phase 1 lobby refinement: continuous tall chocolate walls, a premium paver route,
-- and only the bakery, character shop, spin pavilion, four queue pads, and three floor chocolates.
-- Safe to rerun: the generated wall/path/chocolate folders are replaced by name.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
local bounds = root:FindFirstChild("Lobby Invisible Boundaries")
assert(lobby and bounds, "Lobby or lobby boundaries missing")

local CX, CZ = 900, -385
local HALF_W, HALF_D = 160, 140
local floorTop = 1

local function newPart(parent, name, size, position, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(position)
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

-- The current border walls themselves form a complete, solid visual perimeter.
local oldBorder = lobby:FindFirstChild("Chocolate Border Walls")
if oldBorder then oldBorder:Destroy() end
local border = Instance.new("Folder")
border.Name = "Chocolate Border Walls"
border.Parent = lobby

local cocoa = {
	Color3.fromRGB(65, 37, 29),
	Color3.fromRGB(79, 45, 34),
	Color3.fromRGB(92, 54, 39),
	Color3.fromRGB(70, 40, 33),
}
local milk = Color3.fromRGB(133, 78, 48)
local cream = Color3.fromRGB(231, 195, 145)
local caramel = Color3.fromRGB(193, 117, 54)
local candy = {
	Color3.fromRGB(202, 61, 72),
	Color3.fromRGB(245, 184, 68),
	Color3.fromRGB(83, 166, 147),
	Color3.fromRGB(153, 105, 181),
}

local wallHeight, courseHeight, thickness = 36, 9, 14
local function wallRun(axis, fixed, startAt, length, name)
	for course = 0, 3 do
		local segments = {}
		if course % 2 == 0 then
			table.insert(segments, {startAt + 5, 10})
			for along = startAt + 20, startAt + length - 20, 20 do table.insert(segments, {along, 20}) end
			table.insert(segments, {startAt + length - 5, 10})
		else
			for along = startAt + 10, startAt + length - 10, 20 do table.insert(segments, {along, 20}) end
		end
		for i, segment in ipairs(segments) do
			local along, segmentLength = segment[1], segment[2]
			local center, size
			if axis == "Z" then
				center = Vector3.new(fixed, floorTop + courseHeight / 2 + course * courseHeight, along)
				size = Vector3.new(thickness, courseHeight, segmentLength)
			else
				center = Vector3.new(along, floorTop + courseHeight / 2 + course * courseHeight, fixed)
				size = Vector3.new(segmentLength, courseHeight, thickness)
			end
			local brick = newPart(border, name .. " Chocolate Block " .. course .. "_" .. i, size, center, cocoa[(course + i) % #cocoa + 1], Enum.Material.Brick)
			brick.CanCollide = true
			brick.CastShadow = true
		end
	end
end

-- Walls extend continuously along all four sides. There is no doorway or gate.
wallRun("Z", CX - HALF_W + thickness / 2, CZ - HALF_D, HALF_D * 2, "West Tall Cocoa Wall")
wallRun("Z", CX + HALF_W - thickness / 2, CZ - HALF_D, HALF_D * 2, "East Tall Cocoa Wall")
wallRun("X", CZ - HALF_D + thickness / 2, CX - HALF_W, HALF_W * 2, "North Tall Cocoa Wall")
wallRun("X", CZ + HALF_D - thickness / 2, CX - HALF_W, HALF_W * 2, "South Tall Cocoa Wall")

-- Continuous rounded frosting caps visually stitch every wall together.
for _, spec in ipairs({
	{Vector3.new(thickness, 3, HALF_D * 2), Vector3.new(CX - HALF_W + thickness / 2, 38.5, CZ), "West Milk Chocolate Cap"},
	{Vector3.new(thickness, 3, HALF_D * 2), Vector3.new(CX + HALF_W - thickness / 2, 38.5, CZ), "East Milk Chocolate Cap"},
	{Vector3.new(HALF_W * 2, 3, thickness), Vector3.new(CX, 38.5, CZ - HALF_D + thickness / 2), "North Milk Chocolate Cap"},
	{Vector3.new(HALF_W * 2, 3, thickness), Vector3.new(CX, 38.5, CZ + HALF_D - thickness / 2), "South Milk Chocolate Cap"},
}) do
	local cap = newPart(border, spec[3], spec[1], spec[2], milk, Enum.Material.SmoothPlastic)
	cap.CanCollide = true
	cap.CastShadow = true
end

-- Raised candy bonbons and glossy caramel drips decorate the inside face of the wall.
local function disc(name, pos, faceAxis, diameter, depth, color, material)
	local p = newPart(border, name, Vector3.new(diameter, depth, diameter), pos, color, material or Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	if faceAxis == "X" then p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)) end
	if faceAxis == "Z" then p.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(90), 0, 0) end
	p.CanCollide, p.CanTouch = false, false
	return p
end

local function faceCandy(axis, fixed, startAt, endAt, step)
	for along = startAt, endAt, step do
		local pos
		if axis == "Z" then pos = Vector3.new(fixed, 21, along) else pos = Vector3.new(along, 21, fixed) end
		local color = candy[(math.floor(along / step) % #candy) + 1]
		disc("Large Chocolate Wall Candy Medallion Rim", pos, axis, 8, 1.4, cream, Enum.Material.Marble)
		local inner = pos
		if axis == "Z" then inner += Vector3.new(0, 0, fixed < CZ and 0.9 or -0.9) else inner += Vector3.new(fixed < CZ and 0.9 or -0.9, 0, 0) end
		disc("Raised Candy Center", inner, axis, 5.2, 2.1, color, Enum.Material.SmoothPlastic)
		local dripPos
		if axis == "Z" then dripPos = Vector3.new(fixed < CX and fixed + 1.4 or fixed - 1.4, 32, along + 10) else dripPos = Vector3.new(along + 10, 32, fixed < CZ and fixed + 1.4 or fixed - 1.4) end
		local drip = newPart(border, "Sculpted Caramel Wall Drip", Vector3.new(2.5, 11, 1.2), dripPos, caramel, Enum.Material.SmoothPlastic)
		drip.CanCollide, drip.CanTouch = false, false
		local bead = newPart(border, "Caramel Drip Rounded End", Vector3.new(2.5, 2.5, 2.5), dripPos - Vector3.new(0, 5.2, 0), caramel, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		bead.CanCollide, bead.CanTouch = false, false
	end
end

-- Inward-facing wall surfaces.
faceCandy("Z", CX - HALF_W + thickness, CZ - HALF_D + 20, CZ + HALF_D - 20, 40)
faceCandy("Z", CX + HALF_W - thickness, CZ - HALF_D + 20, CZ + HALF_D - 20, 40)
faceCandy("X", CZ - HALF_D + thickness, CX - HALF_W + 20, CX + HALF_W - 20, 40)
faceCandy("X", CZ + HALF_D - thickness, CX - HALF_W + 20, CX + HALF_W - 20, 40)

-- Remove builds and signage beyond the requested three landmarks.
for _, name in ipairs({
	"Recipe Collection Pavilion",
	"Phase1 Collections and Exhibits",
	"Lobby Quest Board",
	"Welcome Arch Left",
	"Welcome Arch Right",
	"Welcome Arch Top",
	"Sign - CHOCO CHAOS",
	"Chocolate Plaza",
}) do
	local item = lobby:FindFirstChild(name)
	if item then item:Destroy() end
end

-- Remove the two overlapping old path groups and make one paver-and-inlay system.
for _, name in ipairs({"Lobby Footpaths - Phase Ready", "Bake Or Die Lobby Paths", "Premium Cocoa Stone Footpaths"}) do
	local item = lobby:FindFirstChild(name)
	if item then item:Destroy() end
end
local paths = Instance.new("Folder")
paths.Name = "Premium Cocoa Stone Footpaths"
paths.Parent = lobby

local stoneColors = {
	Color3.fromRGB(204, 181, 148),
	Color3.fromRGB(187, 163, 131),
	Color3.fromRGB(217, 197, 167),
	Color3.fromRGB(176, 153, 126),
}
local tileSize = 4.05
local function pavingTile(x, z, index)
	local tile = newPart(paths, "Individually Laid Cobble Paver", Vector3.new(3.9, 0.66, 3.9), Vector3.new(x, floorTop + 0.33, z), stoneColors[index % #stoneColors + 1], Enum.Material.Cobblestone)
	tile.CanCollide, tile.CanTouch = true, true
	return tile
end

local function pathZ(xCenter, zStart, zEnd, width, phase)
	local sign = zEnd >= zStart and 1 or -1
	local rows = math.floor(width / tileSize)
	local rowStart = -math.floor(rows / 2)
	local i = 0
	for z = zStart, zEnd, 4.1 do
		for row = 0, rows - 1 do pavingTile(xCenter + (rowStart + row) * tileSize, z, i + row + phase) end
		i += 1
	end
	local len = math.abs(zEnd - zStart) + 4.1
	for _, side in ipairs({-1, 1}) do
		local trim = newPart(paths, "Dark Cocoa Stone Path Border", Vector3.new(1.1, 0.8, len), Vector3.new(xCenter + side * (width / 2 + 1.5), floorTop + 0.12, (zStart + zEnd) / 2), Color3.fromRGB(82, 53, 40), Enum.Material.Slate)
		trim.CanCollide = true
		local inlay = newPart(paths, "Brushed Brass Path Inlay", Vector3.new(0.24, 0.86, len), Vector3.new(xCenter + side * (width / 2 + 0.77), floorTop + 0.12, (zStart + zEnd) / 2), Color3.fromRGB(190, 145, 72), Enum.Material.Metal)
		inlay.CanCollide = true
	end
end

local function pathX(xStart, xEnd, zCenter, width, phase)
	local direction = xEnd >= xStart and 1 or -1
	local rows = math.floor(width / tileSize)
	local rowStart = -math.floor(rows / 2)
	local i = 0
	for x = xStart, xEnd, 4.1 * direction do
		for row = 0, rows - 1 do pavingTile(x, zCenter + (rowStart + row) * tileSize, i + row + phase) end
		i += 1
	end
	local len = math.abs(xEnd - xStart) + 4.1
	for _, side in ipairs({-1, 1}) do
		local trim = newPart(paths, "Dark Cocoa Stone Path Border", Vector3.new(len, 0.8, 1.1), Vector3.new((xStart + xEnd) / 2, floorTop + 0.12, zCenter + side * (width / 2 + 1.5)), Color3.fromRGB(82, 53, 40), Enum.Material.Slate)
		trim.CanCollide = true
		local inlay = newPart(paths, "Brushed Brass Path Inlay", Vector3.new(len, 0.86, 0.24), Vector3.new((xStart + xEnd) / 2, floorTop + 0.12, zCenter + side * (width / 2 + 0.77)), Color3.fromRGB(190, 145, 72), Enum.Material.Metal)
		inlay.CanCollide = true
	end
end

-- One connected walk network links the spawn, the four pads, bakery, shop and spin pavilion.
pathZ(900, -258, -442, 18, 0)
pathX(824, 900, -365, 14, 17)
pathZ(824, -365, -386, 14, 29)
pathX(900, 977, -340, 14, 41)

-- Three small, detailed chocolate samples sit beside the walk instead of adding another building.
local chocolateFolder = lobby:FindFirstChild("Floor Chocolate Showcase")
if chocolateFolder then chocolateFolder:Destroy() end
chocolateFolder = Instance.new("Folder")
chocolateFolder.Name = "Floor Chocolate Showcase"
chocolateFolder.Parent = lobby

local function makeChocolateBar(name, center, baseColor, accentColor, wrapped)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = chocolateFolder
	local px, py, pz = center.X, center.Y, center.Z
	local plate = newPart(model, "Low Chocolate Sample Tile", Vector3.new(9, 0.8, 7), Vector3.new(px, py + 0.4, pz), Color3.fromRGB(95, 60, 44), Enum.Material.Slate)
	plate.CanCollide = false
	if wrapped then
		local foil = newPart(model, "Embossed Candy Wrapper", Vector3.new(6.4, 2.2, 4.6), Vector3.new(px, py + 1.9, pz), accentColor, Enum.Material.Metal)
		foil.CanCollide = false
		for _, dx in ipairs({-2.9, 2.9}) do
			local fold = newPart(model, "Wrapper Crimped Fold", Vector3.new(0.7, 2.7, 5), Vector3.new(px + dx, py + 1.9, pz), accentColor, Enum.Material.Metal)
			fold.CFrame *= CFrame.Angles(0, 0, math.rad(dx < 0 and -12 or 12))
			fold.CanCollide = false
		end
		local seal = newPart(model, "Raised Wrapper Seal", Vector3.new(2.8, 0.5, 2.8), Vector3.new(px, py + 3.15, pz), cream, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		seal.CanCollide = false
	else
		local bar = newPart(model, "Solid Artisanal Chocolate Bar", Vector3.new(6.5, 1.5, 4.6), Vector3.new(px, py + 1.55, pz), baseColor, Enum.Material.SmoothPlastic)
		bar.CanCollide = false
		for row = -1, 1 do
			for col = -1, 1 do
				local square = newPart(model, "Raised Chocolate Bar Segment", Vector3.new(1.8, 0.5, 1.25), Vector3.new(px + col * 1.95, py + 2.55, pz + row * 1.35), accentColor, Enum.Material.SmoothPlastic)
				square.CanCollide = false
			end
		end
		local truffle = newPart(model, "Hand Rolled Truffle", Vector3.new(2.8, 2.8, 2.8), Vector3.new(px, py + 3.3, pz), accentColor, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		truffle.CanCollide = false
	end
	for _, part in ipairs(model:GetDescendants()) do if part:IsA("BasePart") then part.Anchored = true end end
end

makeChocolateBar("Ruby Truffle Bar", Vector3.new(870, floorTop, -350), Color3.fromRGB(87, 47, 36), Color3.fromRGB(175, 74, 87), false)
makeChocolateBar("Golden Caramel Wrapped Chocolate", Vector3.new(930, floorTop, -350), Color3.fromRGB(93, 52, 36), Color3.fromRGB(201, 153, 75), true)
makeChocolateBar("Dark Cocoa Bonbon Block", Vector3.new(870, floorTop, -415), Color3.fromRGB(58, 34, 29), Color3.fromRGB(143, 85, 58), false)

-- Keep static display characters firmly anchored on their stands.
for _, name in ipairs({"Character Displays", "Character Shop"}) do
	local display = lobby:FindFirstChild(name)
	if display then for _, p in ipairs(display:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end end
end

return "Lobby refinement complete: continuous 36-stud chocolate walls with no gate, four existing square queue pads, one bakery, one character shop, one spin pavilion, a single premium paver route, and three anchored floor chocolate models."
