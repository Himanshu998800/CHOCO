-- CHOCO CHAOS Phase 1 supplementary map art pass.
-- Run from Studio Edit mode after BuildPhase1.luau. Reruns replace only these two detail folders.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "Run BuildPhase1.luau before this detail pass")
local town = root:FindFirstChild("Town")
local lobby = root:FindFirstChild("Lobby")
assert(town and lobby, "Town and Lobby folders are required")

local oldTown = town:FindFirstChild("Realism Detail Pass")
if oldTown then oldTown:Destroy() end
local oldEnvironment = root:FindFirstChild("Surrounding Landscape")
if oldEnvironment then oldEnvironment:Destroy() end
local oldLobby = lobby:FindFirstChild("Lobby Realism Details")
if oldLobby then oldLobby:Destroy() end
local details = Instance.new("Folder")
details.Name, details.Parent = "Realism Detail Pass", town
local environment = Instance.new("Folder")
environment.Name, environment.Parent = "Surrounding Landscape", root
local lobbyDetails = Instance.new("Folder")
lobbyDetails.Name, lobbyDetails.Parent = "Lobby Realism Details", lobby

local function make(parent, name, size, cf, color, material, shape)
	local obj = Instance.new("Part")
	obj.Name, obj.Size, obj.CFrame = name, size, cf
	obj.Anchored = true
	obj.TopSurface, obj.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	obj.Color, obj.Material = color, material
	if shape then obj.Shape = shape end
	obj.Parent = parent
	return obj
end

local cocoa = Color3.fromRGB(83, 43, 38)
local roofDark = Color3.fromRGB(68, 42, 45)
local cream = Color3.fromRGB(255, 218, 167)
local gold = Color3.fromRGB(245, 176, 83)
local green = Color3.fromRGB(79, 133, 79)

-- Warm arch sconces and planters soften the lobby arrival plaza.
for side = -1, 1, 2 do
	make(lobbyDetails, "Lobby Planter", Vector3.new(16, 3, 10), CFrame.new(side * 92, 2, -360), cocoa, Enum.Material.WoodPlanks)
	for j = -1, 1 do make(lobbyDetails, "Lobby Topiary", Vector3.new(6, 9, 6), CFrame.new(side * 92 + j * 4, 8, -360), green, Enum.Material.LeafyGrass, Enum.PartType.Ball) end
	local sconce = make(lobbyDetails, "Arch Sconce", Vector3.new(3, 3, 2), CFrame.new(side * 25, 20, -447), gold, Enum.Material.Neon, Enum.PartType.Ball)
	local sconceLight = Instance.new("PointLight")
	sconceLight.Color, sconceLight.Brightness, sconceLight.Range, sconceLight.Parent = Color3.fromRGB(255, 188, 119), 1.3, 24, sconce
end

-- Add pitched shingles, ridge caps, chimney caps, warm porch lights, and flower boxes.
local homes = town:FindFirstChild("NPC Homes - loot locations")
if homes then
	for i, house in ipairs(homes:GetChildren()) do
		local volume = house:FindFirstChild("House Volume")
		if volume and volume:IsA("BasePart") then
			local x, z, w, d = volume.Position.X, volume.Position.Z, volume.Size.X, volume.Size.Z
			for side = -1, 1, 2 do
				make(details, "Home Roof Slope", Vector3.new(w / 1.7, 1.6, d + 5),
					CFrame.new(x + side * w / 4.2, 18.6, z) * CFrame.Angles(0, 0, -side * math.rad(24)),
					i % 2 == 0 and cocoa or roofDark, Enum.Material.RoofShingles)
			end
			make(details, "Roof Ridge", Vector3.new(3, 1.4, d + 7), CFrame.new(x, 22.3, z), Color3.fromRGB(53, 32, 34), Enum.Material.WoodPlanks)
			local chimney = house:FindFirstChild("Roof Chimney")
			if chimney then make(details, "Chimney Cap", Vector3.new(6.5, 1, 6.5), chimney.CFrame * CFrame.new(0, 4.5, 0), Color3.fromRGB(55, 39, 39), Enum.Material.Brick) end
			local lamp = make(details, "Porch Lantern", Vector3.new(1.5, 2.5, 1.5), CFrame.new(x + 6, 8, z - 17), gold, Enum.Material.Neon, Enum.PartType.Ball)
			local porchLight = Instance.new("PointLight")
			porchLight.Color, porchLight.Brightness, porchLight.Range, porchLight.Parent = Color3.fromRGB(255, 194, 128), 0.75, 16, lamp
			for side = -1, 1, 2 do
				make(details, "Window Flower Box", Vector3.new(7, 1.3, 2), CFrame.new(x + side * 9, 5.5, z - 15), cocoa, Enum.Material.WoodPlanks)
				for j = -1, 1 do
					make(details, "Flower Cluster", Vector3.new(1.5, 1.5, 1.5), CFrame.new(x + side * 9 + j * 2, 6.7, z - 16), j == 0 and gold or Color3.fromRGB(230, 126, 150), Enum.Material.Grass, Enum.PartType.Ball)
				end
			end
		end
	end
