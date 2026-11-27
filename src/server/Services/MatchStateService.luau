local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)

local Service = {}
local started, ended, playerJoined = Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent")
local emptyToken = 0
local rejoinService
local state = {
	Active = false, MatchId = nil, Difficulty = nil, Mode = nil, Day = 1, Phase = "Lobby",
	IsBloodMoon = false, IsBossNight = false, Participants = {},
	TeamResources = {Wood = 0, Metal = 0, AmmoBoxes = 0},
	MatchCash = {}, CompletedDays = {}, CreatureDrops = {},
	PlayerChocolate = {}, PlayerWeapons = {}, ChocolateStock = {}, CraftedDefenses = {}, LootedLocations = {},
}
Service.MatchStarted, Service.MatchEnded, Service.PlayerJoined = started.Event, ended.Event, playerJoined.Event

local function copyMap(source)
	local result = {}
	for key, value in pairs(source) do result[key] = value end
	return result
end
local function validId(value)
	return type(value) == "string" and #value > 0 and #value <= 64
end
local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end
local function wholeAmount(value, allowZero)
	local amount = tonumber(value)
	if not finiteNumber(amount) or amount < (allowZero and 0 or 1) or amount ~= math.floor(amount) then return nil end
	return amount
end
local function safeTotal(current, amount)
	if not finiteNumber(current) or current < 0 then current = 0 end
	local total = current + amount
	if not finiteNumber(total) then return nil end
	return total
end
local function validPlayer(player)
	return typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players
end
local function snapshot()
	local members = {}
	for id, player in pairs(state.Participants) do members[tostring(id)] = player.Name end
	return {
		Active = state.Active, MatchId = state.MatchId, Difficulty = state.Difficulty, Mode = state.Mode,
		Day = state.Day, Phase = state.Phase, IsBloodMoon = state.IsBloodMoon,
		IsBossNight = state.IsBossNight, Participants = members,
		TeamResources = copyMap(state.TeamResources),
	}
end
local function isParticipant(player)
	return state.Active and validPlayer(player) and state.Participants[player.UserId] == player
end

function Service.GetState() return snapshot() end
function Service.GetParticipants()
	local result = {}
	for _, player in pairs(state.Participants) do if player.Parent == Players then table.insert(result, player) end end
	return result
end
function Service.GetPlayerWeapons(player)
	if not validPlayer(player) then return {} end
	return table.clone(state.PlayerWeapons[player.UserId] or {})
end
function Service.AddPlayerWeapon(player, weaponId)
	if not isParticipant(player) or not validId(weaponId) then return false, "Invalid player or weapon" end
	local weapons = state.PlayerWeapons[player.UserId]
	if not weapons then weapons = {}; state.PlayerWeapons[player.UserId] = weapons end
	if table.find(weapons, weaponId) then return false, "Weapon is already registered for this match" end
	table.insert(weapons, weaponId)
	return true
end
function Service.RemovePlayerWeapon(player, weaponId)
	if not validPlayer(player) or not validId(weaponId) then return false end
	local weapons = state.PlayerWeapons[player.UserId]
	local index = weapons and table.find(weapons, weaponId)
	if not index then return false end
	table.remove(weapons, index)
	return true
end

function Service.GetMatchCash(player)
	if not validPlayer(player) then return 0 end
	local balance = state.MatchCash[player.UserId]
	return finiteNumber(balance) and balance >= 0 and balance or 0
end
function Service.TrySpendMatchCash(player, amount)
	if not isParticipant(player) then return false, "Not in an active match" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid purchase price" end
	local balance = state.MatchCash[player.UserId]
	if not finiteNumber(balance) or balance < 0 then return false, "Match cash is unavailable" end
	if balance < amount then return false, "Not enough shop cash. Sell more chocolate." end
	state.MatchCash[player.UserId] = balance - amount
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
	player:SetAttribute("MatchDaysSurvived", Service.GetDaysSurvived(player))
	return true, state.MatchCash[player.UserId]
end
function Service.AddMatchCash(player, amount)
	if not isParticipant(player) then return false, "Not in an active match" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid sale payout" end
	local total = safeTotal(state.MatchCash[player.UserId] or 0, amount)
	if not total then return false, "Match cash limit reached" end
	state.MatchCash[player.UserId] = total
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
	return true, state.MatchCash[player.UserId]
