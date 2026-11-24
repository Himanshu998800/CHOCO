local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)

local Service = {}
local SESSION_TTL = 3 * 24 * 60 * 60
local sessions = MemoryStoreService:GetHashMap("ChocoChaos_MatchSessions_v1")
local playerMatches = MemoryStoreService:GetHashMap("ChocoChaos_PlayerMatches_v1")
local requestTimes = {}
local heartbeatStarted = {}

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

local function findSession(userId)
	userId = positiveWhole(userId)
	if not userId then return nil, "Invalid player identity" end

	local ok, matchId = pcall(function() return playerMatches:GetAsync(tostring(userId)) end)
	if not ok or type(matchId) ~= "string" or matchId == "" or #matchId > 128 then
		return nil, "No recent match found"
	end

	local sessionOk, session = pcall(function() return sessions:GetAsync(matchId) end)
	if not sessionOk or type(session) ~= "table" or session.Closed then
		return nil, "Match is no longer available"
	end
	if type(session.UserIds) ~= "table" or not table.find(session.UserIds, userId) then
		return nil, "Player is not registered for this match"
	end

	local heartbeat = tonumber(session.LastHeartbeat)
	local placeId = positiveWhole(session.PlaceId)
	if type(session.ServerJobId) ~= "string" or session.ServerJobId == ""
		or not finiteNumber(heartbeat) or os.time() - heartbeat > 60
		or not placeId or type(session.AccessCode) ~= "string" or session.AccessCode == "" then
		return nil, "Match server is no longer available"
	end

	if session.EmptySince ~= nil then
		local emptySince = tonumber(session.EmptySince)
		if not finiteNumber(emptySince) or emptySince < 0 then
			return nil, "Match session data is invalid"
		end
		if os.time() - emptySince > Config.Matchmaking.RejoinEmptyServerSeconds then
			task.spawn(Service.CloseSession, matchId)
			return nil, "Rejoin window has expired"
		end
	end
	return session
end

function Service.CreateSession(matchId, accessCode, privateServerId, placeId, difficulty, mode, players)
	placeId = positiveWhole(placeId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128
		or type(accessCode) ~= "string" or accessCode == ""
		or type(privateServerId) ~= "string" or privateServerId == ""
		or not placeId or type(difficulty) ~= "string" or difficulty == "" or #difficulty > 32
		or type(mode) ~= "string" or mode == "" or #mode > 32
		or type(players) ~= "table" or #players < 1 or #players > 4 then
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
		MatchId = matchId, AccessCode = accessCode, PrivateServerId = privateServerId,
		PlaceId = placeId, Difficulty = difficulty, Mode = mode, UserIds = userIds,
		ActiveUserIds = {}, EmptySince = nil, Closed = false, CreatedAt = os.time(),
	}
	local ok, err = pcall(function() sessions:SetAsync(matchId, session, SESSION_TTL) end)
	if not ok then warn("[ChocoChaos] Could not create rejoin session:", err); return false end
	for _, userId in ipairs(userIds) do
		local mapped, mapError = pcall(function() playerMatches:SetAsync(tostring(userId), matchId, SESSION_TTL) end)
		if not mapped then
			warn("[ChocoChaos] Could not map player to match:", userId, mapError)
			Service.CloseSession(matchId)
			return false
		end
	end
	return true
end

