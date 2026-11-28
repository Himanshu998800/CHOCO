local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local Config = require(game:GetService("ReplicatedStorage").ChocoChaosShared.Config.GameConfig)
local Stats = require(script.Parent.PlayerStatsService)

local Service = {}
local store = DataStoreService:GetDataStore(Config.Data.ProfileStoreName)
local profiles, saving, loading, departed = {}, {}, {}, {}
local closing = false

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function nonNegativeWhole(value)
	value = tonumber(value)
	if not finiteNumber(value) or value < 0 then return 0 end
	return math.floor(value)
end

local function normalize(raw)
	raw = type(raw) == "table" and raw or {}
	local data = type(raw.Data) == "table" and raw.Data or raw
	local characters = {}
	for _, id in ipairs(type(data.PurchasedCharacters) == "table" and data.PurchasedCharacters or {}) do
		if type(id) == "string" and Config.ApprovedCharacters[id] and not table.find(characters, id) then
			table.insert(characters, id)
		end
	end
	return {
		ChocoCoins = nonNegativeWhole(data.ChocoCoins),
		BestDaysSurvived = nonNegativeWhole(data.BestDaysSurvived),
		PurchasedCharacters = characters,
	}
end

local function ownsSession(meta)
	return type(meta) == "table" and meta.SessionJobId == game.JobId
end

local function loadProfile(player)
	local key = "Player_" .. player.UserId
	for attempt = 1, Config.Data.ProfileLoadAttempts do
		local acquired = false
		local ok, result = pcall(function()
			return store:UpdateAsync(key, function(old)
				local now = os.time()
				old = type(old) == "table" and old or {}
				local meta = type(old.Meta) == "table" and old.Meta or {}
				local expiresAt = tonumber(meta.SessionExpiresAt)
				local expired = not finiteNumber(expiresAt) or expiresAt <= now
				if meta.SessionJobId and meta.SessionJobId ~= game.JobId and not expired then return nil end
				acquired = true
				return {SchemaVersion = Config.Data.ProfileSchemaVersion, Data = normalize(old), Meta = {SessionJobId = game.JobId, SessionExpiresAt = now + Config.Data.SessionLockSeconds}}
			end)
		end)
		if ok and acquired and result then
			-- PlayerRemoving can run while the yielding DataStore request is in flight.
			-- Do not attach a profile to a departed Player or strand its session lock.
			if player.Parent ~= Players then
				local released, releaseError = pcall(function()
					store:UpdateAsync(key, function(old)
						if type(old) ~= "table" or not ownsSession(old.Meta) then return nil end
						old.Meta = {SessionJobId = nil, SessionExpiresAt = 0}
						return old
					end)
				end)
				if not released then
					warn("[ChocoChaos] Could not release departed player's profile lock", player.UserId, releaseError)
				end
				return false
			end
			profiles[player] = normalize(result)
			player:SetAttribute("ChocoCoins", profiles[player].ChocoCoins)
			player:SetAttribute("BestDaysSurvived", profiles[player].BestDaysSurvived)
			player:SetAttribute("ProfileLoaded", true)
			return true
		end
		if not ok then warn("[ChocoChaos] Profile load failed", player.UserId, result) end
		if player.Parent ~= Players then return false end
		task.wait(math.min(attempt * 2, 10))
	end
	player:SetAttribute("ProfileLoadFailed", true)
	warn("[ChocoChaos] Profile lock/load unavailable for", player.UserId)
	return false
end


local flushPriorProfile

-- PlayerAdded and the startup GetPlayers() sweep can both observe the same
-- joining Player. Serialize profile acquisition so a slower duplicate load
-- cannot overwrite a profile that has already been used by gameplay.
local function load(player)
	if not player or player.Parent ~= Players or loading[player] or profiles[player] then return false end
	loading[player] = true
	local ok, result = pcall(function()
		if not flushPriorProfile(player) then
			if player.Parent == Players then player:SetAttribute("ProfileLoadFailed", true) end
			warn("[ChocoChaos] Previous session data is still waiting to save; refusing overlapping profile load", player.UserId)
			return false
		end
		return loadProfile(player)
	end)
	loading[player] = nil
	if not ok then
		warn("[ChocoChaos] Unexpected profile load error", player.UserId, result)
		if player.Parent == Players then
			-- Match-result settlement waits on this explicit terminal state;
			-- otherwise an unexpected exception leaves it polling for 45 seconds.
			player:SetAttribute("ProfileLoadFailed", true)
		end
		return false
	end
	return result
