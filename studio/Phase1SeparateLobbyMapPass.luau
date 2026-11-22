-- Separate the lobby visually and physically from the town/map footprint.
-- Safe to rerun: the applied X offset is stored on the lobby folder.
-- The lobby retains its own Lobby Island and Lobby Floor baseplate.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")

local lobby = root:FindFirstChild("Lobby")
local lobbyBounds = root:FindFirstChild("Lobby Invisible Boundaries")
assert(lobby and lobbyBounds, "Lobby or Lobby Invisible Boundaries is missing")

local targetX = 900
local previousX = lobby:GetAttribute("SeparatedFromTownByXOffset") or 0
local offset = targetX - previousX
if offset == 0 then
	return "Lobby is already separated at X=" .. targetX
end

local movedParts = 0
for _, container in ipairs({lobby, lobbyBounds}) do
	for _, item in ipairs(container:GetDescendants()) do
		if item:IsA("BasePart") then
			item.CFrame = item.CFrame + Vector3.new(offset, 0, 0)
			movedParts += 1
		end
	end
end

lobby:SetAttribute("SeparatedFromTownByXOffset", targetX)
return string.format("Moved %d lobby and boundary parts. Lobby baseplate is centered at X=%d; town remains at X=0.", movedParts, targetX)
