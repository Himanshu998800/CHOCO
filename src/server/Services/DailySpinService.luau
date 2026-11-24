local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Config = require(ReplicatedStorage.ChocoChaosShared.Config.DailySpinConfig)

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

local activeRewards = {}
local wheelBusy = false
local wheelAngleDegrees = 0
local function nearPavilion(player)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local pavilion = lobby and lobby:FindFirstChild("Daily Spin Pavilion")
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	return pavilion and humanoidRoot and (humanoidRoot.Position - pavilion:GetPivot().Position).Magnitude <= 40
end

local function applyHighlight(character, reward)
	if not character or not character.Parent or not reward then return end
	local old = character:FindFirstChild("ChocoDailyRewardGlow")
	if old then old:Destroy() end

	local highlight = Instance.new("Highlight")
	highlight.Name = "ChocoDailyRewardGlow"
	highlight.Adornee = character
	highlight.FillColor = reward.Color
	highlight.FillTransparency = 0.94
	highlight.OutlineColor = reward.Color
	highlight.OutlineTransparency = 0.12
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = character
end

local function setReward(player, reward)
	if type(reward) ~= "table" or reward.Type ~= "Cosmetic" or typeof(reward.Color) ~= "Color3" then
		return false, "This daily reward is not configured"
	end
	activeRewards[player] = reward
	player:SetAttribute("DailyCosmeticId", reward.Id)
	player:SetAttribute("DailyCosmeticName", reward.Name)
	player:SetAttribute("DailyCosmeticColor", reward.Color)
	applyHighlight(player.Character, reward)
	return true, "You won " .. reward.Name .. "! The lobby cosmetic lasts for this server session."
end

local function status(userId)
	if not cooldowns then return nil, "Daily Spin storage is unavailable in this server" end
	local ok, value = pcall(function()
		return cooldowns:GetAsync(tostring(userId))
	end)
	if not ok then return nil, "Daily Spin is temporarily unavailable" end
	local lastAt = type(value) == "table" and tonumber(value.At) or nil
	local remaining = lastAt and math.max(0, Config.CooldownSeconds - (os.time() - lastAt)) or 0
	return {
		Ready = remaining <= 0,
		RemainingSeconds = remaining,
		RewardsConfigured = #Config.Rewards > 0,
		CooldownSeconds = Config.CooldownSeconds,
	}
end

local function chooseReward()
	local total = 0
	for _, reward in ipairs(Config.Rewards) do
		if type(reward) == "table" and type(reward.Weight) == "number" and reward.Weight > 0 then
			total += reward.Weight
		end
	end
	if total <= 0 then return nil end

	local roll = math.random() * total
	for index, reward in ipairs(Config.Rewards) do
		if type(reward) == "table" and type(reward.Weight) == "number" and reward.Weight > 0 then
			roll -= reward.Weight
			if roll <= 0 then return reward, index end
		end
	end
	local lastIndex = #Config.Rewards
	return Config.Rewards[lastIndex], lastIndex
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
	return status(player.UserId)
end

function Service.Spin(player)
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
			if lastAt and now - lastAt < Config.CooldownSeconds then return old end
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

	local granted, message = setReward(player, reward)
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
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = remotes
		remote.OnServerInvoke = callback
	end
	bind("GetDailySpinStatus", Service.GetStatus)
	bind("SpinDailyReward", Service.Spin)

	local function watch(player)
		player.CharacterAdded:Connect(function(character)
			local reward = activeRewards[player]
			if reward then task.defer(applyHighlight, character, reward) end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do watch(player) end
	Players.PlayerRemoving:Connect(function(player)
		activeRewards[player] = nil
	end)
end

return Service
