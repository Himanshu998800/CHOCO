-- Four touch-to-join lobby queues. Players can step on either the square pad or
-- its outer join plate. The invisible walls activate on the first join. Players
-- can leave with the in-queue ProximityPrompt. Match teleporting is not wired.
local Players = game:GetService("Players")
local root = workspace:WaitForChild("ChocoChaos_Phase1")
local lobby = root:WaitForChild("Lobby")
local padFolder = lobby:WaitForChild("Square Game Pads - Touch Queues")

local CAPACITY = 4
local OFFSET = {
	Vector3.new(-7, 0, -7),
	Vector3.new(7, 0, -7),
	Vector3.new(-7, 0, 7),
	Vector3.new(7, 0, 7),
}
local queues = {}
local queueByPlayer = {}

local function getCharacterRoot(player)
	local character = player.Character
	if not character then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end

local function update(queue)
	local count = #queue.players
	queue.model:SetAttribute("QueueCount", count)
	queue.model:SetAttribute("QueueActive", count > 0)
	for _, wall in ipairs(queue.walls:GetChildren()) do
		if wall:IsA("BasePart") then wall.CanCollide = count > 0 end
	end
	queue.label.Text = count == CAPACITY
		and string.format("GAME %d  •  FULL", queue.index)
		or string.format("GAME %d  •  %d/%d  •  WAITING", queue.index, count, CAPACITY)
end

local function removePlayer(player, teleportOut)
	local queue = queueByPlayer[player]
	if not queue then return end
	queueByPlayer[player] = nil
	for i, queuedPlayer in ipairs(queue.players) do
		if queuedPlayer == player then
			table.remove(queue.players, i)
			break
		end
	end
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	update(queue)
	if teleportOut then
		local character = player.Character
		if character then
			character:PivotTo(CFrame.new(queue.join.Position + Vector3.new(12, 3, 0)))
		end
	end
end

local function addPlayer(queue, player)
	if queueByPlayer[player] then return end
	if #queue.players >= CAPACITY then return end
	local character = player.Character
	local humanoidRoot = getCharacterRoot(player)
	if not character or not humanoidRoot then return end
	table.insert(queue.players, player)
	queueByPlayer[player] = queue
	player:SetAttribute("ChocoChaosLobbyQueue", queue.index)
	update(queue)
	local slot = OFFSET[#queue.players]
	character:PivotTo(CFrame.new(queue.floor.Position + Vector3.new(slot.X, 3.5, slot.Z)))
end

for _, model in ipairs(padFolder:GetChildren()) do
	if model:IsA("Model") then
		local index = tonumber(model.Name:match("(%d+)$"))
		local join = model:FindFirstChild("Touch to Join " .. tostring(index))
		local walls = model:FindFirstChild("Invisible Queue Walls")
		local floor = model:FindFirstChild("Square Pad Floor")
		local sign = model:FindFirstChild("Queue Status Sign")
		local prompt = sign and sign:FindFirstChildOfClass("ProximityPrompt")
		local gui = sign and sign:FindFirstChild("Queue Status")
		local label = gui and gui:FindFirstChild("Status")
		assert(index and join and walls and floor and prompt and label, "Incomplete square queue: " .. model.Name)
		local queue = {index = index, model = model, join = join, walls = walls, floor = floor, players = {}, label = label}
		queues[index] = queue
		model:SetAttribute("QueueCapacity", CAPACITY)
		join.CanTouch = true
		floor.CanTouch = true
		update(queue)
		local function onQueueTouched(hit)
			local character = hit:FindFirstAncestorOfClass("Model")
			local player = character and Players:GetPlayerFromCharacter(character)
			if player then addPlayer(queue, player) end
		end
		join.Touched:Connect(onQueueTouched)
		floor.Touched:Connect(onQueueTouched)
		prompt.Triggered:Connect(function(player)
			if queueByPlayer[player] == queue then removePlayer(player, true) end
		end)
	end
end

Players.PlayerRemoving:Connect(function(player)
	removePlayer(player, false)
end)

local function restoreQueuedPlayer(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(.25)
		local queue = queueByPlayer[player]
		if not queue or not character.Parent then return end
		local slotIndex = table.find(queue.players, player)
		local slot = slotIndex and OFFSET[slotIndex]
		if slot then
			character:PivotTo(CFrame.new(queue.floor.Position + Vector3.new(slot.X, 3.5, slot.Z)))
		end
	end)
end

Players.PlayerAdded:Connect(restoreQueuedPlayer)

-- Studio solo sessions and players already connected before this script starts.
for _, player in ipairs(Players:GetPlayers()) do
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	restoreQueuedPlayer(player)
end
