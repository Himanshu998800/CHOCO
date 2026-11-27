-- CHOCO CHAOS — server-authoritative Vacuum Bag capture and release system.
-- Captures only configured, living, ordinary zombie templates. Bosses and immune
-- creatures are excluded. The bag stores roster/template IDs, never Instances.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.CarryConfig)
local MatchState = require(script.Parent.MatchStateService)
local CarryInventory = require(script.Parent.CarryInventoryService)
local ZombieService = require(script.Parent.ZombieService)

local Service = {}
local captures = {}
local captureCooldowns = {}
local releaseCooldowns = {}
local captureRequestTimes = {}
local releaseRequestTimes = {}
local resultRemote
local changedRemote
local zombieFolder

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X) and finiteNumber(value.Y) and finiteNumber(value.Z)
end

local function active(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function livingRoot(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil
	end
	if not finiteVector3(root.Position) then return nil, nil end
	return character, root
end

local function listFor(player)
	local list = captures[player.UserId]
	if not list then
		list = {}
		captures[player.UserId] = list
	end
	return list
end

local function snapshot(player)
	local list = listFor(player)
	local slots = {}
	for index = 1, Config.VacuumBagCapacity do
		local entry = list[index]
		slots[index] = entry and {
			TemplateName = entry.TemplateName,
			DisplayName = entry.DisplayName,
			RosterId = entry.RosterId,
		} or false
	end
	return {
		Owned = CarryInventory.HasVacuumBag(player, false),
		Capacity = Config.VacuumBagCapacity,
		Count = #list,
		Slots = slots,
	}
end

local function publish(player)
	local state = snapshot(player)
	player:SetAttribute("ChocoVacuumCaptureCount", state.Count)
	if changedRemote then changedRemote:FireClient(player, state) end
end

local function sendResult(player, success, message)
	if resultRemote then resultRemote:FireClient(player, "Vacuum", success, message) end
end

local function rootOf(model)
	local root = model and (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart"))
	return root and root:IsA("BasePart") and finiteVector3(root.Position) and root or nil
end

local function hasLineOfSight(character, origin, targetModel, targetPosition)
	if not finiteVector3(origin) or not finiteVector3(targetPosition) then return false end
	local direction = targetPosition - origin
	if not finiteVector3(direction) then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = true
	local result = Workspace:Raycast(origin, targetPosition - origin, params)
	return not result or result.Instance:IsDescendantOf(targetModel)
end

local function findNearestCaptureTarget(player)
	local character, root = livingRoot(player)
	local head = character and (character:FindFirstChild("Head") or root)
	if not character or not root or not head or not head:IsA("BasePart") or not finiteVector3(head.Position) or not zombieFolder then return nil end
	if not finiteNumber(Config.VacuumRange) or Config.VacuumRange <= 0 then return nil end
	local best, bestDistance
	for _, zombie in ipairs(zombieFolder:GetChildren()) do
		if ZombieService.CanVacuumCapture(zombie) then
			local targetRoot = rootOf(zombie)
			if targetRoot then
				local offset = targetRoot.Position - root.Position
				local distance = offset.Magnitude
				if finiteVector3(offset) and finiteNumber(distance) and distance <= Config.VacuumRange and (not bestDistance or distance < bestDistance)
					and hasLineOfSight(character, head.Position, zombie, targetRoot.Position) then
					best, bestDistance = zombie, distance
				end
			end
		end
	end
	return best
end

function Service.GetState(player)
	if not active(player) then return nil, "You are not in an active match" end
	return snapshot(player)
end

function Service.CaptureNearest(player)
	if not active(player) then return false, "You are not in an active match" end
	if not CarryInventory.HasVacuumBag(player, true) then return false, "Equip the Vacuum Bag first" end
	local now = os.clock()
	local lastRequest = captureRequestTimes[player.UserId]
	if lastRequest and now - lastRequest < 0.5 then return false, "Please wait before trying the Vacuum Bag again" end
	captureRequestTimes[player.UserId] = now
	local lastCapture = captureCooldowns[player.UserId]
	if lastCapture and now - lastCapture < Config.VacuumCooldownSeconds then
		return false, "Vacuum is recharging"
	end
	local list = listFor(player)
	if #list >= Config.VacuumBagCapacity then return false, "Vacuum Bag is full (15/15)" end
	local target = findNearestCaptureTarget(player)
	if not target then return false, "No eligible zombie in range and clear view" end

	captureCooldowns[player.UserId] = now
	local ok, templateName, displayName, rosterId = ZombieService.CaptureZombie(target)
	if not ok then return false, templateName or "That zombie can no longer be captured" end
	table.insert(list, {
		TemplateName = templateName,
		DisplayName = displayName,
		RosterId = rosterId,
	})
	publish(player)
	return true, string.format("Captured %s  •  %d/%d", displayName, #list, Config.VacuumBagCapacity)
end

local function safeReleasePosition(player)
	local character, root = livingRoot(player)
	if not character or not root then return nil, "Your living character is unavailable" end
	if not finiteNumber(Config.VacuumReleaseDistance) or Config.VacuumReleaseDistance <= 0 then
		return nil, "Vacuum release distance is unavailable"
	end
	local lookVector = root.CFrame.LookVector
	if not finiteVector3(lookVector) then return nil, "Your character position is unavailable" end
	local desired = root.Position + lookVector * Config.VacuumReleaseDistance
	if not finiteVector3(desired) then return nil, "Release position is unavailable" end
	local zombies = zombieFolder
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {character, zombies}
	rayParams.IgnoreWater = true
	local hit = Workspace:Raycast(desired + Vector3.new(0, 12, 0), Vector3.new(0, -48, 0), rayParams)
	if not hit or hit.Normal.Y < 0.55 then return nil, "There is no clear ground ahead to release it" end

	if not finiteVector3(hit.Position) then return nil, "Ground position is unavailable" end
	local spawnPosition = hit.Position + Vector3.new(0, 3, 0)
	if not finiteVector3(spawnPosition) then return nil, "Release position is unavailable" end
	local world = Workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = world and world:FindFirstChild("Town")
	local ground = town and town:FindFirstChild("Town Ground")
	if not ground or not ground:IsA("BasePart") then
		return nil, "Town release bounds are unavailable"
	end
	local localPosition = ground.CFrame:PointToObjectSpace(spawnPosition)
	if math.abs(localPosition.X) > ground.Size.X * 0.5 - 8
		or math.abs(localPosition.Z) > ground.Size.Z * 0.5 - 8 then
		return nil, "Release point is outside the town boundary"
	end
	for _, other in ipairs(MatchState.GetParticipants()) do
		if other ~= player then
			local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			if otherRoot then
				if not otherRoot:IsA("BasePart") or not finiteVector3(otherRoot.Position) then return nil, "Teammate position is unavailable" end
				local teammateDistance = (otherRoot.Position - spawnPosition).Magnitude
				if not finiteNumber(teammateDistance) then return nil, "Teammate position is unavailable" end
				if teammateDistance < 8 then return nil, "Move away from your teammates before releasing" end
			end
		end
	end

	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = {character, zombies, hit.Instance}
	local obstructing = Workspace:GetPartBoundsInBox(
		CFrame.new(spawnPosition + Vector3.new(0, 3.4, 0)),
		Vector3.new(5, 6.5, 5),
		overlap
	)
	for _, item in ipairs(obstructing) do
		if item:IsA("BasePart") and item.CanCollide and item.Transparency < 1 then
			return nil, "The release spot is blocked"
		end
	end
	return spawnPosition
end

function Service.ReleaseCaptured(player, slotIndex)
	if not active(player) then return false, "You are not in an active match" end
	if not CarryInventory.HasVacuumBag(player, false) then return false, "Vacuum Bag is not in your inventory" end
	slotIndex = tonumber(slotIndex)
	if not finiteNumber(slotIndex) or slotIndex ~= math.floor(slotIndex) or slotIndex < 1 or slotIndex > Config.VacuumBagCapacity then
		return false, "Select a valid Vacuum Bag slot"
	end
	local now = os.clock()
	local lastRequest = releaseRequestTimes[player.UserId]
	if lastRequest and now - lastRequest < 0.5 then return false, "Please wait before releasing another creature" end
	releaseRequestTimes[player.UserId] = now
	local lastRelease = releaseCooldowns[player.UserId]
	if lastRelease and now - lastRelease < Config.VacuumReleaseCooldownSeconds then
		return false, "Vacuum release is recharging"
	end
	local list = listFor(player)
	local captured = list[slotIndex]
	if not captured then return false, "That Vacuum Bag slot is empty" end
	local spawnPosition, reason = safeReleasePosition(player)
	if not spawnPosition then return false, reason end

	-- Do not remove the stored roster ID unless the server successfully recreates the rig.
	local released = ZombieService.SpawnCapturedZombie(captured.TemplateName, spawnPosition)
	if not released then return false, "That creature cannot be released right now; it remains safely stored" end
	table.remove(list, slotIndex)
	releaseCooldowns[player.UserId] = now
	publish(player)
	return true, "Released " .. captured.DisplayName
end

function Service.Init()
	local root = Workspace:WaitForChild("ChocoChaos_Phase1")
	local town = root:WaitForChild("Town")
	zombieFolder = town:WaitForChild("Active Zombies")
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	resultRemote = remotes:FindFirstChild("CarryEquipmentResult")
	if resultRemote and not resultRemote:IsA("RemoteEvent") then resultRemote:Destroy(); resultRemote = nil end
	if not resultRemote then resultRemote = Instance.new("RemoteEvent") end
	resultRemote.Name, resultRemote.Parent = "CarryEquipmentResult", remotes
	changedRemote = remotes:FindFirstChild("VacuumBagChanged")
	if changedRemote and not changedRemote:IsA("RemoteEvent") then changedRemote:Destroy(); changedRemote = nil end
	if not changedRemote then changedRemote = Instance.new("RemoteEvent") end
	changedRemote.Name, changedRemote.Parent = "VacuumBagChanged", remotes
	bind("GetVacuumBagState", Service.GetState)
	bind("ReleaseVacuumCaptured", Service.ReleaseCaptured)

	local captureRemote = remotes:FindFirstChild("VacuumCapture")
	if captureRemote and not captureRemote:IsA("RemoteEvent") then captureRemote:Destroy(); captureRemote = nil end
	if not captureRemote then captureRemote = Instance.new("RemoteEvent") end
	captureRemote.Name, captureRemote.Parent = "VacuumCapture", remotes
	captureRemote.OnServerEvent:Connect(function(player)
		local ok, message = Service.CaptureNearest(player)
		sendResult(player, ok, message)
	end)

	MatchState.PlayerJoined:Connect(function(player) listFor(player); publish(player) end)
	MatchState.MatchEnded:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			player:SetAttribute("ChocoVacuumCaptureCount", 0)
		end
		-- Captured creatures and cooldowns are match-scoped, not Player-instance
		-- scoped. Keep them through the five-minute same-server rejoin window.
		table.clear(captures)
		table.clear(captureCooldowns)
		table.clear(releaseCooldowns)
		table.clear(captureRequestTimes)
		table.clear(releaseRequestTimes)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		if active(player) then listFor(player); publish(player) end
	end
	print("[ChocoChaos] Vacuum Bag capture/release service initialized.")
end

return Service
