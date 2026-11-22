local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.DailySpinConfig)
local GameConfig = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local cooldowns = MemoryStoreService:GetHashMap("ChocoChaos_DailySpinCooldowns_v1")
local function nearPavilion(player)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local pavilion = lobby and lobby:FindFirstChild("Daily Spin Pavilion")
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	return pavilion and humanoidRoot and (humanoidRoot.Position - pavilion:GetPivot().Position).Magnitude <= 35
end
local function status(userId)
	local ok, value = pcall(function() return cooldowns:GetAsync(tostring(userId)) end)
	if not ok then return nil, "Daily Spin is temporarily unavailable" end
	local lastAt = type(value) == "table" and tonumber(value.At) or nil
	local remaining = lastAt and math.max(0, Config.CooldownSeconds - (os.time() - lastAt)) or 0
	return {Ready = remaining <= 0, RemainingSeconds = remaining, RewardsConfigured = #Config.Rewards > 0}
end
local function chooseReward()
	local total = 0
	for _, reward in ipairs(Config.Rewards) do
		if type(reward) == "table" and type(reward.Weight) == "number" and reward.Weight > 0 then total += reward.Weight end
	end
	if total <= 0 then return nil end
	local roll = math.random() * total
	for _, reward in ipairs(Config.Rewards) do
		if type(reward) == "table" and type(reward.Weight) == "number" and reward.Weight > 0 then
			roll -= reward.Weight
			if roll <= 0 then return reward end
		end
	end
	return nil
end
local function grant(player, reward)
	if reward.Type == "ChocoCoins" and type(reward.Amount) == "number" and reward.Amount > 0 and reward.Amount == math.floor(reward.Amount) then
		local ok, result = Data.AddChocoCoins(player, reward.Amount)
		return ok, ok and ("You won " .. reward.Amount .. " Choco Coins") or result
	elseif reward.Type == "Character" and type(reward.CharacterId) == "string" and GameConfig.ApprovedCharacters[reward.CharacterId] then
		if Data.OwnsCharacter(player, reward.CharacterId) then return false, "You already own this character" end
		local ok, result = Data.RecordPurchasedCharacter(player, reward.CharacterId)
		return ok, ok and ("You unlocked " .. reward.CharacterId) or result
	end
	return false, "Daily Spin reward is not configured"
end

function Service.GetStatus(player)
	return status(player.UserId)
end
function Service.Spin(player)
	if not nearPavilion(player) then return false, "Go to the Daily Spin Pavilion" end
	local reward = chooseReward()
	if not reward then return false, "Daily Spin rewards are not configured yet" end
	local now = os.time()
	local nonce = game:GetService("HttpService"):GenerateGUID(false)
	local key = tostring(player.UserId)
	local ok, result = pcall(function()
		return cooldowns:UpdateAsync(key, function(old)
			local lastAt = type(old) == "table" and tonumber(old.At) or nil
			if lastAt and now - lastAt < Config.CooldownSeconds then return old end
			return {At = now, Nonce = nonce}
		end, Config.CooldownSeconds)
	end)
	if not ok then return false, "Daily Spin is temporarily unavailable" end
	if type(result) ~= "table" or result.Nonce ~= nonce then
		local current = status(player.UserId)
		return false, current and ("Come back in " .. current.RemainingSeconds .. " seconds") or "Daily Spin unavailable"
	end
	local granted, message = grant(player, reward)
	if not granted then
		pcall(function()
			cooldowns:UpdateAsync(key, function(old)
				if type(old) == "table" and old.Nonce == nonce then return nil end
				return old
			end, Config.CooldownSeconds)
		end)
		return false, message
	end
	return true, message
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetDailySpinStatus", Service.GetStatus)
	bind("SpinDailyReward", Service.Spin)
end
return Service