end

-- Finish the street lamps and planted edges with practical lights and leafy shrubs.
for z = -150, 150, 75 do
	for _, x in ipairs({ -52, 52 }) do
		local lantern = make(details, "Streetlamp Lantern", Vector3.new(3, 3, 3), CFrame.new(x, 15, z), cream, Enum.Material.Neon, Enum.PartType.Ball)
		local streetLight = Instance.new("PointLight")
		streetLight.Color, streetLight.Brightness, streetLight.Range, streetLight.Parent = Color3.fromRGB(255, 204, 151), 1.1, 25, lantern
		make(details, "Lamp Crown", Vector3.new(5, 1, 5), CFrame.new(x, 17, z), gold, Enum.Material.Metal)
		local planterX = x + (x > 0 and 12 or -12)
		make(details, "Raised Planter", Vector3.new(13, 2, 10), CFrame.new(planterX, 1, z), cocoa, Enum.Material.WoodPlanks)
		for j = -1, 1 do make(details, "Leafy Shrub", Vector3.new(5, 4, 5), CFrame.new(planterX + j * 3, 4, z), green, Enum.Material.LeafyGrass, Enum.PartType.Ball) end
	end
end

-- A continuous ground plane and tree line connect the enclosed town to a wider setting.
make(environment, "Outer Grassland", Vector3.new(1050, 4, 1250), CFrame.new(0, -6, -35), Color3.fromRGB(67, 112, 72), Enum.Material.Grass)
local hillSpots = { { -360, 28, -220, 150, 75, 100 }, { -300, 18, 100, 180, 55, 145 }, { -355, 23, 370, 175, 67, 110 }, { 345, 26, -245, 165, 72, 120 }, { 365, 20, 90, 190, 60, 150 }, { 330, 30, 390, 180, 85, 100 }, { -135, 16, -525, 260, 48, 100 }, { 150, 20, -560, 260, 58, 115 } }
for i, spot in ipairs(hillSpots) do
	local shade = (i % 3) * 8
	make(environment, "Distant Grass Hill", Vector3.new(spot[4], spot[5], spot[6]), CFrame.new(spot[1], spot[2], spot[3]), Color3.fromRGB(76 + shade, 122 + shade, 80), Enum.Material.Grass, Enum.PartType.Ball)
end
local treeSpots = { { -235, -210 }, { -275, -100 }, { -245, 45 }, { -270, 180 }, { -230, 295 }, { 235, -200 }, { 280, -95 }, { 245, 55 }, { 275, 185 }, { 230, 300 }, { -100, -495 }, { 85, -510 }, { -225, -430 }, { 230, -435 }, { -265, 430 }, { 270, 440 } }
for i, spot in ipairs(treeSpots) do
	local x, z = spot[1], spot[2]
	local scale = i % 3 == 0 and 1.25 or 1
	make(environment, "Tree Trunk", Vector3.new(7 * scale, 22 * scale, 7 * scale), CFrame.new(x, 7 * scale, z), Color3.fromRGB(80, 47, 37), Enum.Material.Wood)
	make(environment, "Canopy Lower", Vector3.new(23 * scale, 18 * scale, 23 * scale), CFrame.new(x, 20 * scale, z), Color3.fromRGB(56 + (i % 3) * 8, 112 + (i % 3) * 8, 69), Enum.Material.LeafyGrass, Enum.PartType.Ball)
	make(environment, "Canopy Upper", Vector3.new(17 * scale, 16 * scale, 17 * scale), CFrame.new(x, 28 * scale, z), Color3.fromRGB(81, 141, 78), Enum.Material.LeafyGrass, Enum.PartType.Ball)
end

print("CHOCO CHAOS Phase 1 map realism details applied")
