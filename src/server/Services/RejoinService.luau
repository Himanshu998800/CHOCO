local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)

local Service = {}
local SESSION_TTL = 3 * 24 * 60 * 60
local sessions = MemoryStoreService:GetHashMap("ChocoChaos_MatchSessions_v1")
local playerMatches = MemoryStoreService:GetHashMap("ChocoChaos_PlayerMatches_v1")
local requestTimes = {}
local findRequestTimes = {}
local heartbeatStarted = {}
local locallyClosedSessions = {}
local locallyEmptySince = {}
local pendingRejoins = {}
local rejoinFailedRemote

local function copyArray(values)
	local result = {}
	for _, value in ipairs(values or {}) do table.insert(result, value) end
	return result
end
local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function positiveWhole(value)
	local number = tonumber(value)
	if not finiteNumber(number) or number < 1 or number ~= math.floor(number) then return nil end
	return number
end

local function validIdArray(values, allowedIds, minimum, maximum)
	if type(values) ~= "table" or (allowedIds ~= nil and type(allowedIds) ~= "table") then return false end
	local seen, count = {}, 0
	for key, value in pairs(values) do
		if type(key) ~= "number" or key < 1 or key ~= math.floor(key) then return false end
		local userId = positiveWhole(value)
		if not userId or seen[userId] or (allowedIds and not table.find(allowedIds, userId)) then return false end
		seen[userId] = true
		count += 1
	end
	if count < minimum or count > maximum then return false end
	for index = 1, count do if values[index] == nil then return false end end
	return true, seen
end

local function validPlayer(player)
	return typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players
end

local function capacityForMode(modeName)
	if type(modeName) ~= "string" then return nil end
	local modes = type(Config.Matchmaking) == "table" and Config.Matchmaking.PadModes or nil
	if type(modes) ~= "table" then return nil end
	for _, mode in pairs(modes) do
		if type(mode) == "table" and mode.Name == modeName
			and positiveWhole(mode.Capacity) and mode.Capacity <= 4 then
			return mode.Capacity
		end
	end
	return nil
end

local function findSession(userId)
	userId = positiveWhole(userId)
	if not userId then return nil, "Invalid player identity" end

	local matchId, mapError
	for attempt = 1, 3 do
		local ok, value = pcall(function() return playerMatches:GetAsync(tostring(userId)) end)
		if ok then
			matchId = value
			mapError = nil
			break
		end
		mapError = value
		warn("[ChocoChaos] Rejoin player mapping lookup failed (attempt " .. attempt .. "/3):", userId, value)
		if attempt < 3 then task.wait(attempt) end
	end
	if mapError then return nil, "Rejoin service is temporarily unavailable. Please retry." end
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128 then
		return nil, "No recent match found"
	end

	local session, sessionError
	for attempt = 1, 3 do
		local ok, value = pcall(function() return sessions:GetAsync(matchId) end)
		if ok then
			session = value
			sessionError = nil
			break
		end
		sessionError = value
		warn("[ChocoChaos] Rejoin session lookup failed (attempt " .. attempt .. "/3):", matchId, value)
		if attempt < 3 then task.wait(attempt) end
	end
	if sessionError then return nil, "Rejoin service is temporarily unavailable. Please retry." end
	if type(session) ~= "table" or session.Closed then
		return nil, "Match is no longer available"
	end
	local validUsers = validIdArray(session.UserIds, nil, 1, 4)
	local validActive = session.ActiveUserIds == nil
		or validIdArray(session.ActiveUserIds, session.UserIds, 0, 4)
	if not validUsers or not validActive or not table.find(session.UserIds, userId) then
		return nil, "Match session membership data is invalid"
	end

	local heartbeat = tonumber(session.LastHeartbeat)
	local placeId = positiveWhole(session.PlaceId)
	local matchmaking = type(Config.Matchmaking) == "table" and Config.Matchmaking or nil
	local configuredMatchPlace = matchmaking and positiveWhole(matchmaking.MatchPlaceId) or nil
	local configuredLobbyPlace = matchmaking and positiveWhole(matchmaking.LobbyPlaceId) or nil
	if type(session.ServerJobId) ~= "string" or session.ServerJobId == ""
		or type(session.PrivateServerId) ~= "string" or session.PrivateServerId == "" or #session.PrivateServerId > 128
		or not finiteNumber(heartbeat) or os.time() - heartbeat > 60
		or not placeId or placeId ~= configuredMatchPlace
		or not configuredLobbyPlace or placeId == configuredLobbyPlace then
		return nil, "Match server is no longer available"
	end

	if session.EmptySince ~= nil then
		local emptySince = tonumber(session.EmptySince)
		if not finiteNumber(emptySince) or emptySince < 0 then
			return nil, "Match session data is invalid"
		end
		if os.time() - emptySince >= Config.Matchmaking.RejoinEmptyServerSeconds then
			task.spawn(Service.CloseSession, matchId)
			return nil, "Rejoin window has expired"
		end
	end
	return session