end
function Service.AddMatchCashToParticipants(players, amount)
	if not state.Active or type(players) ~= "table" or #players == 0 then
		return false, "No active match participants"
	end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid sale payout" end

	local updates = {}
	local seen = {}
	for _, player in ipairs(players) do
		if not isParticipant(player) or seen[player.UserId] then
			return false, "A sale participant is no longer active"
		end
		seen[player.UserId] = true
		local total = safeTotal(state.MatchCash[player.UserId] or 0, amount)
		if not total then return false, "Match cash limit reached" end
		table.insert(updates, {Player = player, Balance = total})
	end

	-- Validate every recipient before changing any wallet, so one malformed or
	-- overflowing balance cannot leave a party with a partially paid sale.
	for _, update in ipairs(updates) do
		local player = update.Player
		state.MatchCash[player.UserId] = update.Balance
		player:SetAttribute("MatchCash", update.Balance)
	end
	return true
end

function Service.RecordDaySurvived(player, day)
	if not isParticipant(player) then return false, "Not in an active match" end
	day = wholeAmount(day, false)
	if not day then return false, "Invalid survival day" end
	local completed = state.CompletedDays[player.UserId] or {}
	state.CompletedDays[player.UserId] = completed
	if completed[day] then return false, "Day already recorded" end
	completed[day] = true
	local total = 0
	for _ in pairs(completed) do total += 1 end
	player:SetAttribute("MatchDaysSurvived", total)
	return true, total
end
function Service.GetDaysSurvived(player)
	if not validPlayer(player) then return 0 end
	local completed = state.CompletedDays[player.UserId] or {}
	local total = 0
	for _ in pairs(completed) do total += 1 end
	return total
end

function Service.AddTeamResource(resource, amount)
	if not state.Active or not validId(resource) then return false, "Inactive match or invalid resource" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid resource amount" end
	local total = safeTotal(state.TeamResources[resource] or 0, amount)
	if not total then return false, "Resource limit reached" end
	state.TeamResources[resource] = total
	return true, state.TeamResources[resource]
end
function Service.TryConsumeTeamResources(costs)
	if not state.Active or type(costs) ~= "table" then return false, "Inactive match or invalid costs" end
	for resource, amount in pairs(costs) do
		if not validId(resource) or type(amount) ~= "number" or not wholeAmount(amount, true) then return false, "Invalid resource cost" end
		local balance = state.TeamResources[resource] or 0
		if not finiteNumber(balance) or balance < amount then return false, "Insufficient " .. resource end
	end
	for resource, amount in pairs(costs) do state.TeamResources[resource] = (state.TeamResources[resource] or 0) - amount end
	return true
end
function Service.GetTeamResources() return copyMap(state.TeamResources) end

function Service.AddCreatureDrop(creatureId, amount)
	if not state.Active or not validId(creatureId) then return false, "Inactive match or invalid creature drop" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid drop count" end
	local total = safeTotal(state.CreatureDrops[creatureId] or 0, amount)
	if not total then return false, "Creature drop limit reached" end
	state.CreatureDrops[creatureId] = total
	return true, total
end
function Service.GetCreatureDrops() return copyMap(state.CreatureDrops) end
function Service.ConsumeCreatureDrop(creatureId, amount)
	amount = wholeAmount(amount, false)
	local count = state.CreatureDrops[creatureId] or 0
	if not state.Active or not validId(creatureId) or not amount or not finiteNumber(count) or count < amount then return false, "Creature drops unavailable" end
	state.CreatureDrops[creatureId] = count - amount
	return true
end
function Service.AddPlayerChocolate(player, itemId, amount)
	if not isParticipant(player) or not validId(itemId) then return false, "Invalid player or item" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid item amount" end
	local inventory = state.PlayerChocolate[player.UserId] or {}
	state.PlayerChocolate[player.UserId] = inventory
	local total = safeTotal(inventory[itemId] or 0, amount)
	if not total then return false, "Inventory limit reached" end
	inventory[itemId] = total
	return true, total
end
function Service.GetPlayerChocolate(player)
	if not validPlayer(player) then return {} end
	return copyMap(state.PlayerChocolate[player.UserId] or {})
