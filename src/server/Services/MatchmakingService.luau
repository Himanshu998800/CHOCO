-- CHOCO CHAOS — server-authoritative lobby queue pads.
-- Four modes: Solo, Duo, Trio and Squad. Queueing works before PlaceIds are configured;
-- only the final cross-place teleport remains disabled until MatchPlaceId is set.
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Rejoin = require(script.Parent.RejoinService)
local Service = {}
local queues, queueByPlayer, launchingQueue = {}, {}, {}
local boundPlayers = {}
local startCountdown

local remoteFolder = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local function getRemote(name, className)
	local remote = remoteFolder:FindFirstChild(name)
	if remote and not remote:IsA(className) then
		remote:Destroy()
		remote = nil
	end
	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = remoteFolder
	end
	return remote
end
local stateRemote = getRemote("QueueStateChanged", "RemoteEvent")
local leaveQueueRemote = getRemote("LeaveQueue", "RemoteEvent")
local chooseDifficulty = getRemote("ChooseQueueDifficulty", "RemoteFunction")

local SLOT_OFFSETS = {
	Vector3.new(-7, 0, -7), Vector3.new(7, 0, -7),
	Vector3.new(-7, 0, 7), Vector3.new(7, 0, 7),
}

local function send(player, payload)
	if player and player.Parent == Players then
		stateRemote:FireClient(player, payload)
	end
end

local function queuePayload(queue, queued)
	local names = {}
	for _, player in ipairs(queue.players) do
		table.insert(names, player.DisplayName)
	end
	return {
		Index = queue.index,
		Count = #queue.players,
		Capacity = queue.mode.Capacity,
		Mode = queue.mode.Name,
		HostUserId = queue.host and queue.host.UserId or nil,
		HostName = queue.host and queue.host.DisplayName or nil,
		Difficulty = queue.difficulty,
		Countdown = queue.deadline and math.max(0, math.ceil(queue.deadline - os.clock())) or nil,
		Launching = queue.launching == true,
		Error = queue.error,
		Players = names,
		Queued = queued == true,
	}
end

local function sendError(player, index, mode, message, queue)
	if queue then
		local payload = queuePayload(queue, queueByPlayer[player] == queue)
		payload.Error = message
		send(player, payload)
	else
		send(player, {
			Index = index,
			Count = 0,
			Capacity = mode and mode.Capacity or 4,
			Mode = mode and mode.Name or "MATCH",
			Error = message,
			Queued = false,
			Players = {},
		})
	end
end

local function publish(queue)
	if not queue.model or not queue.model.Parent then return end
	local payload = queuePayload(queue, true)
	queue.model:SetAttribute("QueueCount", payload.Count)
	queue.model:SetAttribute("QueueCapacity", payload.Capacity)
	queue.model:SetAttribute("QueueMode", payload.Mode)
	queue.model:SetAttribute("QueueHostUserId", payload.HostUserId or 0)
	queue.model:SetAttribute("QueueDifficulty", payload.Difficulty or "")
	queue.model:SetAttribute("QueuePlayers", table.concat(payload.Players, " | "))

	for _, player in ipairs(queue.players) do
		local playerPayload = table.clone(payload)
		playerPayload.Queued = true
		send(player, playerPayload)
	end

	if queue.title then
		queue.title.Text = string.upper(queue.mode.Name) .. " MODE"
	end
	if queue.status then
		if queue.error then
			queue.status.Text = queue.error
		elseif queue.launching then
			queue.status.Text = "DEPLOYING " .. string.upper(queue.mode.Name) .. "..."
		elseif payload.Count == 0 then
			queue.status.Text = "TOUCH TO JOIN • " .. string.upper(queue.mode.Name) .. " • " .. queue.mode.Capacity .. " MAX"
		elseif not queue.difficulty then
			queue.status.Text = string.format("%d/%d • HOST: CHOOSE DIFFICULTY", payload.Count, payload.Capacity)
		else
			queue.status.Text = string.format("%d/%d • %s • %ss", payload.Count, payload.Capacity, queue.difficulty, payload.Countdown or 0)
		end
	end
end

local function setWalls(queue, active)
	for _, wall in ipairs(queue.walls:GetChildren()) do
		if wall:IsA("BasePart") then
			wall.CanCollide = active
		end
	end
end