end

function Service.CreateSession(matchId, privateServerId, placeId, difficulty, mode, players)
	if type(matchId) == "string" then
		locallyClosedSessions[matchId] = nil
		locallyEmptySince[matchId] = nil
	end
	placeId = positiveWhole(placeId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128
		or type(privateServerId) ~= "string" or privateServerId == "" or #privateServerId > 128
		or not placeId or type(difficulty) ~= "string" or difficulty == "" or #difficulty > 32
		or type(mode) ~= "string" or mode == "" or #mode > 32
		or type(players) ~= "table" or #players < 1 or #players > 4
		or #players ~= capacityForMode(mode) then
		return false
	end

	local userIds, seen = {}, {}
	for _, player in ipairs(players) do
		if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players
			or not positiveWhole(player.UserId) or seen[player.UserId] then
			return false
		end
		seen[player.UserId] = true
		table.insert(userIds, player.UserId)
	end

	local session = {
		MatchId = matchId, PrivateServerId = privateServerId,
		PlaceId = placeId, Difficulty = difficulty, Mode = mode, UserIds = userIds,
		ActiveUserIds = {}, EmptySince = nil, Closed = false, CreatedAt = os.time(),
	}
	local sessionSaved, sessionError = false, nil
	for attempt = 1, 3 do
		local ok, err = pcall(function() sessions:SetAsync(matchId, session, SESSION_TTL) end)
		if ok then
			sessionSaved = true
			break
		end
		sessionError = err
		warn("[ChocoChaos] Could not create rejoin session (attempt " .. attempt .. "/3):", err)
		if attempt < 3 then task.wait(attempt) end
	end
	if not sessionSaved then
		warn("[ChocoChaos] Rejoin session creation exhausted retries:", sessionError)
		return false
	end
	for _, userId in ipairs(userIds) do
		local mapped, mapError = false, nil
		for attempt = 1, 3 do
			local ok, err = pcall(function() playerMatches:SetAsync(tostring(userId), matchId, SESSION_TTL) end)
			if ok then
				mapped = true
				break
			end
			mapError = err
			warn("[ChocoChaos] Could not map player to match (attempt " .. attempt .. "/3):", userId, err)
			if attempt < 3 then task.wait(attempt) end
		end
		if not mapped then
			warn("[ChocoChaos] Player-to-match registration exhausted retries:", userId, mapError)
			Service.CloseSession(matchId)
			return false
		end
	end
	return true
end

function Service.MarkPlayerJoined(matchId, userId, difficulty, mode)
	userId = positiveWhole(userId)
	local expectedCapacity = capacityForMode(mode)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128 or not userId
		or type(difficulty) ~= "string" or #difficulty == 0 or #difficulty > 32
		or not expectedCapacity
		or locallyClosedSessions[matchId] == true then
		return false
	end
	local localEmptyAt = locallyEmptySince[matchId]
	if finiteNumber(localEmptyAt)
		and os.time() - localEmptyAt >= Config.Matchmaking.RejoinEmptyServerSeconds then
		Service.MarkSessionClosedLocally(matchId)
		task.spawn(Service.CloseSession, matchId)
		return false
	end
	local accepted, result = false, nil
	local lastError
	for attempt = 1, 3 do
		accepted = false
		local ok, updateResult = pcall(function()
			return sessions:UpdateAsync(matchId, function(old)
				if locallyClosedSessions[matchId] or type(old) ~= "table" or old.Closed then return nil end
				local validUsers = validIdArray(old.UserIds, nil, 1, 4)
				if old.ActiveUserIds ~= nil and type(old.ActiveUserIds) ~= "table" then return nil end
				local activeIds = old.ActiveUserIds or {}
				local validActive = validIdArray(activeIds, old.UserIds, 0, 4)
				if not validUsers or #old.UserIds ~= expectedCapacity
					or not validActive or not table.find(old.UserIds, userId) then return nil end
				if type(old.PrivateServerId) ~= "string" or old.PrivateServerId == ""
					or game.PrivateServerId == "" or old.PrivateServerId ~= game.PrivateServerId then
					return nil
				end
				if old.ServerJobId and old.ServerJobId ~= game.JobId then return nil end
				if tonumber(old.PlaceId) ~= game.PlaceId or old.Difficulty ~= difficulty or old.Mode ~= mode then
					return nil
				end
				old.ServerJobId = game.JobId
				old.ActiveUserIds = activeIds
				if not table.find(old.ActiveUserIds, userId) then table.insert(old.ActiveUserIds, userId) end
				old.EmptySince = nil
				old.LastSeen = os.time()
				old.LastHeartbeat = os.time()
				accepted = true
				return old
			end, SESSION_TTL)
		end)
		if ok then
			result = updateResult
			lastError = nil
			break
		end
		lastError = updateResult
		warn("[ChocoChaos] Could not mark match rejoin presence (attempt " .. attempt .. "/3):", updateResult)
		if attempt < 3 then task.wait(attempt) end
	end
	if lastError then return false end
	-- A successful request with a nil result is a real session/membership
	-- rejection, not a transient MemoryStore error to retry.
	if locallyClosedSessions[matchId] or not accepted or result == nil then return false end
	localEmptyAt = locallyEmptySince[matchId]
	if finiteNumber(localEmptyAt)
		and os.time() - localEmptyAt >= Config.Matchmaking.RejoinEmptyServerSeconds then
		Service.MarkSessionClosedLocally(matchId)
		task.spawn(Service.CloseSession, matchId)
		return false
	end
	locallyEmptySince[matchId] = nil
	if not heartbeatStarted[matchId] then
		heartbeatStarted[matchId] = true
		task.spawn(function()
			while not locallyClosedSessions[matchId] do
				task.wait(20)
				if locallyClosedSessions[matchId] then break end
				local alive = false
				local heartbeatOk, heartbeatError = pcall(function()
					sessions:UpdateAsync(matchId, function(old)
						if type(old) ~= "table" or old.Closed or old.ServerJobId ~= game.JobId then return nil end
						old.LastHeartbeat = os.time()
						alive = true
						return old
					end, SESSION_TTL)
				end)
				if not heartbeatOk then
					-- MemoryStore can throttle or fail transiently. Keep retrying so
					-- one temporary service fault does not permanently disable rejoin
					-- for an otherwise healthy reserved match server.
					warn("[ChocoChaos] Match rejoin heartbeat failed; retrying:", matchId, heartbeatError)
				elseif not alive then
					-- A successful update with no matching live session means this
					-- server no longer owns an open rejoin session.
					break
				end
			end
			heartbeatStarted[matchId] = nil
		end)
	end
	return true
end

function Service.MarkPlayerLeftLocally(matchId, userId, remainingUserIds, departedPlayer)
	userId = positiveWhole(userId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128
		or not userId or not validIdArray(remainingUserIds, nil, 0, 4)
		or typeof(departedPlayer) ~= "Instance" or not departedPlayer:IsA("Player")
		or departedPlayer.UserId ~= userId then
		return false
	end
	-- Called synchronously from PlayerRemoving so the five-minute deadline
	-- starts at disconnect time, independent of task scheduling or MemoryStore.
	local currentPlayer = Players:GetPlayerByUserId(userId)
	if currentPlayer and currentPlayer ~= departedPlayer then
		locallyEmptySince[matchId] = nil
	elseif #remainingUserIds == 0 then
		locallyEmptySince[matchId] = locallyEmptySince[matchId] or os.time()
	else
		locallyEmptySince[matchId] = nil
	end
	return true
end

function Service.MarkPlayerLeft(matchId, userId, remainingUserIds, departedPlayer)
	userId = positiveWhole(userId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128
		or not userId or not validIdArray(remainingUserIds, nil, 0, 4)
		or typeof(departedPlayer) ~= "Instance" or not departedPlayer:IsA("Player")
		or departedPlayer.UserId ~= userId then
		return false
	end
	-- The local deadline is stamped synchronously by PlayerRemoving. Read
	-- the latest value inside the atomic callback: concurrent disconnect tasks
	-- may reach MemoryStore in a different order from the actual departures.
	local lastError
	for attempt = 1, 3 do
		local ok, updateResult = pcall(function()
			return sessions:UpdateAsync(matchId, function(old)
				if type(old) ~= "table" or old.Closed then return nil end
				local validUsers = validIdArray(old.UserIds, nil, 1, 4)
				if old.ActiveUserIds ~= nil and type(old.ActiveUserIds) ~= "table" then return nil end
				local oldActive = old.ActiveUserIds or {}
				local validActive = validIdArray(oldActive, old.UserIds, 0, 4)
				if not validUsers or not validActive or not table.find(old.UserIds, userId) then return nil end
				-- PlayerRemoving updates are asynchronous. If this user has already
				-- rejoined, never let the departed Player instance mark the new
				-- connection absent or restart the empty-server timer.
				local currentPlayer = Players:GetPlayerByUserId(userId)
				if currentPlayer and currentPlayer ~= departedPlayer then return nil end
				if old.ServerJobId ~= game.JobId then return nil end

				local active = {}
				for _, id in ipairs(oldActive) do
					if id ~= userId then table.insert(active, id) end
				end
				old.ActiveUserIds = active
				if #active == 0 then
					local currentEmptyAt = locallyEmptySince[matchId]
					old.EmptySince = finiteNumber(currentEmptyAt) and currentEmptyAt or os.time()
				else
					old.EmptySince = nil
				end
				old.LastSeen = os.time()
				return old
			end, SESSION_TTL)
		end)
		if ok then
			lastError = nil
			break
		end
		lastError = updateResult
		warn("[ChocoChaos] Could not update empty match timer (attempt " .. attempt .. "/3):", updateResult)
		if attempt < 3 then task.wait(attempt) end
	end
	if lastError then warn("[ChocoChaos] Empty-server timer remains local after MemoryStore retries:", matchId, lastError) end
end

function Service.MarkSessionClosedLocally(matchId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128 then return false end
	locallyClosedSessions[matchId] = true
	locallyEmptySince[matchId] = nil
	return true
end

function Service.IsSessionLocallyClosed(matchId)
	return type(matchId) == "string" and locallyClosedSessions[matchId] == true
end

function Service.CloseSession(matchId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128 then return false end
	Service.MarkSessionClosedLocally(matchId)

	local session
	local lastError
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return sessions:UpdateAsync(matchId, function(old)
				if type(old) ~= "table" then return nil end
				old.Closed = true
				old.ClosedAt = os.time()
				return old
			end, SESSION_TTL)
		end)
		if ok then
			session = result
			lastError = nil
			break
		end
		lastError = result
		warn("[ChocoChaos] Could not close match session (attempt " .. attempt .. "/3):", result)
		if attempt < 3 then task.wait(attempt) end
	end
	if lastError then return false end
	if type(session) == "table" then
		local validUsers = validIdArray(session.UserIds, nil, 1, 4)
		if not validUsers then
			warn("[ChocoChaos] Closed match has malformed player mappings; cleanup skipped:", matchId)
			return true
		end
		for _, userId in ipairs(session.UserIds) do
			local mappingCleared = false
			local mappingError
			for attempt = 1, 3 do
				local ok, err = pcall(function()
					local mapped = playerMatches:GetAsync(tostring(userId))
					if mapped == matchId then
						playerMatches:RemoveAsync(tostring(userId))
					end
				end)
				if ok then
					mappingCleared = true
					break
				end
				mappingError = err
				warn("[ChocoChaos] Could not clear match mapping (attempt " .. attempt .. "/3):", userId, err)
				if attempt < 3 then task.wait(attempt) end
			end
			if not mappingCleared then
				warn("[ChocoChaos] Stale player-to-match mapping may remain until TTL:", userId, matchId, mappingError)
			end
		end
	end
	return true
end

function Service.GetPlayerSession(userId)
	return findSession(userId)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	rejoinFailedRemote = remotes:FindFirstChild("RejoinFailed")
	if rejoinFailedRemote and not rejoinFailedRemote:IsA("RemoteEvent") then rejoinFailedRemote:Destroy(); rejoinFailedRemote = nil end
	if not rejoinFailedRemote then rejoinFailedRemote = Instance.new("RemoteEvent") end
	rejoinFailedRemote.Name, rejoinFailedRemote.Parent = "RejoinFailed", remotes

	TeleportService.TeleportInitFailed:Connect(function(player, result, message, placeId, teleportOptions)
		local pending = pendingRejoins[player]
		if not pending or pending.PlaceId ~= placeId or not teleportOptions then return end
		local dataOk, teleportData = pcall(function() return teleportOptions:GetTeleportData() end)
		if not dataOk or type(teleportData) ~= "table"
			or teleportData.MatchId ~= pending.MatchId
			or teleportData.RequestId ~= pending.RequestId then
			-- Ignore a delayed failure from an older rejoin attempt to the same
			-- MatchId/PlaceId; only the unique current request may unlock retry state.
			return
		end
		pendingRejoins[player] = nil
		requestTimes[player.UserId] = nil
		warn("[ChocoChaos] Rejoin teleport initialization failed:", player.UserId, result, message)
		if player.Parent == Players and rejoinFailedRemote then
			rejoinFailedRemote:FireClient(player, "Could not rejoin the match. Please retry.")
		end
	end)

	local findRemote = remotes:FindFirstChild("FindRejoinMatch")
	if findRemote and not findRemote:IsA("RemoteFunction") then findRemote:Destroy(); findRemote = nil end
	if not findRemote then findRemote = Instance.new("RemoteFunction") end
	findRemote.Name, findRemote.Parent = "FindRejoinMatch", remotes
	findRemote.OnServerInvoke = function(player)
		if not validPlayer(player) then return nil, "Player is not connected" end
		local now = os.clock()
		if findRequestTimes[player.UserId] and now - findRequestTimes[player.UserId] < 2 then
			return nil, "Please wait before checking for a match again"
		end
		findRequestTimes[player.UserId] = now
		local session, message = findSession(player.UserId)
		if not session then return nil, message end
		return {
			Available = true, MatchId = session.MatchId, Difficulty = session.Difficulty, Mode = session.Mode,
			PlaceId = session.PlaceId,
			EmptySecondsRemaining = session.EmptySince and math.max(0, Config.Matchmaking.RejoinEmptyServerSeconds - (os.time() - session.EmptySince)) or nil,
		}
	end
	local rejoinRemote = remotes:FindFirstChild("RejoinMatch")
	if rejoinRemote and not rejoinRemote:IsA("RemoteFunction") then rejoinRemote:Destroy(); rejoinRemote = nil end
	if not rejoinRemote then rejoinRemote = Instance.new("RemoteFunction") end
	rejoinRemote.Name, rejoinRemote.Parent = "RejoinMatch", remotes
	rejoinRemote.OnServerInvoke = function(player)
		if not validPlayer(player) then return false, "Player is not connected" end
		if pendingRejoins[player] then return false, "Rejoin teleport is already in progress" end
		local now = os.clock()
		if requestTimes[player.UserId] and now - requestTimes[player.UserId] < 5 then return false, "Please wait before retrying" end
		requestTimes[player.UserId] = now
		local session, message = findSession(player.UserId)
		if not session then requestTimes[player.UserId] = nil; return false, message end
		local requestId = HttpService:GenerateGUID(false)
		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = session.PrivateServerId
		options:SetTeleportData({
			Schema = "CHOCO_MATCH_V1",
			MatchId = session.MatchId,
			RequestId = requestId,
			Difficulty = session.Difficulty,
			Mode = session.Mode,
			IsRejoin = true,
		})
		local pending = {PlaceId = session.PlaceId, MatchId = session.MatchId, RequestId = requestId}
		pendingRejoins[player] = pending
		local ok, err = pcall(function() TeleportService:TeleportAsync(session.PlaceId, {player}, options) end)
		if not ok then
			pendingRejoins[player] = nil
			requestTimes[player.UserId] = nil
			warn("[ChocoChaos] Rejoin teleport failed:", err)
			return false, "Could not rejoin. Try again."
		end
		-- Fail open to a retry button if a teleport hangs without reporting a
		-- TeleportInitFailed event. PlayerRemoving clears successful teleports.
		task.delay(20, function()
			if pendingRejoins[player] ~= pending then return end
			pendingRejoins[player] = nil
			requestTimes[player.UserId] = nil
			if player.Parent == Players and rejoinFailedRemote then
				rejoinFailedRemote:FireClient(player, "Rejoin timed out. Please retry.")
			end
		end)
		return true
	end
	Players.PlayerRemoving:Connect(function(player)
		requestTimes[player.UserId] = nil
		findRequestTimes[player.UserId] = nil
		pendingRejoins[player] = nil
	end)
end

return Service