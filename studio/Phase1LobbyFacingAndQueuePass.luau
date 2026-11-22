-- Align the three lobby service builds toward the shared southern courtyard.
-- Also adds a short paved approach to the newly south-facing spin pavilion.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby not found")

local function faceSouth(modelName, rotateGeometry)
	local model = lobby:FindFirstChild(modelName)
	assert(model and model:IsA("Model"), "Missing lobby model: " .. modelName)
	local box, _ = model:GetBoundingBox()
	local center = box.Position
	if rotateGeometry and not model:GetAttribute("LobbyFacingCorrectionApplied") then
		local pivot = CFrame.new(center)
		local halfTurn = CFrame.Angles(0, math.pi, 0)
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CFrame = pivot * halfTurn * pivot:ToObjectSpace(part.CFrame)
			end
		end
	end
	model.WorldPivot = CFrame.lookAt(center, center + Vector3.new(0, 0, 1))
	model:SetAttribute("LobbyFacing", "South toward lobby courtyard")
	model:SetAttribute("LobbyFacingCorrectionApplied", true)
end

-- The bakery counter and Character Shop entrance already face the lobby.
-- The spin pavilion doorway was on its north wall, away from the central route.
faceSouth("Choco Bakery Kiosk", false)
faceSouth("Character Shop", false)
faceSouth("Daily Spin Pavilion", true)

local pathFolder = lobby:FindFirstChild("Premium Cocoa Stone Footpaths")
assert(pathFolder, "Premium cocoa path folder missing")
local oldSpur = pathFolder:FindFirstChild("Spin Pavilion Door Approach")
if oldSpur then oldSpur:Destroy() end
local spur = Instance.new("Folder")
spur.Name = "Spin Pavilion Door Approach"
spur.Parent = pathFolder

local stones = {
	Color3.fromRGB(204, 181, 148),
	Color3.fromRGB(187, 163, 131),
	Color3.fromRGB(217, 197, 167),
}
local function anchoredPart(name, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = spur
	return part
end

-- Join the east-west spin path to the south-facing doorway threshold.
for row, xOffset in ipairs({-4.05, 0, 4.05}) do
	for column, z in ipairs({-340, -344.1, -348.2, -352.3}) do
		anchoredPart(
			"Spin Pavilion Entry Cobble",
			Vector3.new(3.9, 0.66, 3.9),
			Vector3.new(977 + xOffset, 1.33, z),
			stones[(row + column - 2) % #stones + 1],
			Enum.Material.Cobblestone
		)
	end
end
for _, xOffset in ipairs({-8.5, 8.5}) do
	anchoredPart("Spin Entry Cocoa Stone Edge", Vector3.new(1.1, 0.8, 15), Vector3.new(977 + xOffset, 1.12, -346), Color3.fromRGB(82, 53, 40), Enum.Material.Slate)
	anchoredPart("Spin Entry Brass Inlay", Vector3.new(0.24, 0.86, 15), Vector3.new(977 + (xOffset < 0 and -7.77 or 7.77), 1.12, -346), Color3.fromRGB(190, 145, 72), Enum.Material.Metal)
end

-- The queue service connects both touch surfaces, so touching either the outer
-- join plate or the square pad itself queues the player; the source is updated
-- separately in ServerScriptService.ChocoChaosLobbyQueueService.
local padFolder = lobby:FindFirstChild("Square Game Pads - Touch Queues")
assert(padFolder, "Queue pad folder missing")
local padCount = 0
for _, model in ipairs(padFolder:GetChildren()) do
	if model:IsA("Model") then
		local index = tonumber(model.Name:match("(%d+)$"))
		local floor = model:FindFirstChild("Square Pad Floor")
		local join = index and model:FindFirstChild("Touch to Join " .. tostring(index))
		assert(floor and join, "Queue pad is missing a touch surface: " .. model.Name)
		floor.CanTouch, join.CanTouch = true, true
		model:SetAttribute("QueueCapacity", 4)
		padCount += 1
	end
end
assert(padCount == 4, "Expected exactly four lobby queue pads")

return "Bakery, Character Shop, and Daily Spin now face south toward the lobby courtyard; the spin doorway is connected to the paver path; all four pads expose touchable floor and join plate surfaces."
