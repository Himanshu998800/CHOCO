local MemoryStoreService = game:GetService("MemoryStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.ChocoChaosShared.Config.DailySpinConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local cooldowns
local memoryStoreOk, memoryStoreResult = pcall(function()
	return MemoryStoreService:GetHashMap("ChocoChaos_DailySpinCooldowns_v2")
end)
if memoryStoreOk then
	cooldowns = memoryStoreResult
else
	warn("[ChocoChaos] Daily Spin cooldown storage could not be opened:", memoryStoreResult)
end

local wheelBusy = false
local wheelAngleDegrees = 0
local statusCache = {}
local statusRequestTimes = {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function positiveWhole(value)
	return finiteNumber(value) and value >= 1 and value == math.floor(value)
end

local function validPlayer(player)
	return typeof(player) == "Instance"
		and player:IsA("Player")
		and player.Parent == Players
		and positiveWhole(player.UserId)
end

local function validCooldown()
	return positiveWhole(Config.CooldownSeconds)
end

local function nearPavilion(player)
	if not validPlayer(player) then return false end
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local pavilion = lobby and lobby:FindFirstChild("Daily Spin Pavilion")
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not (pavilion and pavilion:IsA("Model") and humanoidRoot and humanoidRoot:IsA("BasePart")) then
		return false
	end
	local playerPosition = humanoidRoot.Position
	local pavilionPosition = pavilion:GetPivot().Position
	local function finiteVector(position)
		return typeof(position) == "Vector3"
			and finiteNumber(position.X) and finiteNumber(position.Y) and finiteNumber(position.Z)
	end
	if not finiteVector(playerPosition) or not finiteVector(pavilionPosition) then return false end
	local distance = (playerPosition - pavilionPosition).Magnitude
	return finiteNumber(distance) and distance <= 40
end

local function grantReward(_player, _reward)
	-- Permanent Choco Coins are match-end-only. No non-currency reward has
	-- been approved for Daily Spin yet, so fail closed without granting value.
	return false, "Daily Spin is paused until an approved non-currency reward is configured"
end

local function status(userId)
	if not cooldowns then return nil, "Daily Spin storage is unavailable in this server" end
	local ok, value = pcall(function()
		return cooldowns:GetAsync(tostring(userId))
	end)
	if not ok then return nil, "Daily Spin is temporarily unavailable" end
	local lastAt = type(value) == "table" and tonumber(value.At) or nil
	if not positiveWhole(lastAt) or not validCooldown() then lastAt = nil end
	local now = os.time()
	local remaining = lastAt and math.clamp(Config.CooldownSeconds - (now - lastAt), 0, Config.CooldownSeconds) or 0
	return {
		Ready = remaining <= 0,
		RemainingSeconds = remaining,
		RewardsConfigured = Config.BalanceApproved == true and Config.GrantImplementationReady == true and type(Config.Rewards) == "table" and #Config.Rewards > 0,
		CooldownSeconds = validCooldown() and Config.CooldownSeconds or 0,
	}
end

local function chooseReward()
	if type(Config.Rewards) ~= "table" then return nil end
	local eligible = {}
	local total = 0
	for index, reward in ipairs(Config.Rewards) do
		local weight = type(reward) == "table" and reward.Weight or nil
		local validId = type(reward) == "table"
			and type(reward.Id) == "string"
			and #reward.Id > 0
			and #reward.Id <= 64
		local validNonCurrencyType = type(reward) == "table"
			and type(reward.Type) == "string"
			and #reward.Type > 0
			and reward.Type ~= "Coins"
		if validId and validNonCurrencyType
			and finiteNumber(weight) and weight > 0 then
			local nextTotal = total + weight
			if finiteNumber(nextTotal) then
				total = nextTotal
				table.insert(eligible, {Reward = reward, Index = index, Weight = weight})
			else
				warn("[ChocoChaos] Daily Spin reward weights overflowed; skipping entry:", index)
			end
		end
	end
	if total <= 0 or #eligible == 0 then return nil end

	local roll = math.random() * total
	for _, entry in ipairs(eligible) do
		roll -= entry.Weight
		if roll <= 0 then return entry.Reward, entry.Index end
	end
	local last = eligible[#eligible]
	return last.Reward, last.Index
end

local function animateWorldWheel(rewardIndex)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local pavilion = lobby and lobby:FindFirstChild("Daily Spin Pavilion")
	local wheel = pavilion and pavilion:FindFirstChild("Choco Chaos Chocolate Wheel")
	local rotor = wheel and wheel:FindFirstChild("Rotating Prize Wheel")
	if not (rotor and rotor:IsA("Model") and rotor.PrimaryPart) then return end

	local count = #Config.Rewards
	if count < 1 then return end
	local degreesPerSlot = 360 / count
	local finalOffset = ((count - (rewardIndex - 1)) % count) * degreesPerSlot
	local start = rotor:GetPivot()
	local delta = (finalOffset - wheelAngleDegrees) % 360
	local spinDegrees = 360 * 5 + delta
	-- Tween a scalar angle rather than a CFrame: CFrame interpolation normalizes
	-- full turns, while this value preserves all five visible wheel rotations.
	local rotation = Instance.new("NumberValue")
	rotation.Value = 0
	local connection = rotation.Changed:Connect(function(degrees)
		if rotor.Parent then
			rotor:PivotTo(start * CFrame.Angles(0, 0, math.rad(degrees)))
		end
	end)
	local tween = TweenService:Create(
		rotation,
		TweenInfo.new(4.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{Value = spinDegrees}
	)
	tween:Play()
	tween.Completed:Wait()
	wheelAngleDegrees = finalOffset
	connection:Disconnect()
	rotation:Destroy()
end

function Service.GetStatus(player)
	if not validPlayer(player) then return nil, "Player is not available" end
	if Config.BalanceApproved ~= true or Config.GrantImplementationReady ~= true then return {Ready = false, RemainingSeconds = 0, RewardsConfigured = false, Disabled = true}, "Daily Spin reward implementation and owner approval are pending" end
	local now = os.clock()
	local cached = statusCache[player.UserId]
	if cached and now - cached.At < 2 then return table.clone(cached.Value) end
	if statusRequestTimes[player.UserId] and now - statusRequestTimes[player.UserId] < 1 then
		return cached and table.clone(cached.Value) or nil, "Please wait before refreshing Daily Spin status"
	end
	statusRequestTimes[player.UserId] = now
	local value, message = status(player.UserId)
	if value then statusCache[player.UserId] = {At = now, Value = value} end
	return value and table.clone(value) or nil, message
end

function Service.Spin(player)
	if not validPlayer(player) then return false, "Player is not available" end
	local match = MatchState.GetState()
	if type(match) == "table" and match.Active == true
		and table.find(MatchState.GetParticipants(), player) ~= nil then
		return false, "Daily Spin is available only in the lobby"
	end
	if Config.BalanceApproved ~= true or Config.GrantImplementationReady ~= true then return false, "Daily Spin reward implementation and owner approval are pending" end
	if not validCooldown() then return false, "Daily Spin cooldown is not configured correctly" end
	if wheelBusy then return false, "The chocolate wheel is already spinning. Try again in a moment." end
	if not nearPavilion(player) then return false, "Walk up to the Daily Spin Pavilion to spin." end
	local reward, rewardIndex = chooseReward()
	if not reward then return false, "Daily Spin rewards are not configured" end
	if not cooldowns then return false, "Daily Spin storage is unavailable in this server" end

	wheelBusy = true
	local now = os.time()
	local nonce = HttpService:GenerateGUID(false)
	local key = tostring(player.UserId)
	local ok, result = pcall(function()
		return cooldowns:UpdateAsync(key, function(old)
			local lastAt = type(old) == "table" and tonumber(old.At) or nil
			if positiveWhole(lastAt) and now - lastAt < Config.CooldownSeconds then return old end
			return {At = now, Nonce = nonce}
		end, Config.CooldownSeconds)
	end)
	if not ok then
		wheelBusy = false
		return false, "Daily Spin is temporarily unavailable"
	end
	if type(result) ~= "table" or result.Nonce ~= nonce then
		wheelBusy = false
		local current = status(player.UserId)
		return false, current and ("Next free spin in " .. tostring(current.RemainingSeconds) .. " seconds.") or "Daily Spin unavailable"
	end

	local granted, message = grantReward(player, reward)
	if granted then statusCache[player.UserId] = nil end
	if not granted then
		pcall(function()
			cooldowns:UpdateAsync(key, function(old)
				if type(old) == "table" and old.Nonce == nonce then return nil end
				return old
			end, Config.CooldownSeconds)
		end)
		wheelBusy = false
		return false, message
	end

	task.spawn(function()
		local animationOk, animationError = pcall(animateWorldWheel, rewardIndex)
		if not animationOk then warn("[ChocoChaos] World chocolate wheel animation failed:", animationError) end
		wheelBusy = false
	end)
	return true, message, reward.Id, rewardIndex
end

function Service.Init()
	Players.PlayerRemoving:Connect(function(player)
		statusCache[player.UserId] = nil
		statusRequestTimes[player.UserId] = nil
	end)
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name = name
		remote.Parent = remotes
		remote.OnServerInvoke = callback
	end
	bind("GetDailySpinStatus", Service.GetStatus)
	bind("SpinDailyReward", Service.Spin)
end

return Service