local function updateHost(queue)
	queue.host = queue.players[1]
end

local function moveToSlot(queue, player)
	local index = table.find(queue.players, player)
	local offset = index and SLOT_OFFSETS[index]
	local character = player.Character
	if not offset or not character then return end

	local position = queue.floor.CFrame:PointToWorldSpace(offset + Vector3.new(0, 3.5, 0))
	local facing = queue.floor.CFrame.LookVector
	character:PivotTo(CFrame.lookAt(position, position + facing))
end

local function makeBillboard(floor, mode)
	local existing = floor:FindFirstChild("Queue Pad Floating Display")
	if existing then existing:Destroy() end

	local gui = Instance.new("BillboardGui")
	gui.Name = "Queue Pad Floating Display"
	gui.Adornee = floor
	gui.Size = UDim2.fromOffset(300, 92)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 190
	gui.Parent = floor

	local card = Instance.new("Frame")
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(53, 31, 29)
	card.BackgroundTransparency = 0.06
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(231, 183, 105)
	stroke.Thickness = 2
	stroke.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Position = UDim2.fromOffset(8, 5)
	title.Size = UDim2.new(1, -16, 0, 32)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.fromRGB(255, 205, 119)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.Text = string.upper(mode.Name) .. " MODE"
	title.Parent = card

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.Position = UDim2.fromOffset(8, 42)
	status.Size = UDim2.new(1, -16, 0, 42)
	status.BackgroundTransparency = 1
	status.TextColor3 = Color3.fromRGB(255, 235, 198)
	status.Font = Enum.Font.GothamBold
	status.TextSize = 15
	status.TextWrapped = true
	status.Text = "TOUCH TO JOIN • " .. string.upper(mode.Name) .. " • " .. mode.Capacity .. " MAX"
	status.Parent = card
	return title, status
end

local function launch(queue)
	if queue.launching or #queue.players == 0 or not queue.difficulty then return end
	if not Config.Matchmaking or type(Config.Matchmaking.MatchPlaceId) ~= "number" or Config.Matchmaking.MatchPlaceId <= 0 then
		queue.error = "MATCH PLACE ID NOT SET • QUEUE IS READY"
		publish(queue)
		return
	end

	queue.launching = true
	queue.error = nil
	publish(queue)
	local players = table.clone(queue.players)
	local matchId = HttpService:GenerateGUID(false)
	local reserveOk, accessCode, privateServerId = pcall(function()
		return TeleportService:ReserveServerAsync(Config.Matchmaking.MatchPlaceId)
	end)
	if not reserveOk then
		queue.launching = false
		queue.error = "COULD NOT RESERVE MATCH SERVER"
		warn("[ChocoChaos] ReserveServerAsync failed:", accessCode)
		publish(queue)
		startCountdown(queue)
		return
	end

	local sessionCreated = Rejoin.CreateSession(
		matchId,
		accessCode,
		privateServerId,
		Config.Matchmaking.MatchPlaceId,
		queue.difficulty,
		queue.mode.Name,
		players
	)
	if not sessionCreated then
		queue.launching = false
		queue.error = "COULD NOT REGISTER REJOIN SESSION"
		publish(queue)
		startCountdown(queue)
		return
	end

	local options = Instance.new("TeleportOptions")
	options.ReservedServerAccessCode = accessCode
	options:SetTeleportData({
		Schema = "CHOCO_MATCH_V1",
		MatchId = matchId,
		Difficulty = queue.difficulty,
		QueueIndex = queue.index,
		ExpectedPartySize = #players,
		Mode = queue.mode.Name,
	})
	for _, player in ipairs(players) do
		launchingQueue[player] = queue
	end

	local ok, result = pcall(function()
		return TeleportService:TeleportAsync(Config.Matchmaking.MatchPlaceId, players, options)
	end)
	if not ok then
		Rejoin.CloseSession(matchId)
		for _, player in ipairs(players) do launchingQueue[player] = nil end
		queue.launching = false
		queue.error = "DEPLOY FAILED • RETRYING"
		warn("[ChocoChaos] Match teleport failed:", result)
		publish(queue)
		startCountdown(queue)
		return
	end

	for _, player in ipairs(players) do
		queueByPlayer[player] = nil
		player:SetAttribute("ChocoChaosLobbyQueue", nil)
	end
	queue.players = {}
	queue.host = nil
	queue.deadline = nil
	queue.difficulty = nil
	queue.launching = false
	queue.token += 1
	setWalls(queue, false)
	publish(queue)