end

local function save(player, releaseLock)
	local profile = profiles[player]
	if not profile or saving[player] then return false end
	saving[player] = true
	local snapshot = {ChocoCoins = profile.ChocoCoins, BestDaysSurvived = profile.BestDaysSurvived, PurchasedCharacters = table.clone(profile.PurchasedCharacters)}
	-- A departed player's retained in-memory profile must be flushed and have
	-- its lease released by the next successful autosave as well.
	local shouldReleaseLock = releaseLock == true or departed[player] == true
	local ok, result = pcall(function()
		return store:UpdateAsync("Player_" .. player.UserId, function(old)
			local now = os.time()
			old = type(old) == "table" and old or {}
			if not ownsSession(old.Meta) then return nil end
			return {SchemaVersion = Config.Data.ProfileSchemaVersion, Data = snapshot, Meta = shouldReleaseLock and {SessionJobId = nil, SessionExpiresAt = 0} or {SessionJobId = game.JobId, SessionExpiresAt = now + Config.Data.SessionLockSeconds}}
		end)
	end)
	saving[player] = nil
	if not ok then
		-- Keep the cached profile after a transient failure. A departed player's
		-- autosave worker can retry it and release the lease after a later success.
		warn("[ChocoChaos] Profile save failed", player.UserId, result)
		return false
	end
	if result == nil then
		-- UpdateAsync returned nil because this server no longer owns the
		-- session lock. Keeping this cache writable would let the player earn
		-- permanent currency that this server can no longer safely persist.
		profiles[player] = nil
		departed[player] = nil
		if player.Parent == Players then
			player:SetAttribute("ProfileLoaded", false)
			player:SetAttribute("ProfileSessionLost", true)
			player:SetAttribute("ChocoCoins", nil)
			player:SetAttribute("BestDaysSurvived", nil)
		end
		warn("[ChocoChaos] Profile session ownership was lost; disabled further profile writes for", player.UserId)
		return false
	end
	if departed[player] then
		profiles[player] = nil
		departed[player] = nil
	end
	return true
end


-- A rapid same-server rejoin must not load an older DataStore snapshot while
-- the departed Player instance still has unsaved changes in this server cache.
flushPriorProfile = function(player)
	local deadline = os.clock() + 15
	for attempt = 1, 3 do
		local priorPlayer
		for candidate in pairs(departed) do
			-- The joining Player itself can become departed while this load is
			-- waiting. Only a different, older Player instance is a prior session.
			if candidate ~= player and candidate.UserId == player.UserId then
				priorPlayer = candidate
				break
			end
		end
		if not priorPlayer then return true end
		if loading[priorPlayer] then
			while loading[priorPlayer] and os.clock() < deadline do task.wait(0.1) end
		elseif profiles[priorPlayer] then
			while saving[priorPlayer] and os.clock() < deadline do task.wait(0.1) end
			if not profiles[priorPlayer] then
				departed[priorPlayer] = nil
			elseif save(priorPlayer, true) then
				return true
			end
			if os.clock() + attempt * 2 < deadline then task.wait(attempt * 2) end
		else
			departed[priorPlayer] = nil
		end
		if os.clock() >= deadline then break end
	end
	for candidate in pairs(departed) do
		if candidate.UserId == player.UserId then return false end
	end
	return true
end

function Service.GetProfile(player) return profiles[player] end
function Service.RecordDaysSurvived(player, day)
	local profile = profiles[player]
	day = tonumber(day)
	if not profile or not finiteNumber(day) or day < 1 or day ~= math.floor(day) then return false, "Profile unavailable or invalid day" end
	if day > profile.BestDaysSurvived then
		profile.BestDaysSurvived = day
		player:SetAttribute("BestDaysSurvived", day)
	end
	-- The profile is the authoritative best-day record. Do not yield the
	-- settlement path on the secondary OrderedDataStore leaderboard write.
	task.spawn(Stats.RecordDaysSurvived, player, day)
	return true, profile.BestDaysSurvived
