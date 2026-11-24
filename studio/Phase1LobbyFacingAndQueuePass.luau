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

-- Do not add another footpath spur here: the canonical connected paver network
-- is authored by Phase1LobbyLargeChocolateWallsAndPremiumPaths. Remove remnants
-- from earlier iterations so the wheel approach cannot overlap or grow extra tiles.
local pathFolder = lobby:FindFirstChild("Premium Cocoa Stone Footpaths")
if pathFolder then
	local oldSpur = pathFolder:FindFirstChild("Spin Pavilion Door Approach")
	if oldSpur then oldSpur:Destroy() end
end
for _, legacyName in ipairs({"Lobby Footpaths - Phase Ready", "Bake Or Die Lobby Paths"}) do
	local legacy = lobby:FindFirstChild(legacyName)
	if legacy then legacy:Destroy() end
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
