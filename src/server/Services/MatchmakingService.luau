-- Server-owned touch queues. Four pads, each accepts up to four players.
-- Match launch remains safely disabled until Matchmaking.MatchPlaceId is configured.
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Rejoin = require(script.Parent.RejoinService)
local Service = {}
local queues, queueByPlayer, launchingQueue = {}, {}, {}
local remoteFolder = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local stateRemote = remoteFolder:FindFirstChild("QueueStateChanged") or Instance.new("RemoteEvent")
stateRemote.Name = "QueueStateChanged"
stateRemote.Parent = remoteFolder
local chooseDifficulty = remoteFolder:FindFirstChild("ChooseQueueDifficulty") or Instance.new("RemoteFunction")
chooseDifficulty.Name = "ChooseQueueDifficulty"
chooseDifficulty.Parent = remoteFolder

local SLOT_OFFSETS = {
	Vector3.new(-7, 0, -7), Vector3.new(7, 0, -7),
	Vector3.new(-7, 0, 7), Vector3.new(7, 0, 7),
}
local function send(player, payload)
	if player and player.Parent == Players then stateRemote:FireClient(player, payload) end
end
local function queuePayload(queue)
	local names = {}
	for _, player in ipairs(queue.players) do table.insert(names, player.DisplayName) end
	return {
		Index = queue.index, Count = #queue.players, Capacity = queue.mode.Capacity, Mode = queue.mode.Name,
		HostUserId = queue.host and queue.host.UserId or nil,
		HostName = queue.host and queue.host.DisplayName or nil,
		Difficulty = queue.difficulty, Countdown = queue.deadline and math.max(0, math.ceil(queue.deadline - os.clock())) or nil,
		Launching = queue.launching == true, Error = queue.error, Players = names,
	}
end
local function publish(queue)
	local payload = queuePayload(queue)
	queue.model:SetAttribute("QueueCount", payload.Count)
	queue.model:SetAttribute("QueueCapacity", payload.Capacity)
	queue.model:SetAttribute("QueueMode", payload.Mode)
	queue.model:SetAttribute("QueueHostUserId", payload.HostUserId or 0)
	queue.model:SetAttribute("QueueDifficulty", payload.Difficulty or "")
	for _, player in ipairs(queue.players) do send(player, payload) end
	if queue.title then queue.title.Text = string.upper(queue.mode.Name) .. " MODE" end
	if queue.status then
		if queue.error then
			queue.status.Text = queue.error
		elseif queue.launching then
			queue.status.Text = "DEPLOYING " .. string.upper(queue.mode.Name) .. "..."
		elseif payload.Count == 0 then
			queue.status.Text = "TOUCH TO JOIN • " .. string.upper(queue.mode.Name) .. " • " .. queue.mode.Capacity .. " MAX"
		elseif not queue.difficulty then
			queue.status.Text = string.format("%d/%d • HOST: CHOOSE DIFFICULTY", payload.Count, payload.Capacity)
		elseif payload.Count > 0 then
			queue.status.Text = string.format("%d/%d • %s • %ss", payload.Count, payload.Capacity, queue.difficulty, payload.Countdown or 0)
		end
	end
end
local function setWalls(queue, active)
	for _, wall in ipairs(queue.walls:GetChildren()) do
		if wall:IsA("BasePart") then wall.CanCollide = active end
	end
end
local function updateHost(queue)
	queue.host = queue.players[1]
end
local function moveToSlot(queue, player)
	local index = table.find(queue.players, player)
	local offset = index and SLOT_OFFSETS[index]
	local character = player.Character
	if offset and character then
		character:PivotTo(CFrame.new(queue.floor.Position + Vector3.new(offset.X, 3.5, offset.Z)))
	end
end
local function removePlayer(player, moveOut)
	local queue = queueByPlayer[player]
	if not queue then return end
	queueByPlayer[player] = nil
	for i, member in ipairs(queue.players) do
		if member == player then table.remove(queue.players, i) break end
	end
	player:SetAttribute("ChocoChaosLobbyQueue", nil)
	updateHost(queue)
	if #queue.players == 0 then
		queue.token += 1
		queue.deadline = nil
		queue.difficulty = nil
		queue.error = nil
		setWalls(queue, false)
	end
	for _, member in ipairs(queue.players) do moveToSlot(queue, member) end
	publish(queue)
	if moveOut and player.Character then
		player.Character:PivotTo(CFrame.new(queue.join.Position + Vector3.new(12, 3, 0)))
	end
end

local startCountdown

local function launch(queue)
	if queue.launching or #queue.players == 0 or not queue.difficulty then return end
	if Config.Matchmaking.MatchPlaceId <= 0 then
		queue.error = "MATCH PLACE ID NOT CONFIGURED"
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
	local sessionCreated = Rejoin.CreateSession(matchId, accessCode, privateServerId, Config.Matchmaking.MatchPlaceId, queue.difficulty, queue.mode.Name, players)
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
	for _, player in ipairs(players) do launchingQueue[player] = queue end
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
	queue.token += 1
	local token = queue.token
	queue.deadline = os.clock() + Config.Matchmaking.CountdownSeconds
	task.spawn(function()
		while queue.token == token and #queue.players > 0 do
			publish(queue)
			if os.clock() >= queue.deadline then
				launch(queue)
				return
			end
			task.wait(0.25)
		end
	end)
end