end
function Service.ConsumePlayerChocolate(player, itemId, amount)
	if not isParticipant(player) or not validId(itemId) then return false, "Invalid player or item" end
	amount = wholeAmount(amount, false)
	local inventory = state.PlayerChocolate[player.UserId] or {}
	local count = inventory[itemId] or 0
	if not amount or not finiteNumber(count) or count < amount then return false, "Not enough finished chocolate" end
	inventory[itemId] = count - amount
	return true
end
function Service.AddChocolateStock(itemId, amount)
	if not state.Active or not validId(itemId) then return false, "Inactive match or invalid item" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid stock amount" end
	local total = safeTotal(state.ChocolateStock[itemId] or 0, amount)
	if not total then return false, "Stock limit reached" end
	state.ChocolateStock[itemId] = total
	return true, total
end
function Service.GetChocolateStock() return copyMap(state.ChocolateStock) end
function Service.AddCraftedDefense(defenseId, amount)
	if not state.Active or not validId(defenseId) then return false, "Invalid defense or inactive match" end
	amount = wholeAmount(amount, false)
	if not amount then return false, "Invalid defense count" end
	local total = safeTotal(state.CraftedDefenses[defenseId] or 0, amount)
	if not total then return false, "Defense inventory limit reached" end
	state.CraftedDefenses[defenseId] = total
	return true, total
end
function Service.GetCraftedDefenses() return copyMap(state.CraftedDefenses) end
function Service.HasLootedLocation(locationId)
	return state.LootedLocations[locationId] == true
end
function Service.MarkLootedLocation(locationId)
	-- LootService permits stable model-derived IDs up to 128 characters;
	-- keep the match-state guard aligned with that public contract.
	if not state.Active or type(locationId) ~= "string" or #locationId < 1 or #locationId > 128
		or state.LootedLocations[locationId] then
		return false
	end
	state.LootedLocations[locationId] = true
	return true
end
function Service.UnmarkLootedLocation(locationId)
	state.LootedLocations[locationId] = nil
end
function Service.ConsumeCraftedDefense(defenseId, amount)
	amount = wholeAmount(amount, false)
	local count = state.CraftedDefenses[defenseId] or 0
	if not state.Active or not validId(defenseId) or not amount or not finiteNumber(count) or count < amount then
		return false, "Defense is not in the team inventory"
	end
	state.CraftedDefenses[defenseId] = count - amount
	return true
end
function Service.ConsumeChocolateStock(itemId, amount)
	amount = wholeAmount(amount, false)
	local count = state.ChocolateStock[itemId] or 0
	if not state.Active or not validId(itemId) or not amount or not finiteNumber(count) or count < amount then return false, "Stock unavailable" end
	state.ChocolateStock[itemId] = count - amount
	return true
end
function Service.GetProductionState(player)
	-- Production inventory is match-private. Never expose shared resources or stock
	-- to lobby players, spectators, departed players, or arbitrary remote callers.
	if not isParticipant(player) then return nil end
	return {
		TeamResources = copyMap(state.TeamResources),
		CreatureDrops = copyMap(state.CreatureDrops),
		PlayerChocolate = copyMap(state.PlayerChocolate[player.UserId] or {}),
		ChocolateStock = copyMap(state.ChocolateStock),
	}
end

function Service.SetPhase(phase, day, bloodMoon, bossNight)
	if not state.Active or (phase ~= "Day" and phase ~= "Night") then return false end
	day = wholeAmount(day, false)
	if not day or day > Config.Survival.MaximumDay then return false end
	state.Phase, state.Day = phase, day
	state.IsBloodMoon = phase == "Night" and bloodMoon == true
	state.IsBossNight = phase == "Night" and bossNight == true
	for _, player in pairs(state.Participants) do
		if validPlayer(player) then
			player:SetAttribute("MatchDay", state.Day)
			player:SetAttribute("MatchPhase", phase)
		end
	end
	return true
end
function Service.End(reason)
	if not state.Active then return false end
	local final = snapshot()
	state.Active, state.Phase = false, "Ended"
	emptyToken += 1
	if rejoinService then
		-- Block any in-flight/new join from reopening this match before the
		-- yielding MemoryStore close request is scheduled.
		rejoinService.MarkSessionClosedLocally(state.MatchId)
		task.spawn(rejoinService.CloseSession, state.MatchId)
	end
	ended:Fire(final, reason or "Ended")
	for _, player in pairs(state.Participants) do
		if player.Parent == Players then player:SetAttribute("InChocoMatch", false); player:SetAttribute("MatchEnded", true) end
	end
	return true
