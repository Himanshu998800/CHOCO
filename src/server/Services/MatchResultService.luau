local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local MatchState = require(script.Parent.MatchStateService)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local settledPlayers = {}
local requestTimes = {}
local returningPlayers = {}
local returnFailedRemote

local function configuredLobbyPlaceId()
	local matchmaking = type(Config.Matchmaking) == "table" and Config.Matchmaking or nil
	local placeId = matchmaking and tonumber(matchmaking.LobbyPlaceId) or nil
	local matchPlaceId = matchmaking and tonumber(matchmaking.MatchPlaceId) or nil
	if type(placeId) ~= "number" or placeId ~= placeId or placeId <= 0
		or placeId == math.huge or placeId ~= math.floor(placeId)
		or type(matchPlaceId) ~= "number" or matchPlaceId ~= matchPlaceId
		or matchPlaceId <= 0 or matchPlaceId == math.huge
		or matchPlaceId ~= math.floor(matchPlaceId) or placeId == matchPlaceId then
		return nil
	end
	return placeId
end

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
		CanReturnToLobby = configuredLobbyPlaceId() ~= nil,
	}
end

function Service.ReturnToLobby(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false, "Invalid player"
	end
	local userId = player.UserId
	if not settledPlayers[userId] then
		return false, "You do not have an ended match to leave"
	end
	local placeId = configuredLobbyPlaceId()
	if not placeId then
		return false, "Lobby PlaceId has not been configured correctly"
	end
	local now = os.clock()
	if returningPlayers[player] then return false, "Return teleport is already in progress" end
	if requestTimes[userId] and now - requestTimes[userId] < 5 then
		return false, "Please wait before trying again"
	end
	requestTimes[userId] = now
	local requestId = HttpService:GenerateGUID(false)
	local options = Instance.new("TeleportOptions")
	options:SetTeleportData({Schema = "CHOCO_RETURN_V1", RequestId = requestId})
	local pending = {PlaceId = placeId, RequestId = requestId}
	returningPlayers[player] = pending
	local ok, err = pcall(function()
		TeleportService:TeleportAsync(placeId, {player}, options)
	end)
	if not ok then
		returningPlayers[player] = nil
		requestTimes[userId] = nil
		warn("[ChocoChaos] Return-to-lobby teleport failed:", player.UserId, err)
		return false, "Could not return to the lobby. Please try again."
	end
	-- Restore the result-screen retry path if teleport initialization neither
	-- succeeds nor reports a TeleportInitFailed event.
	task.delay(20, function()
		if returningPlayers[player] ~= pending then return end
		returningPlayers[player] = nil
		requestTimes[userId] = nil
		if player.Parent == Players and returnFailedRemote then
			returnFailedRemote:FireClient(player, "Return teleport timed out. Please retry.")
		end
	end)
	return true, "Returning to lobby"
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local resultRemote = remotes:FindFirstChild("MatchResult")
	if resultRemote and not resultRemote:IsA("RemoteEvent") then resultRemote:Destroy(); resultRemote = nil end
	if not resultRemote then resultRemote = Instance.new("RemoteEvent") end
	resultRemote.Name, resultRemote.Parent = "MatchResult", remotes
	local returnRemote = remotes:FindFirstChild("ReturnToLobby")
	if returnRemote and not returnRemote:IsA("RemoteFunction") then returnRemote:Destroy(); returnRemote = nil end
	if not returnRemote then returnRemote = Instance.new("RemoteFunction") end
	returnRemote.Name, returnRemote.Parent = "ReturnToLobby", remotes
	returnRemote.OnServerInvoke = Service.ReturnToLobby
	returnFailedRemote = remotes:FindFirstChild("ReturnToLobbyFailed")
	if returnFailedRemote and not returnFailedRemote:IsA("RemoteEvent") then returnFailedRemote:Destroy(); returnFailedRemote = nil end
	if not returnFailedRemote then returnFailedRemote = Instance.new("RemoteEvent") end
	returnFailedRemote.Name, returnFailedRemote.Parent = "ReturnToLobbyFailed", remotes

	TeleportService.TeleportInitFailed:Connect(function(player, result, message, placeId, teleportOptions)
		local pending = returningPlayers[player]
		if not pending or pending.PlaceId ~= placeId or not teleportOptions then return end
		local dataOk, teleportData = pcall(function() return teleportOptions:GetTeleportData() end)
		if not dataOk or type(teleportData) ~= "table" or teleportData.RequestId ~= pending.RequestId then
			-- A late failure from an earlier return request must not reset the
			-- retry state for a newer request to the same lobby PlaceId.
			return
		end
		returningPlayers[player] = nil
		requestTimes[player.UserId] = nil
		warn("[ChocoChaos] Return-to-lobby teleport initialization failed:", player.UserId, result, message)
		if player.Parent == Players and returnFailedRemote then
			returnFailedRemote:FireClient(player, "Could not return to the lobby. Please retry.")
		end
	end)

	MatchState.MatchStarted:Connect(function()
		table.clear(settledPlayers)
		table.clear(returningPlayers)
	end)
	local function settlePlayer(player, finalState, reason, survived)
		if player.Parent ~= Players then return end
		local awarded = 0
		if survived > 0 and Data.GetProfile(player) then
			-- Backfill the authoritative profile first. This helper updates the
			-- profile synchronously; only its secondary leaderboard write yields.
			local recordOk, recorded, bestDays = pcall(Data.RecordDaysSurvived, player, survived)
			if not recordOk or not recorded then
				warn("[ChocoChaos] Could not backfill the player's best survival-day record:", player.UserId, bestDays or recorded)
			end
			local awardOk, awardResult = Data.AddChocoCoins(player, survived)
			if awardOk then
				awarded = survived
			else
				warn("[ChocoChaos] Match survival reward could not be applied:", player.UserId, awardResult)
			end
		elseif survived > 0 then
			warn("[ChocoChaos] Match reward could not be settled because the player profile did not load:", player.UserId)
		end
		local payload = resultPayload(finalState, reason)
		payload.DaysSurvived = survived
		payload.ChocoCoinsAwarded = awarded
		payload.ChocoCoinsBalance = Data.GetChocoCoins(player) or 0
		settledPlayers[player.UserId] = true
		if player.Parent == Players then resultRemote:FireClient(player, payload) end
	end

	MatchState.MatchEnded:Connect(function(finalState, reason)
		for _, player in ipairs(MatchState.GetParticipants()) do
			local survived = MatchState.GetDaysSurvived(player)
			-- Settle immediately when the profile is already available so an
			-- immediate disconnect cannot race the permanent survival award.
			if player.Parent == Players and (survived <= 0 or Data.GetProfile(player)) then
				settlePlayer(player, finalState, reason, survived)
			else
				task.spawn(function()
					-- A match can end just after teleport, before the profile's
					-- normal retry loop finishes. Wait only for that load path.
					if survived > 0 then
						local deadline = os.clock() + 45
						while player.Parent == Players and not Data.GetProfile(player)
							and player:GetAttribute("ProfileLoadFailed") ~= true
							and player:GetAttribute("ProfileSessionLost") ~= true
							and os.clock() < deadline do
							task.wait(0.2)
						end
					end
					settlePlayer(player, finalState, reason, survived)
				end)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		settledPlayers[player.UserId] = nil
		requestTimes[player.UserId] = nil
		returningPlayers[player] = nil
	end)
end

return Service
