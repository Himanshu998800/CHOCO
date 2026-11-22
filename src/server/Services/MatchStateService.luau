local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)

local Service = {}
local started, ended = Instance.new("BindableEvent"), Instance.new("BindableEvent")
local emptyToken = 0
local rejoinService
local state = {
	Active = false, MatchId = nil, Difficulty = nil, Mode = nil, Day = 1, Phase = "Lobby",
	IsBloodMoon = false, IsBossNight = false, Participants = {},
	TeamResources = {Wood = 0, Metal = 0, AmmoBoxes = 0},
	MatchCash = {}, CompletedDays = {}, CreatureDrops = {},
	PlayerChocolate = {}, ChocolateStock = {}, CraftedDefenses = {}, LootedLocations = {},
}
Service.MatchStarted, Service.MatchEnded = started.Event, ended.Event

local function copyMap(source)
	local result = {}
	for key, value in pairs(source) do result[key] = value end
	return result
end
local function validId(value)
	return type(value) == "string" and #value > 0 and #value <= 64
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
	return state.Active and player and state.Participants[player.UserId] == player
end

function Service.GetState() return snapshot() end
function Service.GetParticipants()
	local result = {}
	for _, player in pairs(state.Participants) do if player.Parent == Players then table.insert(result, player) end end
	return result
end
function Service.GetMatchCash(player) return state.MatchCash[player.UserId] or 0 end
function Service.TrySpendMatchCash(player, amount)
	if not isParticipant(player) then return false, "Not in an active match" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid purchase price" end
	local balance = state.MatchCash[player.UserId] or 0
	if balance < amount then return false, "Not enough shop cash. Sell more chocolate." end
	state.MatchCash[player.UserId] = balance - amount
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
	player:SetAttribute("MatchDaysSurvived", Service.GetDaysSurvived(player))
	return true, state.MatchCash[player.UserId]
end
function Service.AddMatchCash(player, amount)
	if not isParticipant(player) then return false, "Not in an active match" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid sale payout" end
	state.MatchCash[player.UserId] = (state.MatchCash[player.UserId] or 0) + amount
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
	return true, state.MatchCash[player.UserId]
end
function Service.RecordDaySurvived(player, day)
	if not isParticipant(player) then return false, "Not in an active match" end
	day = tonumber(day)
	if not day or day < 1 or day ~= math.floor(day) then return false, "Invalid survival day" end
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
	local completed = state.CompletedDays[player.UserId] or {}
	local total = 0
	for _ in pairs(completed) do total += 1 end
	return total
end

function Service.AddTeamResource(resource, amount)
	if not state.Active or not validId(resource) then return false, "Inactive match or invalid resource" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid resource amount" end
	state.TeamResources[resource] = (state.TeamResources[resource] or 0) + amount
	return true, state.TeamResources[resource]
end
function Service.TryConsumeTeamResources(costs)
	if not state.Active or type(costs) ~= "table" then return false, "Inactive match or invalid costs" end
	for resource, amount in pairs(costs) do
		if not validId(resource) or type(amount) ~= "number" or amount < 0 or amount ~= math.floor(amount) then return false, "Invalid resource cost" end
		if (state.TeamResources[resource] or 0) < amount then return false, "Insufficient " .. resource end
	end
	for resource, amount in pairs(costs) do state.TeamResources[resource] = (state.TeamResources[resource] or 0) - amount end
	return true
end
function Service.GetTeamResources() return copyMap(state.TeamResources) end

function Service.AddCreatureDrop(creatureId, amount)
	if not state.Active or not validId(creatureId) then return false, "Inactive match or invalid creature drop" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid drop count" end
	state.CreatureDrops[creatureId] = (state.CreatureDrops[creatureId] or 0) + amount
	return true, state.CreatureDrops[creatureId]
end
function Service.GetCreatureDrops() return copyMap(state.CreatureDrops) end
function Service.ConsumeCreatureDrop(creatureId, amount)
	amount = tonumber(amount)
	local count = state.CreatureDrops[creatureId] or 0
	if not state.Active or not validId(creatureId) or not amount or amount <= 0 or amount ~= math.floor(amount) or count < amount then return false, "Creature drops unavailable" end
	state.CreatureDrops[creatureId] = count - amount
	return true
end
function Service.AddPlayerChocolate(player, itemId, amount)
	if not isParticipant(player) or not validId(itemId) then return false, "Invalid player or item" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid item amount" end
	local inventory = state.PlayerChocolate[player.UserId] or {}
	state.PlayerChocolate[player.UserId] = inventory
	inventory[itemId] = (inventory[itemId] or 0) + amount
	return true, inventory[itemId]
end
function Service.GetPlayerChocolate(player)
	return copyMap(state.PlayerChocolate[player.UserId] or {})
end
function Service.ConsumePlayerChocolate(player, itemId, amount)
	if not isParticipant(player) or not validId(itemId) then return false, "Invalid player or item" end
	amount = tonumber(amount)
	local inventory = state.PlayerChocolate[player.UserId] or {}
	local count = inventory[itemId] or 0
	if not amount or amount <= 0 or amount ~= math.floor(amount) or count < amount then return false, "Not enough finished chocolate" end
	inventory[itemId] = count - amount
	return true
