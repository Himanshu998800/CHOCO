-- Four touch-to-join lobby queues with a 20-second countdown.
-- Pad 1 = Solo, Pad 2 = Duo, Pad 3 = Trio, Pad 4 = Squad.
-- Teleporting is intentionally not wired until the matchmaking phase.
local Players = game:GetService("Players")

local root = workspace:WaitForChild("ChocoChaos_Phase1")
local lobby = root:WaitForChild("Lobby")
local padFolder = lobby:WaitForChild("Square Game Pads - Touch Queues")

local COUNTDOWN_SECONDS = 20
local MODES = {
	[1] = {name = "SOLO", capacity = 1},
	[2] = {name = "DUO", capacity = 2},
	[3] = {name = "TRIO", capacity = 3},
	[4] = {name = "SQUAD", capacity = 4},
}
local OFFSETS = {
	Vector3.new(-7, 0, -7),
	Vector3.new(7, 0, -7),
	Vector3.new(-7, 0, 7),
	Vector3.new(7, 0, 7),
}
local queues = {}
local queueByPlayer = {}

local function makeText(parent, name, size, position, text, fontSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(255, 235, 198)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = false
	label.TextSize = fontSize
	label.TextWrapped = true
	label.Parent = parent
	return label
end

local function createFloatingDisplay(floor, mode)
	local gui = floor:FindFirstChild("Queue Pad Floating Display")
	if gui and gui:IsA("BillboardGui") then
		gui:Destroy()
	end
	gui = Instance.new("BillboardGui")
	gui.Name = "Queue Pad Floating Display"
	gui.Adornee = floor
	gui.Size = UDim2.fromOffset(280, 92)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 180
	gui.LightInfluence = 0
	gui.Parent = floor

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(53, 31, 29)
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(231, 183, 105)
	stroke.Thickness = 2
	stroke.Parent = card

	local title = makeText(card, "Mode", UDim2.new(1, -18, 0, 34), UDim2.fromOffset(9, 7), mode.name .. " MODE", 23)
	title.TextColor3 = Color3.fromRGB(255, 205, 119)
	local status = makeText(card, "Status", UDim2.new(1, -18, 0, 36), UDim2.fromOffset(9, 43), "TOUCH TO JOIN", 16)
	return title, status
end

local function update(queue)
	local count = #queue.players
	local remaining = queue.deadline and math.max(0, math.ceil(queue.deadline - os.clock())) or nil
	queue.model:SetAttribute("QueueCount", count)
	queue.model:SetAttribute("QueueActive", count > 0)
	queue.model:SetAttribute("QueueReady", queue.ready == true)
	for _, wall in ipairs(queue.walls:GetChildren()) do
		if wall:IsA("BasePart") then
			wall.CanCollide = count > 0
		end
	end

	local status
	if queue.ready then
		status = "READY • MATCHMAKING IN NEXT PHASE"
	elseif count == 0 then
		status = "TOUCH TO JOIN • 20s"
	elseif remaining then
		status = string.format("%d/%d PLAYERS • %02ds", count, queue.mode.capacity, remaining)
	else
		status = string.format("%d/%d PLAYERS", count, queue.mode.capacity)
	end

	queue.floatingStatus.Text = status
	queue.floatingTitle.Text = queue.mode.name .. " MODE"
	if queue.signLabel then
		queue.signLabel.Text = string.format("%s  •  %s", queue.mode.name, status)
	end
end

local function stopCountdown(queue)
	queue.countdownToken += 1
	queue.deadline = nil
	queue.ready = false
end

local function startCountdown(queue)
	queue.countdownToken += 1
	local token = queue.countdownToken
	queue.deadline = os.clock() + COUNTDOWN_SECONDS
	queue.ready = false
	task.spawn(function()
		while queue.countdownToken == token and #queue.players > 0 and not queue.ready do
			if os.clock() >= queue.deadline then
				queue.deadline = nil
				queue.ready = true
				update(queue)
				return
			end
			update(queue)
			task.wait(0.2)
		end
	end)
end

local function removePlayer(player, teleportOut)
	local queue = queueByPlayer[player]
	if not queue then
		return
	end
	queueByPlayer[player] = nil
	for i, queuedPlayer in ipairs(queue.players) do
		if queuedPlayer == player then
			table.remove(queue.players, i)
			break
		end
	end
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	if #queue.players == 0 then
		stopCountdown(queue)
	end
	update(queue)
	if teleportOut then
		local character = player.Character
		if character then
			character:PivotTo(CFrame.new(queue.join.Position + Vector3.new(12, 3, 0)))
		end
	end
end

local function addPlayer(queue, player)
	if queueByPlayer[player] or queue.ready then
		return
	end
	if #queue.players >= queue.mode.capacity then
		return
	end
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoidRoot then
		return
	end

	local wasEmpty = #queue.players == 0
	table.insert(queue.players, player)
	queueByPlayer[player] = queue
	player:SetAttribute("ChocoChaosLobbyQueue", queue.index)
	update(queue)
	local slot = OFFSETS[#queue.players]
	character:PivotTo(CFrame.new(queue.floor.Position + Vector3.new(slot.X, 3.5, slot.Z)))
	if wasEmpty then
		startCountdown(queue)
	end
end

for _, model in ipairs(padFolder:GetChildren()) do
	if model:IsA("Model") then
		local index = tonumber(model.Name:match("(%d+)$"))
		local mode = index and MODES[index]
		if mode then
			local join = model:FindFirstChild("Touch to Join " .. tostring(index))
			local walls = model:FindFirstChild("Invisible Queue Walls")
			local floor = model:FindFirstChild("Square Pad Floor")
			local sign = model:FindFirstChild("Queue Status Sign")
			local prompt = sign and sign:FindFirstChildOfClass("ProximityPrompt")
			local signGui = sign and sign:FindFirstChild("Queue Status")
			local signLabel = signGui and signGui:FindFirstChild("Status")
			assert(join and walls and floor, "Incomplete square queue: " .. model.Name)

			if not prompt and sign then
				prompt = Instance.new("ProximityPrompt")
				prompt.Name = "Leave Queue"
				prompt.ActionText = "Leave Queue"
				prompt.ObjectText = mode.name .. " Queue"
				prompt.HoldDuration = 0
				prompt.MaxActivationDistance = 10
				prompt.RequiresLineOfSight = false
				prompt.Parent = sign
			end

			local title, status = createFloatingDisplay(floor, mode)
			local queue = {
				index = index,
				mode = mode,
				model = model,
				join = join,
				walls = walls,
				floor = floor,
				players = {},
				signLabel = signLabel,
				floatingTitle = title,
				floatingStatus = status,
				countdownToken = 0,
				deadline = nil,
				ready = false,
			}
			queues[index] = queue
			model:SetAttribute("QueueMode", mode.name)
			model:SetAttribute("QueueCapacity", mode.capacity)
			join.CanTouch = true
			floor.CanTouch = true
			update(queue)

			local function onQueueTouched(hit)
				local character = hit:FindFirstAncestorOfClass("Model")
				local player = character and Players:GetPlayerFromCharacter(character)
				if player then
					addPlayer(queue, player)
				end
			end
			join.Touched:Connect(onQueueTouched)
			floor.Touched:Connect(onQueueTouched)
			if prompt then
				prompt.Triggered:Connect(function(player)
					if queueByPlayer[player] == queue then
						removePlayer(player, true)
					end
				end)
			end
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	removePlayer(player, false)
end)

local function restoreQueuedPlayer(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.25)
		local queue = queueByPlayer[player]
		if not queue or not character.Parent then
			return
		end
		local slotIndex = table.find(queue.players, player)
		local slot = slotIndex and OFFSETS[slotIndex]
		if slot then
			character:PivotTo(CFrame.new(queue.floor.Position + Vector3.new(slot.X, 3.5, slot.Z)))
		end
	end)
end

Players.PlayerAdded:Connect(restoreQueuedPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	restoreQueuedPlayer(player)
end