local function addPlayer(queue, player)
	if Config.Matchmaking.MatchPlaceId <= 0 then
		queue.error = "MATCH PLACE ID NOT CONFIGURED"
		publish(queue)
		return
	end
	if queueByPlayer[player] then
		send(player, {Index = queue.index, Count = #queue.players, Capacity = queue.mode.Capacity, Mode = queue.mode.Name, Error = "ALREADY IN A QUEUE"})
		return
	end
	if queue.launching then return end
	if #queue.players >= queue.mode.Capacity then
		send(player, {Index = queue.index, Count = #queue.players, Capacity = queue.mode.Capacity, Mode = queue.mode.Name, Error = "QUEUE FULL"})
		return
	end
	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end
	local first = #queue.players == 0
	table.insert(queue.players, player)
	queueByPlayer[player] = queue
	player:SetAttribute("ChocoChaosLobbyQueue", queue.index)
	queue.error = nil
	setWalls(queue, true)
	moveToSlot(queue, player)
	if first then startCountdown(queue) else publish(queue) end
end

local function makeBillboard(floor, index, mode)
	local existing = floor:FindFirstChild("Queue Pad Floating Display")
	if existing then existing:Destroy() end
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Adornee = "Queue Pad Floating Display", floor
	gui.Size, gui.StudsOffsetWorldSpace = UDim2.fromOffset(280, 88), Vector3.new(0, 9, 0)
	gui.AlwaysOnTop, gui.MaxDistance, gui.Parent = true, 180, floor
	local card = Instance.new("Frame")
	card.Size, card.BackgroundColor3, card.BackgroundTransparency, card.Parent = UDim2.fromScale(1, 1), Color3.fromRGB(53, 31, 29), 0.08, gui
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 14); corner.Parent = card
	local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(231, 183, 105); stroke.Thickness = 2; stroke.Parent = card
	local title = Instance.new("TextLabel")
	title.Name, title.Position, title.Size = "Title", UDim2.fromOffset(8, 5), UDim2.new(1, -16, 0, 31)
	title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 22
	title.Text = string.upper(mode.Name) .. " MODE"
	title.Parent = card
	local status = Instance.new("TextLabel")
	status.Name, status.Position, status.Size = "Status", UDim2.fromOffset(8, 40), UDim2.new(1, -16, 0, 38)
	status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 235, 198), Enum.Font.GothamBold, 15
	status.TextWrapped, status.Text = true, "TOUCH TO JOIN • " .. string.upper(mode.Name) .. " • " .. mode.Capacity .. " MAX"
	status.Parent = card
	return title, status
end

function Service.Init()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local folder = lobby and lobby:FindFirstChild("Square Game Pads - Touch Queues")
	if not folder then
		warn("[ChocoChaos] Lobby queue pads not found in this Place; matchmaking service not started here.")
		return
	end
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local index = tonumber(model.Name:match("(%d+)$"))
			local mode = index and Config.Matchmaking.PadModes[index]
			if index and mode then
				local join = model:FindFirstChild("Touch to Join " .. index)
				local walls = model:FindFirstChild("Invisible Queue Walls")
				local floor = model:FindFirstChild("Square Pad Floor")
				local sign = model:FindFirstChild("Queue Status Sign")
				assert(join and walls and floor, "Queue pad missing required parts: " .. model.Name)
				local prompt = sign and sign:FindFirstChildOfClass("ProximityPrompt")
				if sign and not prompt then
					prompt = Instance.new("ProximityPrompt")
					prompt.Name, prompt.ActionText, prompt.ObjectText = "Leave Queue", "Leave Queue", "Match Queue"
					prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0, 10, false
					prompt.Parent = sign
				end
				local title, status = makeBillboard(floor, index, mode)
				local queue = {index = index, mode = mode, model = model, join = join, walls = walls, floor = floor, players = {}, token = 0, title = title, status = status}
				queues[index] = queue
				setWalls(queue, false)
				join.CanTouch, floor.CanTouch = true, true
				local function touched(hit)
					local character = hit:FindFirstAncestorOfClass("Model")
					local player = character and Players:GetPlayerFromCharacter(character)
					if player then addPlayer(queue, player) end
				end
				join.Touched:Connect(touched)
				floor.Touched:Connect(touched)
				if prompt then prompt.Triggered:Connect(function(player) if queueByPlayer[player] == queue then removePlayer(player, true) end end) end
				publish(queue)
			end
		end
	end

	chooseDifficulty.OnServerInvoke = function(player, difficulty)
		local queue = queueByPlayer[player]
		if not queue or queue.host ~= player then return false, "Only the queue host can choose difficulty" end
		if not table.find(Config.Matchmaking.HostDifficulties, difficulty) then return false, "Invalid difficulty" end
		queue.difficulty = difficulty
		queue.error = nil
		publish(queue)
		if queue.deadline and os.clock() >= queue.deadline then launch(queue) end
		return true
	end

	Players.PlayerRemoving:Connect(function(player)
		removePlayer(player, false)
		launchingQueue[player] = nil
	end)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			task.wait(0.25)
			local queue = queueByPlayer[player]
			if queue then moveToSlot(queue, player) end
		end)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function(character)
			task.wait(0.25)
			local queue = queueByPlayer[player]
			if queue then moveToSlot(queue, player) end
		end)
	end
	TeleportService.TeleportInitFailed:Connect(function(player, result, message)
		local queue = launchingQueue[player]
		if not queue then return end
		launchingQueue[player] = nil
		queue.launching = false
		queue.error = nil
		warn("[ChocoChaos] TeleportInitFailed", result, message)
		addPlayer(queue, player)
		queue.error = "TELEPORT FAILED • RETURNED TO QUEUE"
		publish(queue)
	end)
end

return Service