end
function Service.AddChocolateStock(itemId, amount)
	if not state.Active or not validId(itemId) then return false, "Inactive match or invalid item" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid stock amount" end
	state.ChocolateStock[itemId] = (state.ChocolateStock[itemId] or 0) + amount
	return true, state.ChocolateStock[itemId]
end
function Service.GetChocolateStock() return copyMap(state.ChocolateStock) end
function Service.AddCraftedDefense(defenseId, amount)
	if not state.Active or not validId(defenseId) then return false, "Invalid defense or inactive match" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid defense count" end
	state.CraftedDefenses[defenseId] = (state.CraftedDefenses[defenseId] or 0) + amount
	return true, state.CraftedDefenses[defenseId]
end
function Service.GetCraftedDefenses() return copyMap(state.CraftedDefenses) end
function Service.HasLootedLocation(locationId)
	return state.LootedLocations[locationId] == true
end
function Service.MarkLootedLocation(locationId)
	if not state.Active or not validId(locationId) or state.LootedLocations[locationId] then return false end
	state.LootedLocations[locationId] = true
	return true
end
function Service.UnmarkLootedLocation(locationId)
	state.LootedLocations[locationId] = nil
end
function Service.ConsumeCraftedDefense(defenseId, amount)
	amount = tonumber(amount)
	local count = state.CraftedDefenses[defenseId] or 0
	if not state.Active or not validId(defenseId) or not amount or amount <= 0 or amount ~= math.floor(amount) or count < amount then
		return false, "Defense is not in the team inventory"
	end
	state.CraftedDefenses[defenseId] = count - amount
	return true
end
function Service.ConsumeChocolateStock(itemId, amount)
	amount = tonumber(amount)
	local count = state.ChocolateStock[itemId] or 0
	if not state.Active or not validId(itemId) or not amount or amount <= 0 or amount ~= math.floor(amount) or count < amount then return false, "Stock unavailable" end
	state.ChocolateStock[itemId] = count - amount
	return true
end
function Service.GetProductionState(player)
	return {
		TeamResources = copyMap(state.TeamResources),
		CreatureDrops = copyMap(state.CreatureDrops),
		PlayerChocolate = copyMap(state.PlayerChocolate[player.UserId] or {}),
		ChocolateStock = copyMap(state.ChocolateStock),
	}
end

function Service.SetPhase(phase, day, bloodMoon, bossNight)
	state.Phase, state.Day = phase, day or state.Day
	state.IsBloodMoon, state.IsBossNight = bloodMoon == true, bossNight == true
	for _, player in pairs(state.Participants) do
		if player.Parent == Players then player:SetAttribute("MatchDay", state.Day); player:SetAttribute("MatchPhase", phase) end
	end
end
function Service.End(reason)
	if not state.Active then return false end
	local final = snapshot()
	state.Active, state.Phase = false, "Ended"
	emptyToken += 1
	if rejoinService then task.spawn(rejoinService.CloseSession, state.MatchId) end
	ended:Fire(final, reason or "Ended")
	for _, player in pairs(state.Participants) do
		if player.Parent == Players then player:SetAttribute("InChocoMatch", false); player:SetAttribute("MatchEnded", true) end
	end
	return true
end
function Service.StartFromTeleport(player)
	local joinData = player:GetJoinData()
	local data = joinData and joinData.TeleportData
	if type(data) ~= "table" or data.Schema ~= "CHOCO_MATCH_V1" then return false end
	if not table.find(Config.Matchmaking.HostDifficulties, data.Difficulty) then return false end
	local validMode = false
	for _, mode in pairs(Config.Matchmaking.PadModes) do if mode.Name == data.Mode then validMode = true break end end
	if not validMode then return false end
	local matchId = tostring(data.MatchId or game.JobId)
	if state.Active and state.MatchId ~= matchId then return false end
	if rejoinService then
		local accepted = rejoinService.MarkPlayerJoined(matchId, player.UserId)
		if not accepted then
			warn("[ChocoChaos] Match join rejected: reserved server session is unavailable or user is not registered", player.UserId)
			return false
		end
	end
	if state.Active then
		state.Participants[player.UserId] = player
	else
		state.Active, state.MatchId, state.Difficulty, state.Mode = true, matchId, data.Difficulty, data.Mode
		state.Day, state.Phase = 1, "Day"
		state.TeamResources = {Wood = 0, Metal = 0, AmmoBoxes = 0}
		state.MatchCash, state.CompletedDays, state.CreatureDrops = {}, {}, {}
		state.PlayerChocolate, state.ChocolateStock, state.CraftedDefenses, state.LootedLocations = {}, {}, {}, {}
		state.Participants[player.UserId] = player
		started:Fire(snapshot())
	end
	emptyToken += 1
	state.MatchCash[player.UserId] = state.MatchCash[player.UserId] or 0
	state.CompletedDays[player.UserId] = state.CompletedDays[player.UserId] or {}
	player:SetAttribute("InChocoMatch", true)
	player:SetAttribute("MatchDay", state.Day)
	player:SetAttribute("MatchDifficulty", state.Difficulty)
	player:SetAttribute("MatchMode", state.Mode or "")
	player:SetAttribute("MatchCash", state.MatchCash[player.UserId])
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
			task.spawn(rejoinService.MarkPlayerLeft, state.MatchId, player.UserId, remaining)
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