end

startCountdown = function(queue)
	if queue.launching or #queue.players == 0 or not queue.difficulty then return end
	queue.token += 1
	local token = queue.token
	queue.deadline = os.clock() + (Config.Matchmaking.CountdownSeconds or 20)
	task.spawn(function()
		while queue.token == token and #queue.players > 0 do
			publish(queue)
			if os.clock() >= queue.deadline then
				launch(queue)
				return
			end
			task.wait(1)
		end
	end)
end

local function addPlayer(queue, player)
	local existingQueue = queueByPlayer[player]
	if existingQueue then
		if existingQueue == queue then
			send(player, queuePayload(queue, true))
		else
			sendError(player, queue.index, queue.mode, "ALREADY IN ANOTHER QUEUE", existingQueue)
		end
		return
	end
	if queue.launching then
		sendError(player, queue.index, queue.mode, "MATCH IS DEPLOYING")
		return
	end
	if #queue.players >= queue.mode.Capacity then
		sendError(player, queue.index, queue.mode, "QUEUE FULL")
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") then
		sendError(player, queue.index, queue.mode, "CHARACTER NOT READY")
		return
	end

	local first = #queue.players == 0
	table.insert(queue.players, player)
	queueByPlayer[player] = queue
	player:SetAttribute("ChocoChaosLobbyQueue", queue.index)
	if first or not queue.host then
		queue.host = player
	end
	queue.error = nil
	setWalls(queue, true)
	moveToSlot(queue, player)

	if queue.difficulty and (not queue.deadline or os.clock() >= queue.deadline) then
		startCountdown(queue)
	else
		publish(queue)
	end
end

local function removePlayer(player, moveOut, force)
	local queue = queueByPlayer[player]
	if not queue then return end
	if queue.launching and not force then
		sendError(player, queue.index, queue.mode, "MATCH IS DEPLOYING", queue)
		return
	end

	local wasHost = queue.host == player
	queueByPlayer[player] = nil
	for index, member in ipairs(queue.players) do
		if member == player then
			table.remove(queue.players, index)
			break
		end
	end
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	updateHost(queue)

	if #queue.players == 0 then
		queue.token += 1
		queue.deadline = nil
		queue.difficulty = nil
		queue.error = nil
		queue.launching = false
		setWalls(queue, false)
	elseif wasHost then
		queue.token += 1
		queue.deadline = nil
		queue.difficulty = nil
		queue.error = nil
	end

	for _, member in ipairs(queue.players) do
		moveToSlot(queue, member)
	end
	publish(queue)

	if moveOut and player.Character and queue.join then
		local exitPosition = queue.join.CFrame:PointToWorldSpace(Vector3.new(0, 3.5, 9))
		local facing = queue.floor.CFrame.LookVector
		player.Character:PivotTo(CFrame.lookAt(exitPosition, exitPosition + facing))
	end
	send(player, {Queued = false, Left = true})
end

local function bindPlayer(player)
	if boundPlayers[player] then return end
	boundPlayers[player] = true
	player.CharacterAdded:Connect(function(character)
		local rootPart = character:WaitForChild("HumanoidRootPart", 5)
		if not rootPart then return end
		task.wait(0.1)
		local queue = queueByPlayer[player]
		if queue then moveToSlot(queue, player) end
	end)
end

