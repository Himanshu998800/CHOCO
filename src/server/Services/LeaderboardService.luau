local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local BoardConfig = require(ReplicatedStorage.ChocoChaosShared.Config.LeaderboardConfig)

local Service = {}
local stores, nameCache, locks, pendingUpdates, requestTimes = {}, {}, {}, {}, {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function wholePositive(value)
	local number = tonumber(value)
	if not finiteNumber(number) or number < 1 or number ~= math.floor(number) then return nil end
	return number
end

local function getStore(key)
	for _, board in ipairs(BoardConfig) do
		if board.Key == key then
			if not stores[key] then
				stores[key] = DataStoreService:GetOrderedDataStore(Config.Leaderboards.StorePrefix .. key)
			end
			return stores[key]
		end
	end
	return nil
end

function Service.Record(player, key, amount, mode)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false, "Player is not connected"
	end
	local store, n = getStore(key), wholePositive(amount)
	if not store or not n or (mode ~= "best" and mode ~= "total") then
		return false, "Invalid leaderboard update"
	end
	local lock = player.UserId .. ":" .. key
	if locks[lock] then
		-- Zombie deaths and other events can arrive together. Queue same-key
		-- updates instead of dropping every event that overlaps a DataStore call.
		local pending = pendingUpdates[lock] or 0
		if mode == "best" then
			pendingUpdates[lock] = math.max(pending, n)
		else
			local total = pending + n
			if not finiteNumber(total) then return false, "Leaderboard update limit reached" end
			pendingUpdates[lock] = total
		end
		return true, "Queued"
	end

	locks[lock] = true
	local amountToWrite = n
	local ok, result
	repeat
		local writeAmount = amountToWrite
		ok, result = pcall(function()
			return store:UpdateAsync(tostring(player.UserId), function(old)
				old = tonumber(old)
				if not finiteNumber(old) or old < 0 then old = 0 end
				old = math.floor(old)
				if mode == "best" then return math.max(old, writeAmount) end
				local total = old + writeAmount
				if not finiteNumber(total) then error("Leaderboard total limit reached") end
				return total
			end)
		end)
		if not ok then break end
		amountToWrite = pendingUpdates[lock]
		pendingUpdates[lock] = nil
	until amountToWrite == nil
	locks[lock] = nil
	if not ok then
		pendingUpdates[lock] = nil
		warn("[ChocoChaos] Leaderboard write failed", key, result)
		return false, "Storage unavailable"
	end
	return true, result
end

-- Read one player's own lifetime record for the lobby profile panel.
function Service.GetValue(key, userId)
	local store = getStore(key)
	userId = wholePositive(userId)
	if not store or not userId then
		return nil, "Invalid leaderboard lookup"
	end
	local ok, result = pcall(function()
		return store:GetAsync(tostring(userId))
	end)
	if not ok then
		warn("[ChocoChaos] Personal leaderboard read failed", key, result)
		return nil, "Storage unavailable"
	end
	result = tonumber(result)
	if not finiteNumber(result) or result < 0 then return 0 end
	return math.floor(result)
end

local function username(userId)
	if nameCache[userId] then return nameCache[userId] end
	local online = Players:GetPlayerByUserId(userId)
	if online then
		nameCache[userId] = online.Name
		return online.Name
	end
	local ok, result = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	if ok and type(result) == "string" then
		nameCache[userId] = result
		return result
	end
	return "Player " .. userId
end

function Service.GetTop(key, limit)
	local store = getStore(key)
	if not store then return nil, "Unknown leaderboard" end
	limit = wholePositive(limit) or Config.Leaderboards.PageSize
	limit = math.clamp(limit, 1, 25)
	local ok, pages = pcall(function() return store:GetSortedAsync(false, limit) end)
	if not ok then
		warn("[ChocoChaos] Leaderboard read failed", key, pages)
		return nil, "Temporarily unavailable"
	end
	local rows = {}
	for rank, entry in ipairs(pages:GetCurrentPage()) do
		local userId = wholePositive(entry.key)
		local value = tonumber(entry.value)
		if userId then
			if not finiteNumber(value) or value < 0 then value = 0 end
			table.insert(rows, {Rank = rank, UserId = userId, Name = username(userId), Value = math.floor(value)})
		end
	end
	return rows
end

function Service.Init()
	local folder = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local remote = folder:FindFirstChild("GetLeaderboard")
	if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = "GetLeaderboard"
		remote.Parent = folder
	end
	remote.OnServerInvoke = function(player, key)
		if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
			return nil, "Invalid request"
		end
		if type(key) ~= "string" then return nil, "Invalid request" end
		local now = os.clock()
		local previous = requestTimes[player]
		if previous and now - previous < 2 then
			return nil, "Please wait before refreshing the leaderboard"
		end
		requestTimes[player] = now
		return Service.GetTop(key, Config.Leaderboards.PageSize)
	end
	Players.PlayerRemoving:Connect(function(player)
		requestTimes[player] = nil
	end)
end

return Service
