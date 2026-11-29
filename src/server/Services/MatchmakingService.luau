-- CHOCO CHAOS — server-authoritative lobby queue pads.
-- Four modes: Solo, Duo, Trio and Squad. Local queueing works before PlaceIds are configured;
-- cross-place launch remains disabled until distinct MatchPlaceId and LobbyPlaceId values are set.
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Rejoin = require(script.Parent.RejoinService)
local Service = {}
local queues, queueByPlayer, launchingQueue = {}, {}, {}
local boundPlayers = {}
local remoteRequestTimes = {}

local function validPlaceId(value)
	return type(value) == "number" and value == value and value > 0
		and value < math.huge and value == math.floor(value)
end

local function allowRemoteRequest(player, action, interval)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local perPlayer = remoteRequestTimes[player]
	if not perPlayer then perPlayer = {}; remoteRequestTimes[player] = perPlayer end
	local now = os.clock()
	local previous = perPlayer[action]
	if previous and now - previous < interval then return false end
	perPlayer[action] = now
	return true
end
local startCountdown
local finishLaunch
local resolveLaunchPlayer
local addPlayer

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
local controlQueueRemote = getRemote("ControlQueue", "RemoteEvent")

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
		Started = queue.started == true,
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

	-- Queue state is delivered only through the player's screen GUI; no floating pad sign.

end

local function setWalls(queue, active)
	local walls = queue and queue.walls
	if not walls or not walls.Parent then return end
	for _, wall in ipairs(walls:GetChildren()) do
		if wall:IsA("BasePart") then
			wall.CanCollide = active
		end
	end
end

local function updateHost(queue)
	queue.host = queue.players[1]
end

local function moveCharacterSafely(character, targetCFrame)
	if not character or not character:IsA("Model") or not character.Parent then return false end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then return false end
	local ok = pcall(function() character:PivotTo(targetCFrame) end)
	return ok
end

local function moveToSlot(queue, player)
	local index = table.find(queue.players, player)
	local offset = index and SLOT_OFFSETS[index]
	local character = player.Character
	local floor = queue.floor
	if not offset or not character or not floor or not floor:IsA("BasePart") or not floor.Parent then return false end

	local ok, target = pcall(function()
		local position = floor.CFrame:PointToWorldSpace(offset + Vector3.new(0, 3.5, 0))
		local facing = floor.CFrame.LookVector
		return CFrame.lookAt(position, position + facing)
	end)
	if not ok then return false end
	return moveCharacterSafely(character, target)
end

