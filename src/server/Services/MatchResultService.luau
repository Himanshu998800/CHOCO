local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local MatchState = require(script.Parent.MatchStateService)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local endedPlayers = {}
local requestTimes = {}

local function resultPayload(finalState, reason)
	local won = reason == "Day333Victory"
	local title
	if won then
		title = "DAY 333 SURVIVED!"
	elseif reason == "TownHeartDestroyed" then
		title = "THE TOWN HEART WAS LOST"
	elseif reason == "EmptyServerTimeout" then
		title = "MATCH CLOSED"
	else
		title = "MATCH ENDED"
	end
	return {
		Title = title,
		Reason = reason,
		Won = won,
		Day = tonumber(finalState.Day) or 1,
		Difficulty = finalState.Difficulty or "Unknown",
		Mode = finalState.Mode or "Unknown",
		CanReturnToLobby = tonumber(Config.Matchmaking.LobbyPlaceId) ~= nil and Config.Matchmaking.LobbyPlaceId > 0,
	}
end

function Service.ReturnToLobby(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false, "Invalid player"
	end
	local userId = player.UserId
	if not endedPlayers[userId] or player:GetAttribute("MatchEnded") ~= true then
		return false, "You do not have an ended match to leave"
	end
	local matchmakingConfig = type(Config.Matchmaking) == "table" and Config.Matchmaking or nil
	local placeId = matchmakingConfig and tonumber(matchmakingConfig.LobbyPlaceId) or 0
	if placeId <= 0 then
		return false, "Lobby PlaceId has not been configured yet"
	end
	local now = os.clock()
	if requestTimes[userId] and now - requestTimes[userId] < 5 then
		return false, "Please wait before trying again"
	end
	requestTimes[userId] = now
	local ok, err = pcall(function()
		TeleportService:TeleportAsync(placeId, {player})
	end)
	if not ok then
		warn("[ChocoChaos] Return-to-lobby teleport failed:", player.UserId, err)
		return false, "Could not return to the lobby. Please try again."
	end
	return true, "Returning to lobby"
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local resultRemote = remotes:FindFirstChild("MatchResult") or Instance.new("RemoteEvent")
	resultRemote.Name, resultRemote.Parent = "MatchResult", remotes
	local returnRemote = remotes:FindFirstChild("ReturnToLobby") or Instance.new("RemoteFunction")
	returnRemote.Name, returnRemote.Parent = "ReturnToLobby", remotes
	returnRemote.OnServerInvoke = Service.ReturnToLobby

	MatchState.MatchStarted:Connect(function()
		table.clear(endedPlayers)
	end)
	MatchState.MatchEnded:Connect(function(finalState, reason)
		for _, player in ipairs(MatchState.GetParticipants()) do
			endedPlayers[player.UserId] = true
			local survived = MatchState.GetDaysSurvived(player)
			local awarded = 0
			if survived > 0 and Data.GetProfile(player) then
				local ok = Data.AddChocoCoins(player, survived)
				if ok then awarded = survived end
			end
			local payload = resultPayload(finalState, reason)
			payload.DaysSurvived = survived
			payload.ChocoCoinsAwarded = awarded
			payload.ChocoCoinsBalance = Data.GetChocoCoins(player) or 0
			resultRemote:FireClient(player, payload)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		endedPlayers[player.UserId] = nil
		requestTimes[player.UserId] = nil
	end)
end

return Service