function Service.Init()
	if Service.Initialized then return end
	Service.Initialized = true

	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local folder = lobby and lobby:FindFirstChild("Square Game Pads - Touch Queues")
	if not folder then
		warn("[ChocoChaos] Lobby queue pads not found in this Place; matchmaking service not started here.")
		return
	end

	local registered = 0
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local index = tonumber(model.Name:match("(%d+)$"))
			local mode = index and Config.Matchmaking.PadModes[index]
			if index and mode then
				local join = model:FindFirstChild("Touch to Join " .. index)
				local walls = model:FindFirstChild("Invisible Queue Walls")
				local floor = model:FindFirstChild("Square Pad Floor")
				local sign = model:FindFirstChild("Queue Status Sign")
				assert(join and join:IsA("BasePart") and walls and floor and floor:IsA("BasePart"), "Queue pad missing required parts: " .. model.Name)

				local leavePrompt = sign and sign:FindFirstChildOfClass("ProximityPrompt")
				if sign and not leavePrompt then
					leavePrompt = Instance.new("ProximityPrompt")
					leavePrompt.Parent = sign
				end
				if leavePrompt then
					leavePrompt.Name = "LeaveQueuePrompt"
					leavePrompt.ActionText = "Leave Queue"
					leavePrompt.ObjectText = mode.Name .. " Queue"
					leavePrompt.HoldDuration = 0
					leavePrompt.MaxActivationDistance = 12
					leavePrompt.RequiresLineOfSight = false
				end

				local joinPrompt = join:FindFirstChild("JoinQueuePrompt")
				if joinPrompt and not joinPrompt:IsA("ProximityPrompt") then
					joinPrompt:Destroy()
					joinPrompt = nil
				end
				if not joinPrompt then
					joinPrompt = Instance.new("ProximityPrompt")
					joinPrompt.Name = "JoinQueuePrompt"
					joinPrompt.Parent = join
				end
				joinPrompt.ActionText = "Join Queue"
				joinPrompt.ObjectText = mode.Name .. " Match"
				joinPrompt.HoldDuration = 0
				joinPrompt.MaxActivationDistance = 12
				joinPrompt.RequiresLineOfSight = false

				local title, status = makeBillboard(floor, mode)
				local queue = {
					index = index,
					mode = mode,
					model = model,
					join = join,
					walls = walls,
					floor = floor,
					players = {},
					token = 0,
					title = title,
					status = status,
				}
				queues[index] = queue
				model:SetAttribute("QueueMode", mode.Name)
				model:SetAttribute("QueueCapacity", mode.Capacity)
				setWalls(queue, false)
				join.CanTouch, floor.CanTouch = true, true
				join.CanCollide, floor.CanCollide = true, true

				local lastTouch = {}
				local function attemptFromHit(hit)
					local character = hit and hit:FindFirstAncestorOfClass("Model")
					local player = character and Players:GetPlayerFromCharacter(character)
					if not player then return end
					local now = os.clock()
					if (lastTouch[player] or 0) > now then return end
					lastTouch[player] = now + 0.65
					addPlayer(queue, player)
				end

				join.Touched:Connect(attemptFromHit)
				floor.Touched:Connect(attemptFromHit)
				joinPrompt.Triggered:Connect(function(player)
					addPlayer(queue, player)
				end)
				if leavePrompt then
					leavePrompt.Triggered:Connect(function(player)
						if queueByPlayer[player] == queue then
							removePlayer(player, true)
						end
					end)
				end
				registered += 1
				publish(queue)
			end
		end
	end

	if registered ~= 4 then
		warn("[ChocoChaos] Expected four active matchmaking pads; registered", registered)
	end

	chooseDifficulty.OnServerInvoke = function(player, difficulty)
		local queue = queueByPlayer[player]
		if not queue then return false, "Join a queue first" end
		if queue.host ~= player then return false, "Only the queue host can choose difficulty" end
		if not table.find(Config.Matchmaking.HostDifficulties, difficulty) then
			return false, "Invalid difficulty"
		end
		if queue.launching then return false, "Match is deploying" end

		queue.difficulty = difficulty
		queue.error = nil
		if not queue.deadline or os.clock() >= queue.deadline then
			startCountdown(queue)
		else
			publish(queue)
		end
		return true, "Difficulty selected"
	end

	leaveQueueRemote.OnServerEvent:Connect(function(player)
		removePlayer(player, true)
	end)

	Players.PlayerAdded:Connect(bindPlayer)
	for _, player in ipairs(Players:GetPlayers()) do bindPlayer(player) end
	Players.PlayerRemoving:Connect(function(player)
		removePlayer(player, false, true)
		launchingQueue[player] = nil
		boundPlayers[player] = nil
	end)

	TeleportService.TeleportInitFailed:Connect(function(player, result, message)
		local queue = launchingQueue[player]
		if not queue then return end
		launchingQueue[player] = nil
		queue.launching = false
		queue.error = nil
		queue.token += 1
		warn("[ChocoChaos] TeleportInitFailed", result, message)
		addPlayer(queue, player)
		queue.error = "TELEPORT FAILED • RETURNED TO QUEUE"
		publish(queue)
	end)
end

return Service
