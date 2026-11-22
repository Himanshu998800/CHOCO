-- Compact the Phase 1 lobby and add a themed chocolate perimeter.
-- Re-runnable: ground/walls are rebuilt; queue pads and shop board are moved to absolute positions.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
local bounds = root:FindFirstChild("Lobby Invisible Boundaries")
assert(lobby and bounds, "Lobby or lobby bounds missing")

local CX, CZ = 900, -385
local HALF_W, HALF_D = 160, 140

local function part(parent, name, size, position, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, CFrame.new(position)
	p.Anchored, p.Color, p.Material = true, color, material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

-- Compact the invisible collision border to the new 320x280-stud footprint.
local sideWalls, endWalls = {}, {}
for _, p in ipairs(bounds:GetChildren()) do
	if p:IsA("BasePart") and p.Name == "Invisible Lobby Side Wall" then table.insert(sideWalls, p) end
	if p:IsA("BasePart") and p.Name == "Invisible Lobby End Wall" then table.insert(endWalls, p) end
end
assert(#sideWalls >= 2 and #endWalls >= 2, "Expected four existing lobby bounds")
sideWalls[1].Size, sideWalls[1].CFrame = Vector3.new(1,120,280), CFrame.new(CX-HALF_W,60,CZ)
sideWalls[2].Size, sideWalls[2].CFrame = Vector3.new(1,120,280), CFrame.new(CX+HALF_W,60,CZ)
endWalls[1].Size, endWalls[1].CFrame = Vector3.new(320,120,1), CFrame.new(CX,60,CZ-HALF_D)
endWalls[2].Size, endWalls[2].CFrame = Vector3.new(320,120,1), CFrame.new(CX,60,CZ+HALF_D)

-- Rebuild the ground as individual sand tiles ending exactly at the invisible border.
local oldGround = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
if oldGround then oldGround:Destroy() end
local ground = Instance.new("Folder")
ground.Name, ground.Parent = "Bake Or Die Lobby Ground Mosaic", lobby
local sandColors = {
	Color3.fromRGB(177,145,103), Color3.fromRGB(166,134,95), Color3.fromRGB(185,154,112),
	Color3.fromRGB(158,127,91), Color3.fromRGB(172,140,99),
}
for ix = 0, 15 do
	for iz = 0, 13 do
		local variant = (ix*7 + iz*11) % #sandColors + 1
		part(ground, "Packed Cocoa Earth Tile", Vector3.new(20,6,20), Vector3.new(750+ix*20,-2,-515+iz*20), sandColors[variant], Enum.Material.Sand)
	end
end

-- Keep every lobby entry and queue element inside the reduced boundary.
local spawn = lobby:FindFirstChild("LobbySpawn")
if spawn and spawn:IsA("BasePart") then spawn.CFrame = CFrame.new(CX,1.5,CZ+123) end
local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
if pads then
	for _, model in ipairs(pads:GetChildren()) do
		if model:IsA("Model") then
			local floor = model:FindFirstChild("Square Pad Floor")
			local targetZ = -282
			if floor then model:PivotTo(model:GetPivot()+Vector3.new(0,0,targetZ-floor.Position.Z)) end
		end
	end
end
local earlierPaths = lobby:FindFirstChild("Lobby Footpaths - Phase Ready")
if earlierPaths then
	for _, name in ipairs({"South Entry Walk","Walk Gold Edge"}) do
		for _, p in ipairs(earlierPaths:GetChildren()) do
			if p:IsA("BasePart") and p.Name == name then p.CFrame = CFrame.new(p.Position.X,p.Position.Y,-268) end
		end
	end
end
local bakePaths = lobby:FindFirstChild("Bake Or Die Lobby Paths")
if bakePaths then
	for _, name in ipairs({"South Entry Cobble Walk","Market Walk Cocoa Edge"}) do
		for _, p in ipairs(bakePaths:GetChildren()) do
			if p:IsA("BasePart") and p.Name == name then p.CFrame = CFrame.new(p.Position.X,p.Position.Y,-276) end
		end
	end
end
local questBoard = lobby:FindFirstChild("Lobby Quest Board")
if questBoard then
	local priorX = questBoard:GetAttribute("CompactLobbyX") or 1060
	local dx = 1043-priorX
	if dx ~= 0 then
		for _, p in ipairs(questBoard:GetDescendants()) do if p:IsA("BasePart") then p.CFrame = p.CFrame+Vector3.new(dx,0,0) end end
	end
	questBoard:SetAttribute("CompactLobbyX",1043)
end

-- Static lobby character displays must not fall or drift off their stands.
for _, name in ipairs({"Character Displays","Character Shop"}) do
	local display = lobby:FindFirstChild(name)
	if display then
		for _, p in ipairs(display:GetDescendants()) do
			if p:IsA("BasePart") then p.Anchored = true end
		end
	end
end

-- Chocolate wall border: cocoa-brick body, milk-chocolate frosting cap, and candy toppings.
local oldBorder = lobby:FindFirstChild("Chocolate Border Walls")
if oldBorder then oldBorder:Destroy() end
local border = Instance.new("Folder")
border.Name, border.Parent = "Chocolate Border Walls", lobby
local dark = Color3.fromRGB(65,38,31)
local milk = Color3.fromRGB(133,77,48)
local frosting = Color3.fromRGB(231,190,132)
local candyColors = {
	Color3.fromRGB(238,74,119), Color3.fromRGB(255,205,76), Color3.fromRGB(73,207,190),
	Color3.fromRGB(154,107,231), Color3.fromRGB(255,239,215),
}

local wallY, wallHeight, thickness = 5.5, 9, 5
local segments = {
	{Vector3.new(thickness,wallHeight,275), Vector3.new(CX-HALF_W+2.5,wallY,CZ), "West Cocoa Wall"},
	{Vector3.new(thickness,wallHeight,275), Vector3.new(CX+HALF_W-2.5,wallY,CZ), "East Cocoa Wall"},
	{Vector3.new(315,wallHeight,thickness), Vector3.new(CX,wallY,CZ-HALF_D+2.5), "North Cocoa Wall"},
	{Vector3.new(137.5,wallHeight,thickness), Vector3.new(811.25,wallY,CZ+HALF_D-2.5), "South Cocoa Wall Left"},
	{Vector3.new(137.5,wallHeight,thickness), Vector3.new(988.75,wallY,CZ+HALF_D-2.5), "South Cocoa Wall Right"},
}
for _, spec in ipairs(segments) do
	local wall = part(border,spec[3],spec[1],spec[2],dark,Enum.Material.Brick)
	wall.CanCollide = true
	local frostingSize, frostingPos
	if spec[1].X < spec[1].Z then
		frostingSize = Vector3.new(thickness+1,1.2,spec[1].Z)
		frostingPos = spec[2]+Vector3.new(0,wallHeight/2+.1,0)
	else
		frostingSize = Vector3.new(spec[1].X,1.2,thickness+1)
		frostingPos = spec[2]+Vector3.new(0,wallHeight/2+.1,0)
	end
	part(border,spec[3].." Milk Chocolate Frosting",frostingSize,frostingPos,milk,Enum.Material.SmoothPlastic)
end

-- Raised chocolate corner chunks and candy pearls along each run.
local function pearl(name, position, size, color)
	local p = part(border,name,size,position,color,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	p.CanCollide, p.CanTouch = false, false
	return p
end
for _, x in ipairs({744,1056}) do
	for _, z in ipairs({-521,-249}) do
		part(border,"Chocolate Corner Chunk",Vector3.new(8,12,8),Vector3.new(x,6,z),dark,Enum.Material.Slate)
		pearl("Corner Candy Bonbon",Vector3.new(x,13,z),Vector3.new(5,2.5,5),candyColors[2])
	end
end
for sideIndex, x in ipairs({745.1,1054.9}) do
	for i, z in ipairs({-510,-490,-470,-450,-430,-410,-390,-370,-350,-330,-310,-290,-270,-250}) do
		local color = candyColors[(i+sideIndex-1)%#candyColors+1]
		local sprinkle = part(border,"Wall Candy Sprinkle",Vector3.new(.22,1.8,.55),Vector3.new(x,3.7+(i%2)*3,z),color,Enum.Material.Neon)
		sprinkle.CFrame = CFrame.new(sprinkle.Position)*CFrame.Angles(0,math.rad((i%3-1)*24),0)
		sprinkle.CanCollide, sprinkle.CanTouch = false, false
		pearl("Wall Candy Pearl",Vector3.new(x,10.7,z),Vector3.new(2.3,1.1,2.3),color)
	end
end

-- Larger inlaid bonbon medallions and visible frosting drips make the wall toppings readable at player height.
for sideIndex, x in ipairs({745.2,1054.8}) do
	for i, z in ipairs({-500,-460,-420,-380,-340,-300,-260}) do
		local rim = part(border,"Milk Chocolate Bonbon Medallion",Vector3.new(5,.9,5),Vector3.new(x,6.4,z),frosting,Enum.Material.Marble,Enum.PartType.Cylinder)
		rim.CFrame = CFrame.new(x,6.4,z)*CFrame.Angles(0,0,math.rad(90))
		rim.CanCollide, rim.CanTouch = false, false
		local center = pearl("Candy Bonbon Center",Vector3.new(x,6.4,z),Vector3.new(.9,3.1,3.1),candyColors[(i+sideIndex-1)%#candyColors+1])
		center.CFrame = CFrame.new(x,6.4,z)*CFrame.Angles(0,0,math.rad(90))
		local drip = part(border,"Milk Chocolate Frosting Drip",Vector3.new(.35,3.2,1.4),Vector3.new(x,8.1,z+11),milk,Enum.Material.SmoothPlastic)
		drip.CanCollide, drip.CanTouch = false, false
	end
end
for _, z in ipairs({-519.9,-250.1}) do
	local startX, endX = z < -400 and 755 or 755, z < -400 and 1045 or 870
	for x = startX, endX, 20 do
		local color = candyColors[(math.floor(x/20)%#candyColors)+1]
		local sprinkle = part(border,"Wall Candy Sprinkle",Vector3.new(1.7,1.2,.22),Vector3.new(x,4+(math.floor(x/20)%2)*3,z),color,Enum.Material.Neon)
		sprinkle.CanCollide, sprinkle.CanTouch = false, false
	end
end
for x = 930, 1045, 20 do
	local color = candyColors[(math.floor(x/20)%#candyColors)+1]
	local sprinkle = part(border,"Wall Candy Sprinkle",Vector3.new(1.7,1.2,.22),Vector3.new(x,5+(math.floor(x/20)%2)*2,-250.1),color,Enum.Material.Neon)
	sprinkle.CanCollide, sprinkle.CanTouch = false, false
end

-- Open decorative entry arch; the invisible border still encloses the lobby.
for _, x in ipairs({880,920}) do
	part(border,"Chocolate Lobby Gate Post",Vector3.new(6,14,6),Vector3.new(x,8,-249),milk,Enum.Material.WoodPlanks)
	part(border,"Frosting Gate Post Band",Vector3.new(6.6,1.4,6.6),Vector3.new(x,12,-249),frosting,Enum.Material.Marble)
	pearl("Gate Candy Topping",Vector3.new(x,16,-249),Vector3.new(3.5,3.5,3.5),x<900 and candyColors[1] or candyColors[3])
end
part(border,"Chocolate Lobby Gate Header",Vector3.new(46,4,6),Vector3.new(900,16,-249),dark,Enum.Material.Slate)
for i, x in ipairs({888,900,912}) do pearl("Gate Bonbon Inlay",Vector3.new(x,16,-245.7),Vector3.new(4,2.4,1.2),candyColors[i]) end

return "Lobby reduced to 320x280 studs; chocolate border and toppings built; character display parts anchored; all queue pads and entry details kept inside the new boundary."