local function launch(queue)
	if queue.launching or #queue.players == 0 or not queue.difficulty or not queue.started then return end
	if type(Config.Matchmaking) ~= "table"
		or not validPlaceId(Config.Matchmaking.MatchPlaceId)
		or not validPlaceId(Config.Matchmaking.LobbyPlaceId)
		or Config.Matchmaking.MatchPlaceId == Config.Matchmaking.LobbyPlaceId then
		queue.error = "TWO DISTINCT MATCH AND LOBBY PLACE IDs REQUIRED"
		publish(queue)
		return
	end

	queue.launching = true
	queue.error = nil
	publish(queue)
	local players = table.clone(queue.players)
	local matchId = HttpService:GenerateGUID(false)
	local reserveOk, privateServerId = pcall(function()
		-- Current Roblox routing uses a server-generated GUID as ReservedServerId.
		-- The first TeleportAsync creates the reserved server on demand.
		return HttpService:GenerateGUID(false)
	end)
	if not reserveOk or type(privateServerId) ~= "string" or privateServerId == "" then
		queue.launching = false
		queue.error = "COULD NOT CREATE RESERVED SERVER ID"
		warn("[ChocoChaos] Reserved server ID generation failed:", privateServerId)
		publish(queue)
		startCountdown(queue)
		return
	end

	local sessionCreated = Rejoin.CreateSession(
		matchId,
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
	options.ReservedServerId = privateServerId
	options:SetTeleportData({
		Schema = "CHOCO_MATCH_V1",
		MatchId = matchId,
		Difficulty = queue.difficulty,
		QueueIndex = queue.index,
		ExpectedPartySize = #players,
		Mode = queue.mode.Name,
	})
	local launchRecord = {
		Queue = queue,
		MatchId = matchId,
		PlaceId = Config.Matchmaking.MatchPlaceId,
		Difficulty = queue.difficulty,
		Pending = {},
		FailedPlayers = {},
		Remaining = #players,
		Ready = false,
		Finished = false,
	}
	queue.activeLaunch = launchRecord
	for _, player in ipairs(players) do
		launchRecord.Pending[player] = true
		launchingQueue[player] = launchRecord
	end

	local ok, result = pcall(function()
		return TeleportService:TeleportAsync(Config.Matchmaking.MatchPlaceId, players, options)
	end)
	if not ok then
		Rejoin.CloseSession(matchId)
		for _, player in ipairs(players) do
			if launchingQueue[player] == launchRecord then launchingQueue[player] = nil end
			launchRecord.Pending[player] = nil
		end
		queue.activeLaunch = nil
		queue.launching = false
		queue.error = "DEPLOY FAILED • RETRYING"
		warn("[ChocoChaos] Match teleport failed:", result)
		publish(queue)
		startCountdown(queue)
		return
	end

	for _, player in ipairs(players) do
		queueByPlayer[player] = nil
		if player.Parent == Players then player:SetAttribute("ChocoChaosLobbyQueue", nil) end
	end
	queue.players = {}
	queue.host = nil
	queue.deadline = nil
	queue.started = false
	queue.difficulty = nil
	-- Keep the pad locked until every player in this launch has either left,
	-- failed initialization, or reached the timeout fallback.
	queue.launching = true
	queue.token += 1
	setWalls(queue, false)
	launchRecord.Ready = true
	publish(queue)
	finishLaunch(launchRecord)

	task.delay(20, function()
		for _, player in ipairs(players) do
			if launchRecord.Pending[player] then
				resolveLaunchPlayer(launchRecord, player, player.Parent == Players)
			end
		end
	end)
end

startCountdown = function(queue)
	if queue.launching or #queue.players == 0 or not queue.difficulty or not queue.started then return end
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

addPlayer = function(queue, player)
	-- TeleportInitFailed can arrive after PlayerRemoving; never restore a departed
	-- Player into a lobby queue or consume a party slot with a stale reference.
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return
	end
	local existingQueue = queueByPlayer[player]
	if existingQueue then
		if existingQueue == queue then
			send(player, queuePayload(queue, true))
		else
			sendError(player, queue.index, queue.mode, "ALREADY IN ANOTHER QUEUE", existingQueue)
		end
		return
	end

	-- A successful TeleportAsync call can leave a player in this lobby briefly
	-- while Roblox resolves the transfer. Do not let that player join a second
	-- queue before the original launch either completes or is resolved as failed.
	local pendingLaunch = launchingQueue[player]
	if pendingLaunch and pendingLaunch.Pending and pendingLaunch.Pending[player] then
		sendError(player, queue.index, queue.mode, "MATCH IS DEPLOYING", pendingLaunch.Queue)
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

	publish(queue)
end

finishLaunch = function(record)
	if not record or record.Finished or not record.Ready or record.Remaining > 0 then return end
	record.Finished = true
	local queue = record.Queue
	if queue.activeLaunch ~= record then return end
	queue.activeLaunch = nil
	queue.launching = false

	if #record.FailedPlayers > 0 then
		queue.difficulty = record.Difficulty
		queue.started = false
		queue.deadline = nil
		queue.error = nil
		for _, player in ipairs(record.FailedPlayers) do
			addPlayer(queue, player)
		end
		queue.error = "TELEPORT FAILED • RETURNED TO QUEUE"
		publish(queue)
	elseif #queue.players == 0 then
		queue.error = nil
	end
end

resolveLaunchPlayer = function(record, player, failed)
	if not record or record.Finished or not record.Pending[player] then return end
	record.Pending[player] = nil
	record.Remaining = math.max(0, record.Remaining - 1)
	if launchingQueue[player] == record then launchingQueue[player] = nil end
	if failed and player.Parent == Players then
		table.insert(record.FailedPlayers, player)
	end
	finishLaunch(record)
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
		queue.started = false
		queue.difficulty = nil
		queue.error = nil
		queue.launching = queue.activeLaunch ~= nil
		setWalls(queue, false)
	elseif wasHost then
		queue.token += 1
		queue.deadline = nil
		queue.started = false
		queue.difficulty = nil
		queue.error = nil
	elseif queue.started and #queue.players < queue.mode.Capacity then
		queue.token += 1
		queue.deadline = nil
		queue.started = false
		queue.error = "PARTY CHANGED • HOST MUST START AGAIN"
	end

	for _, member in ipairs(queue.players) do
		moveToSlot(queue, member)
	end
	publish(queue)

	if moveOut and player.Character and queue.join and queue.join:IsA("BasePart")
		and queue.join.Parent and queue.floor and queue.floor:IsA("BasePart") and queue.floor.Parent then
		local ok, target = pcall(function()
			local exitPosition = queue.join.CFrame:PointToWorldSpace(Vector3.new(0, 3.5, 9))
			local facing = queue.floor.CFrame.LookVector
			return CFrame.lookAt(exitPosition, exitPosition + facing)
		end)
		if ok then moveCharacterSafely(player.Character, target) end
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
				local validWalls = walls and (walls:IsA("Folder") or walls:IsA("Model"))
				if not join or not join:IsA("BasePart") or not validWalls or not floor or not floor:IsA("BasePart") then
					warn("[ChocoChaos] Skipping malformed queue pad; expected a BasePart join plate/floor and a Folder or Model for walls:", model:GetFullName())
					continue
				end
				-- Retire old physical status signage/prompts. Queue controls live in the player's GUI.
				if sign then sign:Destroy() end
				for _, descendant in ipairs(model:GetDescendants()) do
					if descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
						descendant:Destroy()
					elseif descendant:IsA("ProximityPrompt") then
						descendant:Destroy()
					end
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

				local queue = {
					index = index,
					mode = mode,
					model = model,
					join = join,
					walls = walls,
					floor = floor,
					players = {},
					token = 0,
					started = false,
				}
				queues[index] = queue
				model:SetAttribute("QueueMode", mode.Name)
				model:SetAttribute("QueueCapacity", mode.Capacity)
				setWalls(queue, false)
				join.CanTouch, floor.CanTouch = true, true
				join.CanCollide, floor.CanCollide = true, true

				local lastTouch = {}
				queue.lastTouch = lastTouch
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
					-- Prompt events can be invoked by exploit clients without a real
					-- interaction. Verify the character is physically beside this pad.
					if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return end
					local character = player.Character
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					local rootPart = character and character:FindFirstChild("HumanoidRootPart")
					if not humanoid or humanoid.Health <= 0 or not rootPart or not rootPart:IsA("BasePart") then return end
					local offset = rootPart.Position - join.Position
					local distance = offset.Magnitude
					if distance ~= distance or distance == math.huge or distance > joinPrompt.MaxActivationDistance + 4 then return end
					addPlayer(queue, player)
				end)
				registered += 1
				publish(queue)
			end
		end
	end

	if registered ~= 4 then
		warn("[ChocoChaos] Expected four active matchmaking pads; registered", registered)
	end

	chooseDifficulty.OnServerInvoke = function(player, difficulty)
		if not allowRemoteRequest(player, "difficulty", 0.25) then return false, "Please wait before changing difficulty" end
		local queue = queueByPlayer[player]
		if not queue then return false, "Join a queue first" end
		if queue.host ~= player then return false, "Only the queue host can choose difficulty" end
		if not table.find(Config.Matchmaking.HostDifficulties, difficulty) then
			return false, "Invalid difficulty"
		end
		if queue.launching then return false, "Match is deploying" end
		if queue.started then return false, "Cancel the countdown before changing difficulty" end

		queue.difficulty = difficulty
		queue.error = nil
		queue.started = false
		queue.deadline = nil
		queue.token += 1
		publish(queue)
		return true, "Difficulty selected"
	end

	controlQueueRemote.OnServerEvent:Connect(function(player, action)
		if not allowRemoteRequest(player, "control", 0.25) then return end
		if type(action) ~= "string" or #action > 16 then return end
		local queue = queueByPlayer[player]
		if not queue or queue.host ~= player or queue.launching then return end
		if action == "Start" then
			-- A repeated client request must not reset the active countdown.
			if queue.started then return end
			if not queue.difficulty then
				sendError(player, queue.index, queue.mode, "SELECT A DIFFICULTY FIRST", queue)
				return
			end
			if #queue.players ~= queue.mode.Capacity then
				sendError(player, queue.index, queue.mode, "WAIT FOR A FULL PARTY", queue)
				return
			end
			queue.started = true
			queue.error = nil
			startCountdown(queue)
		elseif action == "Cancel" then
			queue.started = false
			queue.deadline = nil
			queue.token += 1
			queue.error = nil
			publish(queue)
		end
	end)

	leaveQueueRemote.OnServerEvent:Connect(function(player)
		if not allowRemoteRequest(player, "leave", 0.25) then return end
		removePlayer(player, true)
	end)

	Players.PlayerAdded:Connect(bindPlayer)
	for _, player in ipairs(Players:GetPlayers()) do bindPlayer(player) end
	Players.PlayerRemoving:Connect(function(player)
		local pending = launchingQueue[player]
		if pending then resolveLaunchPlayer(pending, player, false) end
		removePlayer(player, false, true)
		launchingQueue[player] = nil
		boundPlayers[player] = nil
		remoteRequestTimes[player] = nil
		for _, queue in pairs(queues) do
			if queue.lastTouch then queue.lastTouch[player] = nil end
		end
	end)

	TeleportService.TeleportInitFailed:Connect(function(player, result, message, placeId, teleportOptions)
		local pending = launchingQueue[player]
		if not pending or pending.PlaceId ~= placeId or not teleportOptions then return end
		local dataOk, teleportData = pcall(function() return teleportOptions:GetTeleportData() end)
		if not dataOk or type(teleportData) ~= "table" or teleportData.MatchId ~= pending.MatchId then
			-- An older failure can arrive after this player has entered a new
			-- launch for the same PlaceId. Ignore mismatched/missing request IDs;
			-- the current launch's timeout remains its fallback.
			return
		end
		warn("[ChocoChaos] TeleportInitFailed", result, message)
		resolveLaunchPlayer(pending, player, true)
	end)
end

return Service
