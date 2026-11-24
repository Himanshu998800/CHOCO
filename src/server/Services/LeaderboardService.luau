local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local BoardConfig = require(ReplicatedStorage.ChocoChaosShared.Config.LeaderboardConfig)

local Service = {}
local stores, nameCache, locks = {}, {}, {}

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
	local store, n = getStore(key), tonumber(amount)
	if not store or not n or n <= 0 or n ~= math.floor(n) then
		return false, "Invalid leaderboard update"
	end
	local lock = player.UserId .. ":" .. key
	if locks[lock] then return false, "Update already running" end
	locks[lock] = true
	local ok, result = pcall(function()
		return store:UpdateAsync(tostring(player.UserId), function(old)
			old = tonumber(old) or 0
			return mode == "best" and math.max(old, n) or old + n
		end)
	end)
	locks[lock] = nil
	if not ok then
		warn("[ChocoChaos] Leaderboard write failed", key, result)
		return false, "Storage unavailable"
	end
	return true, result
end

-- Read one player's own lifetime record for the lobby profile panel.
function Service.GetValue(key, userId)
	local store = getStore(key)
	userId = tonumber(userId)
	if not store or not userId or userId < 1 or userId ~= math.floor(userId) then
		return nil, "Invalid leaderboard lookup"
	end
	local ok, result = pcall(function()
		return store:GetAsync(tostring(userId))
	end)
	if not ok then
		warn("[ChocoChaos] Personal leaderboard read failed", key, result)
		return nil, "Storage unavailable"
	end
	return math.max(0, math.floor(tonumber(result) or 0))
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
	limit = math.clamp(math.floor(tonumber(limit) or Config.Leaderboards.PageSize), 1, 25)
	local ok, pages = pcall(function() return store:GetSortedAsync(false, limit) end)
	if not ok then
		warn("[ChocoChaos] Leaderboard read failed", key, pages)
		return nil, "Temporarily unavailable"
	end
	local rows = {}
	for rank, entry in ipairs(pages:GetCurrentPage()) do
		local userId = tonumber(entry.key)
		if userId then
			table.insert(rows, {Rank = rank, UserId = userId, Name = username(userId), Value = tonumber(entry.value) or 0})
		end
	end
	return rows
end

function Service.Init()
	local folder = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local remote = folder:FindFirstChild("GetLeaderboard")
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = "GetLeaderboard"
		remote.Parent = folder
	end
	remote.OnServerInvoke = function(player, key)
		if type(key) ~= "string" then return nil, "Invalid request" end
		return Service.GetTop(key, Config.Leaderboards.PageSize)
	end
end

return Service