function Service.MarkPlayerJoined(matchId, userId)
	userId = positiveWhole(userId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128 or not userId then
		return false
	end
	local accepted = false
	local ok, result = pcall(function()
		return sessions:UpdateAsync(matchId, function(old)
			if type(old) ~= "table" or old.Closed or type(old.UserIds) ~= "table"
				or not table.find(old.UserIds, userId) then
				return nil
			end
			if old.ServerJobId and old.ServerJobId ~= game.JobId then return nil end
			if old.ActiveUserIds ~= nil and type(old.ActiveUserIds) ~= "table" then return nil end
			old.ServerJobId = game.JobId
			old.ActiveUserIds = old.ActiveUserIds or {}
			if not table.find(old.ActiveUserIds, userId) then table.insert(old.ActiveUserIds, userId) end
			old.EmptySince = nil
			old.LastSeen = os.time()
			old.LastHeartbeat = os.time()
			accepted = true
			return old
		end, SESSION_TTL)
	end)
	if not ok then warn("[ChocoChaos] Could not mark match rejoin presence:", result); return false end
	if not accepted or result == nil then return false end
	if not heartbeatStarted[matchId] then
		heartbeatStarted[matchId] = true
		task.spawn(function()
			while true do
				task.wait(20)
				local alive = false
				local heartbeatOk = pcall(function()
					sessions:UpdateAsync(matchId, function(old)
						if type(old) ~= "table" or old.Closed or old.ServerJobId ~= game.JobId then return nil end
						old.LastHeartbeat = os.time()
						alive = true
						return old
					end, SESSION_TTL)
				end)
				if not heartbeatOk or not alive then break end
			end
			heartbeatStarted[matchId] = nil
		end)
	end
	return true
end

function Service.MarkPlayerLeft(matchId, userId, remainingUserIds)
	userId = positiveWhole(userId)
	if type(matchId) ~= "string" or matchId == "" or #matchId > 128
		or not userId or type(remainingUserIds) ~= "table" then
		return false
	end
	local ok, err = pcall(function()
		sessions:UpdateAsync(matchId, function(old)
			if type(old) ~= "table" or old.Closed or type(old.UserIds) ~= "table"
				or not table.find(old.UserIds, userId) then
				return nil
			end
			if old.ActiveUserIds ~= nil and type(old.ActiveUserIds) ~= "table" then return nil end

			local active, seen = {}, {}
			for _, id in ipairs(old.ActiveUserIds or {}) do
				local validId = positiveWhole(id)
				if not validId or seen[validId] then return nil end
				seen[validId] = true
				if validId ~= userId then table.insert(active, validId) end
			end
			old.ActiveUserIds = active
			if #active == 0 then old.EmptySince = os.time() else old.EmptySince = nil end
			old.LastSeen = os.time()
			return old
		end, SESSION_TTL)
	end)
	if not ok then warn("[ChocoChaos] Could not update empty match timer:", err) end
end

function Service.CloseSession(matchId)
	local ok, session = pcall(function()
		return sessions:UpdateAsync(matchId, function(old)
			if type(old) ~= "table" then return nil end
			old.Closed = true
			old.ClosedAt = os.time()
			return old
		end, SESSION_TTL)
	end)
	if not ok then warn("[ChocoChaos] Could not close match session:", session); return false end
	if type(session) == "table" then
		for _, userId in ipairs(session.UserIds or {}) do
			pcall(function()
				local mapped = playerMatches:GetAsync(tostring(userId))
				if mapped == matchId then playerMatches:RemoveAsync(tostring(userId)) end
			end)
		end
	end
	return true
end

function Service.GetPlayerSession(userId)
	return findSession(userId)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local findRemote = remotes:FindFirstChild("FindRejoinMatch") or Instance.new("RemoteFunction")
	findRemote.Name, findRemote.Parent = "FindRejoinMatch", remotes
	findRemote.OnServerInvoke = function(player)
		local session, message = findSession(player.UserId)
		if not session then return nil, message end
		return {
			Available = true, MatchId = session.MatchId, Difficulty = session.Difficulty, Mode = session.Mode,
			PlaceId = session.PlaceId,
			EmptySecondsRemaining = session.EmptySince and math.max(0, Config.Matchmaking.RejoinEmptyServerSeconds - (os.time() - session.EmptySince)) or nil,
		}
	end
	local rejoinRemote = remotes:FindFirstChild("RejoinMatch") or Instance.new("RemoteFunction")
	rejoinRemote.Name, rejoinRemote.Parent = "RejoinMatch", remotes
	rejoinRemote.OnServerInvoke = function(player)
		local now = os.clock()
		if requestTimes[player.UserId] and now - requestTimes[player.UserId] < 5 then return false, "Please wait before retrying" end
		requestTimes[player.UserId] = now
		local session, message = findSession(player.UserId)
		if not session then return false, message end
		local options = Instance.new("TeleportOptions")
		options.ReservedServerAccessCode = session.AccessCode
		options:SetTeleportData({Schema = "CHOCO_MATCH_V1", MatchId = session.MatchId, Difficulty = session.Difficulty, Mode = session.Mode, IsRejoin = true})
		local ok, err = pcall(function() TeleportService:TeleportAsync(session.PlaceId, {player}, options) end)
		if not ok then warn("[ChocoChaos] Rejoin teleport failed:", err); return false, "Could not rejoin. Try again." end
		return true
	end
	Players.PlayerRemoving:Connect(function(player) requestTimes[player.UserId] = nil end)
end

return Service