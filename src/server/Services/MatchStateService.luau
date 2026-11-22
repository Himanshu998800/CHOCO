local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Stats = require(script.Parent.PlayerStatsService)

local Service = {}
local started, ended = Instance.new("BindableEvent"), Instance.new("BindableEvent")
local state = {Active = false, MatchId = nil, Difficulty = nil, Day = 1, Phase = "Lobby", IsBloodMoon = false, IsBossNight = false, Participants = {}, TeamResources = {Wood = 0, Metal = 0, AmmoBoxes = 0}, MatchCoins = {}}
Service.MatchStarted, Service.MatchEnded = started.Event, ended.Event

local function snapshot()
	local members = {}
	for id, player in pairs(state.Participants) do members[tostring(id)] = player.Name end
	return {Active = state.Active, MatchId = state.MatchId, Difficulty = state.Difficulty, Day = state.Day, Phase = state.Phase, IsBloodMoon = state.IsBloodMoon, IsBossNight = state.IsBossNight, Participants = members, TeamResources = table.clone(state.TeamResources)}
end
function Service.GetState() return snapshot() end
function Service.GetParticipants()
	local list = {}
	for _, player in pairs(state.Participants) do if player.Parent == Players then table.insert(list, player) end end
	return list
end
function Service.GetMatchCoins(player) return state.MatchCoins[player.UserId] or 0 end
function Service.AddMatchCoins(player, amount)
	if not state.Active or not state.Participants[player.UserId] then return false, "Not in an active match" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid match coin award" end
	state.MatchCoins[player.UserId] = (state.MatchCoins[player.UserId] or 0) + amount
	task.spawn(Stats.RecordChocoCoinsEarned, player, amount)
	player:SetAttribute("MatchChocoCoins", state.MatchCoins[player.UserId])
	return true, state.MatchCoins[player.UserId]
end
function Service.AddTeamResource(resource, amount)
	if not state.Active or state.TeamResources[resource] == nil then return false, "Unknown resource or inactive match" end
	amount = tonumber(amount)
	if not amount or amount <= 0 or amount ~= math.floor(amount) then return false, "Invalid resource amount" end
	state.TeamResources[resource] += amount
	return true, state.TeamResources[resource]
end
function Service.TryConsumeTeamResources(costs)
	if not state.Active or type(costs) ~= "table" then return false, "Inactive match or invalid costs" end
	for resource, amount in pairs(costs) do
		if state.TeamResources[resource] == nil or type(amount) ~= "number" or amount < 0 or amount ~= math.floor(amount) or state.TeamResources[resource] < amount then return false, "Insufficient or invalid " .. tostring(resource) end
	end
	for resource, amount in pairs(costs) do state.TeamResources[resource] -= amount end
	return true
end
function Service.SetPhase(phase, day, bloodMoon, bossNight)
	state.Phase = phase
	if day then state.Day = day end
	state.IsBloodMoon = bloodMoon == true
	state.IsBossNight = bossNight == true
	for _, player in pairs(state.Participants) do
		if player.Parent == Players then player:SetAttribute("MatchDay", state.Day); player:SetAttribute("MatchPhase", phase) end
	end
end
function Service.End(reason)
	if not state.Active then return false end
	local final = snapshot()
	state.Active, state.Phase = false, "Ended"
	ended:Fire(final, reason or "Ended")
	for _, player in pairs(state.Participants) do
		if player.Parent == Players then player:SetAttribute("InChocoMatch", false); player:SetAttribute("MatchEnded", true) end
	end
	return true
end
function Service.StartFromTeleport(player)
	local data = player:GetJoinData() and player:GetJoinData().TeleportData
	if type(data) ~= "table" or data.Schema ~= "CHOCO_MATCH_V1" then return false end
	if not table.find(Config.Matchmaking.HostDifficulties, data.Difficulty) then return false end
	if state.Active then
		if state.MatchId ~= tostring(data.MatchId) then return false end
		state.Participants[player.UserId] = player
	else
		state.Active, state.MatchId, state.Difficulty = true, tostring(data.MatchId or game.JobId), data.Difficulty
		state.Day, state.Phase = 1, "Day"
		state.Participants[player.UserId] = player
		started:Fire(snapshot())
	end
	state.MatchCoins[player.UserId] = state.MatchCoins[player.UserId] or 0
	player:SetAttribute("InChocoMatch", true)
	player:SetAttribute("MatchDay", state.Day)
	player:SetAttribute("MatchDifficulty", state.Difficulty)
	player:SetAttribute("MatchChocoCoins", state.MatchCoins[player.UserId])
	return true
end
function Service.Init()
	local function add(player) Service.StartFromTeleport(player) end
	Players.PlayerAdded:Connect(add)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(add, player) end
	Players.PlayerRemoving:Connect(function(player)
		state.Participants[player.UserId] = nil
		state.MatchCoins[player.UserId] = nil
		if state.Active and next(state.Participants) == nil then Service.End("EmptyServer") end
	end)
end
return Service