end
function Service.StartFromTeleport(player)
	if not validPlayer(player) then return false end
	local joinData = player:GetJoinData()
	local data = joinData and joinData.TeleportData
	if type(data) ~= "table" or data.Schema ~= "CHOCO_MATCH_V1" then return false end
	if not table.find(Config.Matchmaking.HostDifficulties, data.Difficulty) then return false end
	local validMode = false
	for _, mode in pairs(Config.Matchmaking.PadModes) do if mode.Name == data.Mode then validMode = true break end end
	if not validMode then return false end
	if data.MatchId ~= nil and not validId(data.MatchId) then return false end
	local matchId = data.MatchId or game.JobId
	if not validId(matchId) then return false end
	if state.Active and state.MatchId ~= matchId then return false end
	if rejoinService then
		local accepted = rejoinService.MarkPlayerJoined(matchId, player.UserId, data.Difficulty, data.Mode)
		if not accepted then
			warn("[ChocoChaos] Match join rejected: reserved server session is unavailable or user is not registered", player.UserId)
			return false
		end
		-- MarkPlayerJoined yields for MemoryStore. The match may have ended
		-- while that request was in flight; do not recreate closed match state.
		if rejoinService.IsSessionLocallyClosed(matchId) then return false end
	end
	local alreadyJoined = state.Participants[player.UserId] == player
	if state.Active then
		state.Participants[player.UserId] = player
	else
		state.Active, state.MatchId, state.Difficulty, state.Mode = true, matchId, data.Difficulty, data.Mode
		state.Day, state.Phase = 1, "Day"
		state.TeamResources = {Wood = 0, Metal = 0, AmmoBoxes = 0}
		state.MatchCash, state.CompletedDays, state.CreatureDrops = {}, {}, {}
		state.PlayerChocolate, state.PlayerWeapons, state.ChocolateStock, state.CraftedDefenses, state.LootedLocations = {}, {}, {}, {}, {}
		state.Participants[player.UserId] = player
		started:Fire(snapshot())
	end
	-- MatchStarted listeners can synchronously end a newly-created match
	-- (for example, when the saved Town Heart is already at zero health).
	-- Do not publish an active participant or initialize match services after
	-- that end event has already run.
	if not state.Active or state.MatchId ~= matchId or state.Participants[player.UserId] ~= player
		or (rejoinService and rejoinService.IsSessionLocallyClosed(matchId)) then
		return false
	end
	emptyToken += 1
	state.MatchCash[player.UserId] = state.MatchCash[player.UserId] or 0
	state.CompletedDays[player.UserId] = state.CompletedDays[player.UserId] or {}
	player:SetAttribute("InChocoMatch", true)
	player:SetAttribute("MatchDay", state.Day)
	player:SetAttribute("MatchDifficulty", state.Difficulty)
	player:SetAttribute("MatchMode", state.Mode or "")
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
	if not alreadyJoined then playerJoined:Fire(player) end
	return true
end
function Service.Init(rejoin)
	rejoinService = rejoin
	local function add(player) Service.StartFromTeleport(player) end
	Players.PlayerAdded:Connect(add)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(add, player) end
	Players.PlayerRemoving:Connect(function(player)
		state.Participants[player.UserId] = nil
		if state.Active and rejoinService then
			local remaining = {}
			for userId in pairs(state.Participants) do table.insert(remaining, userId) end
			-- Stamp the empty-server deadline synchronously; only the yielding
			-- MemoryStore presence update runs in the background.
			rejoinService.MarkPlayerLeftLocally(state.MatchId, player.UserId, remaining, player)
			task.spawn(rejoinService.MarkPlayerLeft, state.MatchId, player.UserId, remaining, player)
		end
		if state.Active and next(state.Participants) == nil then
			emptyToken += 1
			local token = emptyToken
			task.delay(Config.Matchmaking.RejoinEmptyServerSeconds, function()
				if state.Active and token == emptyToken and next(state.Participants) == nil then Service.End("EmptyServerTimeout") end
			end)
		end
	end)
end
return Service