end
function Service.GetChocoCoins(player) local p = profiles[player]; return p and p.ChocoCoins end
function Service.AddChocoCoins(player, amount, recordEarned)
	local p = profiles[player]; amount = tonumber(amount)
	if not p or not finiteNumber(amount) or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid award or profile not loaded" end
	local newBalance = p.ChocoCoins + amount
	if not finiteNumber(newBalance) or newBalance ~= math.floor(newBalance) then return false, "Choco Coin balance limit reached" end
	p.ChocoCoins = newBalance
	player:SetAttribute("ChocoCoins", p.ChocoCoins)
	if recordEarned ~= false then task.spawn(Stats.RecordChocoCoinsEarned, player, amount) end
	return true, p.ChocoCoins
end
function Service.TrySpendChocoCoins(player, amount)
	local p = profiles[player]; amount = tonumber(amount)
	if not p or not finiteNumber(amount) or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid amount or profile not loaded" end
	if p.ChocoCoins < amount then return false, "Not enough Choco Coins" end
	p.ChocoCoins -= amount
	player:SetAttribute("ChocoCoins", p.ChocoCoins)
	return true, p.ChocoCoins
end
function Service.OwnsCharacter(player, id)
	local p = profiles[player]
	return p ~= nil and table.find(p.PurchasedCharacters, id) ~= nil
end
function Service.RecordPurchasedCharacter(player, id)
	local p = profiles[player]
	if not p or type(id) ~= "string" or not Config.ApprovedCharacters[id] then return false, "Unknown character or profile not loaded" end
	-- The first owned-character entry is the saved appearance preference.
	-- A newly purchased character becomes the default selection on this account.
	if table.find(p.PurchasedCharacters, id) then return true, "Already owned" end
	table.insert(p.PurchasedCharacters, 1, id)
	return true
end
function Service.SetPreferredCharacter(player, id)
	local p = profiles[player]
	if not p or type(id) ~= "string" or not Config.ApprovedCharacters[id] then
		return false, "Unknown character or profile not loaded"
	end
	local index = table.find(p.PurchasedCharacters, id)
	if not index then return false, "Character is not owned" end
	if index ~= 1 then
		table.remove(p.PurchasedCharacters, index)
		table.insert(p.PurchasedCharacters, 1, id)
	end
	return true
end
function Service.Init()
	Players.PlayerAdded:Connect(load)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(load, player) end
	Players.PlayerRemoving:Connect(function(player)
		departed[player] = true
		-- A disconnect can race the initial DataStore load before a profile is
		-- attached. Wait for that load to either release its lease or publish a
		-- profile before deciding there is nothing left to flush.
		while loading[player] or saving[player] do task.wait(0.1) end
		local saved = false
		for attempt = 1, 3 do
			if not profiles[player] then break end
			if save(player, true) then
				saved = true
				break
			end
			if profiles[player] then task.wait(attempt * 2) end
		end
		if not saved and profiles[player] then
			-- Do not discard unsaved progress. The regular autosave loop keeps
			-- retrying this departed profile and releases its session lock on success.
			warn("[ChocoChaos] Retaining departed profile for autosave recovery", player.UserId)
		elseif not profiles[player] then
			-- The load may have been cancelled while its DataStore request was
			-- in flight, or the session lease may already have been lost.
			departed[player] = nil
		end
	end)
	task.spawn(function()
		while not closing do
			task.wait(Config.Data.AutosaveSeconds)
			for player in pairs(profiles) do task.spawn(save, player, false) end
		end
	end)
	game:BindToClose(function()
		closing = true
		local pending = 0
		local deadline = os.clock() + 25
		for player in pairs(profiles) do
			pending += 1
			task.spawn(function()
				while saving[player] and os.clock() < deadline do task.wait(0.1) end
				local saved = false
				for attempt = 1, 3 do
					if not profiles[player] or os.clock() >= deadline then break end
					if save(player, true) then
						saved = true
						break
					end
					if os.clock() + attempt * 2 < deadline then task.wait(attempt * 2) end
				end
				if not saved and profiles[player] then
					warn("[ChocoChaos] Shutdown could not flush profile before deadline", player.UserId)
				end
				pending -= 1
			end)
		end
		while pending > 0 and os.clock() < deadline do task.wait(0.1) end
	end)
end
return Service