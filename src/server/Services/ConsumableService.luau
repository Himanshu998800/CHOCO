local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.ConsumableConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local initialRespawnTime = Players.RespawnTime
local useLocks = {}
local reviveLocks = {}
local boostTokens = {}
local activeBoosts = {}
local inventoriesByUserId = {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function validItemDefinition(definition)
	if type(definition) ~= "table" then return false end
	if definition.Kind == "Heal" then
		return finiteNumber(definition.HealAmount) and definition.HealAmount > 0
	elseif definition.Kind == "HealOverTime" then
		return finiteNumber(definition.HealAmount) and definition.HealAmount > 0
			and finiteNumber(definition.Ticks) and definition.Ticks >= 1
			and definition.Ticks == math.floor(definition.Ticks)
			and finiteNumber(definition.Duration) and definition.Duration > 0
	elseif definition.Kind == "Speed" or definition.Kind == "Jump" or definition.Kind == "Damage" then
		return finiteNumber(definition.Multiplier) and definition.Multiplier > 1
			and finiteNumber(definition.Duration) and definition.Duration > 0
	elseif definition.Kind == "Revive" then
		return true
	end
	return false
end

local function isActive(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false
	end

	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then
		return false
	end

	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function validUserId(value)
	local userId = tonumber(value)
	if not finiteNumber(userId) or userId < 1 or userId ~= math.floor(userId) then return nil end
	return userId
end

local function attributeName(itemId)
	return "Consumable_" .. itemId
end

local function inventoryFor(player)
	local inventory = inventoriesByUserId[player.UserId]
	if not inventory then
		inventory = {}
		for itemId in pairs(Config.Items) do
			local stored = tonumber(player:GetAttribute(attributeName(itemId)))
			inventory[itemId] = finiteNumber(stored) and math.clamp(math.floor(stored), 0, Config.MaxStack) or 0
		end
		inventoriesByUserId[player.UserId] = inventory
	end
	return inventory
end

local function countOf(player, itemId)
	local inventory = inventoryFor(player)
	local count = tonumber(inventory[itemId])
	return finiteNumber(count) and math.clamp(math.floor(count), 0, Config.MaxStack) or 0
end

local function setCount(player, itemId, amount)
	local bounded = math.clamp(math.floor(amount), 0, Config.MaxStack)
	inventoryFor(player)[itemId] = bounded
	player:SetAttribute(attributeName(itemId), bounded)
end

function Service.Grant(player, itemId, amount)
	if Config.BalanceApproved ~= true then return false, "Consumable effects are awaiting owner approval" end
	if not isActive(player) then return false, "Player is not in an active match" end
	if type(itemId) ~= "string" or not Config.Items[itemId] then return false, "Unknown consumable" end
	if not validItemDefinition(Config.Items[itemId]) then return false, "Consumable effect is not configured" end
	amount = tonumber(amount)
	if not finiteNumber(amount) or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid item amount" end
	local before = countOf(player, itemId)
	local after = math.min(Config.MaxStack, before + amount)
	if after == before then return false, "Inventory stack is full" end
	setCount(player, itemId, after)
	return true, after
end

function Service.GetInventory(player)
	local inventory = {}
	if not isActive(player) then return inventory end
	for itemId in pairs(Config.Items) do inventory[itemId] = countOf(player, itemId) end
	return inventory
end

local function spend(player, itemId)
	local count = countOf(player, itemId)
	if count <= 0 then return false end
	setCount(player, itemId, count - 1)
	return true
end

local function restore(player, itemId)
	if isActive(player) then setCount(player, itemId, countOf(player, itemId) + 1) end
end

local function applyHeal(player, humanoid, amount)
	if humanoid.Parent == nil or humanoid.Health <= 0 or not finiteNumber(amount) or amount <= 0 then return false end
	if not finiteNumber(humanoid.MaxHealth) or humanoid.Health >= humanoid.MaxHealth then return false end
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
	return true
end

local function applyTimedBoost(player, humanoid, itemId, definition)
	local character = humanoid.Parent
	local tokenKey = tostring(player.UserId) .. ":" .. itemId
	boostTokens[tokenKey] = (boostTokens[tokenKey] or 0) + 1
	local token = boostTokens[tokenKey]
	activeBoosts[tokenKey] = {Player = player, Humanoid = humanoid, Character = character, Kind = definition.Kind}

	if definition.Kind == "Speed" then
		local baseline = tonumber(humanoid:GetAttribute("ChocoBaseWalkSpeed")) or humanoid.WalkSpeed
		humanoid:SetAttribute("ChocoBaseWalkSpeed", baseline)
		humanoid.WalkSpeed = baseline * definition.Multiplier
		player:SetAttribute("ChocoSpeedBoostActive", true)
	elseif definition.Kind == "Jump" then
		if humanoid.UseJumpPower then
			local baseline = tonumber(humanoid:GetAttribute("ChocoBaseJumpPower")) or humanoid.JumpPower
			humanoid:SetAttribute("ChocoBaseJumpPower", baseline)
			humanoid.JumpPower = baseline * definition.Multiplier
		else
			local baseline = tonumber(humanoid:GetAttribute("ChocoBaseJumpHeight")) or humanoid.JumpHeight
			humanoid:SetAttribute("ChocoBaseJumpHeight", baseline)
			humanoid.JumpHeight = baseline * definition.Multiplier
		end
		player:SetAttribute("ChocoJumpBoostActive", true)
	elseif definition.Kind == "Damage" then
		player:SetAttribute("ChocoDamageBoostUntil", os.clock() + definition.Duration)
		player:SetAttribute("ChocoDamageBoostMultiplier", definition.Multiplier)
		player:SetAttribute("ChocoDamageBoostActive", true)
	end

	local function expireBoost()
		if boostTokens[tokenKey] ~= token then return end
		boostTokens[tokenKey] = token + 1
		activeBoosts[tokenKey] = nil
		if humanoid.Parent == character then
			if definition.Kind == "Speed" then
				humanoid.WalkSpeed = tonumber(humanoid:GetAttribute("ChocoBaseWalkSpeed")) or 16
				humanoid:SetAttribute("ChocoBaseWalkSpeed", nil)
			elseif definition.Kind == "Jump" then
				if humanoid.UseJumpPower then
					humanoid.JumpPower = tonumber(humanoid:GetAttribute("ChocoBaseJumpPower")) or 50
					humanoid:SetAttribute("ChocoBaseJumpPower", nil)
				else
					humanoid.JumpHeight = tonumber(humanoid:GetAttribute("ChocoBaseJumpHeight")) or 7.2
					humanoid:SetAttribute("ChocoBaseJumpHeight", nil)
				end
			end
		end
		if player.Parent then
			if definition.Kind == "Speed" then player:SetAttribute("ChocoSpeedBoostActive", false)
			elseif definition.Kind == "Jump" then player:SetAttribute("ChocoJumpBoostActive", false)
			elseif definition.Kind == "Damage" then
				player:SetAttribute("ChocoDamageBoostUntil", 0)
				player:SetAttribute("ChocoDamageBoostMultiplier", 1)
				player:SetAttribute("ChocoDamageBoostActive", false)
			end
		end
	end

	task.delay(definition.Duration, expireBoost)
	humanoid.Died:Once(expireBoost)
end

local function reviveNearby(player, targetUserId)
	local userId = validUserId(targetUserId)
	if not userId then return false, "Choose a valid teammate" end
	local target = Players:GetPlayerByUserId(userId)
	if not target or target == player or not isActive(target) then return false, "Choose an eliminated teammate" end
	if reviveLocks[userId] then return false, "That teammate is already being revived" end

	-- A per-target lock prevents two different teammates from concurrently
	-- loading a new character for the same eliminated player.
	reviveLocks[userId] = true
	local ok, success, message = pcall(function()
		local sourceCharacter = player.Character
		local sourceRoot = sourceCharacter and sourceCharacter:FindFirstChild("HumanoidRootPart")
		local sourceHumanoid = sourceCharacter and sourceCharacter:FindFirstChildOfClass("Humanoid")
		local targetCharacter = target.Character
		local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
		local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
		if not sourceRoot or not sourceRoot:IsA("BasePart") or not sourceHumanoid or sourceHumanoid.Health <= 0 then
			return false, "You must be alive to revive a teammate"
		end
		if not targetHumanoid or targetHumanoid.Health > 0 or not targetRoot or not targetRoot:IsA("BasePart") then
			return false, "That teammate is not eliminated"
		end
		if not finiteNumber(sourceRoot.Position.X) or not finiteNumber(sourceRoot.Position.Y) or not finiteNumber(sourceRoot.Position.Z)
			or not finiteNumber(targetRoot.Position.X) or not finiteNumber(targetRoot.Position.Y) or not finiteNumber(targetRoot.Position.Z)
			or (sourceRoot.Position - targetRoot.Position).Magnitude > 16 then
			return false, "Move closer to your teammate"
		end
		local loadOk, loadError = pcall(function() target:LoadCharacterAsync() end)
		if not loadOk then
			warn("[CHOCO] Revival failed to load character:", loadError)
			return false, "Revival could not complete"
		end
		local deadline = os.clock() + 8
		while target.Parent and not target.Character and os.clock() < deadline do task.wait(0.1) end
		if not isActive(player) or not isActive(target) then return false, "The match ended before revival completed" end
		local revivedCharacter = target.Character
		if not revivedCharacter then return false, "Revived character did not finish loading" end
		local revivedHumanoid = revivedCharacter:FindFirstChildOfClass("Humanoid") or revivedCharacter:WaitForChild("Humanoid", 6)
		if not revivedHumanoid then return false, "Revived character did not finish loading" end
		local revivedRoot = revivedCharacter:FindFirstChild("HumanoidRootPart") or revivedCharacter:WaitForChild("HumanoidRootPart", 6)
		if revivedRoot and sourceRoot.Parent and sourceHumanoid.Health > 0 then
			revivedCharacter:PivotTo(sourceRoot.CFrame * CFrame.new(4, 0, 0))
		end
		revivedHumanoid.Health = math.max(1, revivedHumanoid.MaxHealth * 0.5)
		return true, target.DisplayName .. " revived"
	end)
	reviveLocks[userId] = nil
	if not ok then
		warn("[CHOCO] Revival handler failed unexpectedly:", success)
		return false, "Revival could not complete"
	end
	return success, message
end

function Service.Use(player, itemId, targetUserId)
	if Config.BalanceApproved ~= true then return false, "Consumable effects are awaiting owner approval" end
	if not isActive(player) then return false, "You are not in an active match" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 or not Config.Items[itemId] then return false, "Unknown consumable" end
	if useLocks[player] then return false, "Wait a moment before using another item" end
	local definition = Config.Items[itemId]
	if not validItemDefinition(definition) then return false, "Consumable effect is not configured" end
	if countOf(player, itemId) <= 0 then return false, "You do not have this item" end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return false, "You must be alive to use this item" end
	if definition.Kind == "Heal" or definition.Kind == "HealOverTime" then
		if humanoid.Health >= humanoid.MaxHealth then return false, "Your health is already full" end
	elseif definition.Kind == "Speed" or definition.Kind == "Jump" or definition.Kind == "Damage" then
		if definition.Kind == "Speed" and humanoid.WalkSpeed >= (tonumber(humanoid:GetAttribute("ChocoBaseWalkSpeed")) or humanoid.WalkSpeed) * definition.Multiplier then return false, "Speed boost is already active" end
		if definition.Kind == "Jump" then
			if humanoid.UseJumpPower and humanoid.JumpPower >= (tonumber(humanoid:GetAttribute("ChocoBaseJumpPower")) or humanoid.JumpPower) * definition.Multiplier then return false, "Jump boost is already active" end
			if not humanoid.UseJumpPower and humanoid.JumpHeight >= (tonumber(humanoid:GetAttribute("ChocoBaseJumpHeight")) or humanoid.JumpHeight) * definition.Multiplier then return false, "Jump boost is already active" end
		end
		if definition.Kind == "Damage" and (tonumber(player:GetAttribute("ChocoDamageBoostUntil")) or 0) > os.clock() then return false, "Damage boost is already active" end
	elseif definition.Kind == "Revive" then
		local targetId = validUserId(targetUserId)
		local target = targetId and Players:GetPlayerByUserId(targetId)
		local targetHumanoid = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		if not target or target == player or not isActive(target) or not targetHumanoid or targetHumanoid.Health > 0 then return false, "No eliminated teammate selected" end
	end

	useLocks[player] = true
	if not spend(player, itemId) then useLocks[player] = nil; return false, "Item unavailable" end
	local success, message = false, "Item could not be used"
	if definition.Kind == "Heal" then
		success = applyHeal(player, humanoid, definition.HealAmount)
		message = success and (definition.Name .. " used") or "Healing failed"
	elseif definition.Kind == "HealOverTime" then
		success = true
		message = definition.Name .. " applied"
		local ticks = math.max(1, math.floor(definition.Ticks or 1))
		local perTick = definition.HealAmount / ticks
		task.spawn(function()
			for _ = 1, ticks do
				task.wait((definition.Duration or ticks) / ticks)
				if not isActive(player) then break end
				if humanoid.Parent == character and humanoid.Health > 0 then applyHeal(player, humanoid, perTick) else break end
			end
		end)
	elseif definition.Kind == "Speed" or definition.Kind == "Jump" or definition.Kind == "Damage" then
		applyTimedBoost(player, humanoid, itemId, definition)
		success, message = true, definition.Name .. " activated"
	elseif definition.Kind == "Revive" then
		local ok, revived, result = pcall(reviveNearby, player, targetUserId)
		if ok then success, message = revived, result
		else
			warn("[CHOCO] Revival handler failed:", revived)
			success, message = false, "Revival could not complete"
		end
	end
	if not success then restore(player, itemId) end
	useLocks[player] = nil
	return success, message
end

local function clearPlayerBoosts(player)
	for tokenKey, boost in pairs(activeBoosts) do
		if boost.Player == player then
			boostTokens[tokenKey] = (boostTokens[tokenKey] or 0) + 1
			local humanoid = boost.Humanoid
			if humanoid and humanoid.Parent == boost.Character then
				if boost.Kind == "Speed" then
					humanoid.WalkSpeed = tonumber(humanoid:GetAttribute("ChocoBaseWalkSpeed")) or 16
					humanoid:SetAttribute("ChocoBaseWalkSpeed", nil)
				elseif boost.Kind == "Jump" then
					if humanoid.UseJumpPower then
						humanoid.JumpPower = tonumber(humanoid:GetAttribute("ChocoBaseJumpPower")) or 50
						humanoid:SetAttribute("ChocoBaseJumpPower", nil)
					else
						humanoid.JumpHeight = tonumber(humanoid:GetAttribute("ChocoBaseJumpHeight")) or 7.2
						humanoid:SetAttribute("ChocoBaseJumpHeight", nil)
					end
				end
			end
			activeBoosts[tokenKey] = nil
		end
	end
	player:SetAttribute("ChocoDamageBoostUntil", 0)
	player:SetAttribute("ChocoDamageBoostMultiplier", 1)
	player:SetAttribute("ChocoSpeedBoostActive", false)
	player:SetAttribute("ChocoJumpBoostActive", false)
	player:SetAttribute("ChocoDamageBoostActive", false)
end

function Service.Init()
	local function enableMatchRespawnWindow()
		Players.RespawnTime = 20 -- leaves a short, readable window for a teammate revival
	end
	local function restoreDefaultRespawnTime()
		Players.RespawnTime = initialRespawnTime
	end
	MatchState.MatchStarted:Connect(enableMatchRespawnWindow)
	MatchState.MatchEnded:Connect(restoreDefaultRespawnTime)
	local currentMatch = MatchState.GetState()
	if type(currentMatch) == "table" and currentMatch.Active == true then
		enableMatchRespawnWindow()
	end

	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local remote = remotes:FindFirstChild("UseConsumable")
	if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
	if not remote then remote = Instance.new("RemoteFunction") end
	remote.Name, remote.Parent = "UseConsumable", remotes
	remote.OnServerInvoke = Service.Use
	local function initialize(player)
		local inventory = inventoriesByUserId[player.UserId]
		if inventory then
			for itemId in pairs(Config.Items) do setCount(player, itemId, inventory[itemId] or 0) end
		elseif isActive(player) then
			inventory = inventoryFor(player)
			for itemId in pairs(Config.Items) do setCount(player, itemId, inventory[itemId] or 0) end
		else
			for itemId in pairs(Config.Items) do
				if player:GetAttribute(attributeName(itemId)) == nil then player:SetAttribute(attributeName(itemId), 0) end
			end
		end
		if player:GetAttribute("ChocoDamageBoostUntil") == nil then player:SetAttribute("ChocoDamageBoostUntil", 0) end
		if player:GetAttribute("ChocoDamageBoostMultiplier") == nil then player:SetAttribute("ChocoDamageBoostMultiplier", 1) end
		for _, name in ipairs({"ChocoSpeedBoostActive", "ChocoJumpBoostActive", "ChocoDamageBoostActive"}) do
			if player:GetAttribute(name) == nil then player:SetAttribute(name, false) end
		end
	end
	Players.PlayerAdded:Connect(initialize)
	MatchState.PlayerJoined:Connect(initialize)
	for _, player in ipairs(Players:GetPlayers()) do initialize(player) end
	Players.PlayerRemoving:Connect(function(player)
		useLocks[player] = nil
		clearPlayerBoosts(player)
		for key in pairs(boostTokens) do
			if string.sub(key, 1, #tostring(player.UserId) + 1) == tostring(player.UserId) .. ":" then boostTokens[key] = nil end
		end
	end)
	MatchState.MatchEnded:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			for itemId in pairs(Config.Items) do setCount(player, itemId, 0) end
			clearPlayerBoosts(player)
		end
		table.clear(inventoriesByUserId)
	end)
end

return Service
