local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = require(script.Parent.PlayerDataService)
local Leaderboards = require(script.Parent.LeaderboardService)

local Service = {}
local cache = {}
local lastRequest = {}

local function validPlayer(player)
	return typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players
end

local function makeProfile(player)
	local profile = Data.GetProfile(player)
	if not profile then return nil, "Player profile is still loading" end

	local zombies, coinsEarned = nil, nil
	local zombieValue = Leaderboards.GetValue("ZombiesKilled", player.UserId)
	local coinValue = Leaderboards.GetValue("ChocoCoinsEarned", player.UserId)
	if zombieValue ~= nil then zombies = zombieValue end
	if coinValue ~= nil then coinsEarned = coinValue end

	return {
		DisplayName = player.DisplayName,
		Username = player.Name,
		ChocoCoins = profile.ChocoCoins,
		BestDaysSurvived = profile.BestDaysSurvived,
		LifetimeZombiesKilled = zombies or -1,
		LifetimeChocoCoinsEarned = coinsEarned or -1,
		SelectedCharacter = player:GetAttribute("SelectedCharacter") or "Default Avatar",
		ProfileLoaded = true,
	}
end

function Service.GetProfile(player)
	if not validPlayer(player) then return nil, "Player is not connected" end
	if player:GetAttribute("ProfileSessionLost") == true then
		cache[player] = nil
		return nil, "Your profile session is no longer owned by this server. Rejoin to reload your saved data."
	end
	if player:GetAttribute("ProfileLoadFailed") == true then
		cache[player] = nil
		return nil, "Your saved profile could not be loaded. Please rejoin and try again."
	end
	local now = os.clock()
	local cached = cache[player]
	if cached then
		-- Leaderboard totals are cached briefly to avoid repeated OrderedDataStore
		-- reads, but live profile fields can change after a purchase or match
		-- settlement. Refresh those fields before returning the cached record.
		local currentProfile = Data.GetProfile(player)
		if not currentProfile then
			cache[player] = nil
			return nil, "Player profile is still loading"
		end
		cached.Value.ChocoCoins = currentProfile.ChocoCoins
		cached.Value.BestDaysSurvived = currentProfile.BestDaysSurvived
		cached.Value.SelectedCharacter = player:GetAttribute("SelectedCharacter") or "Default Avatar"
		if now - cached.At < 6 then return cached.Value end
	end
	if lastRequest[player] and now - lastRequest[player] < 1.5 then
		return cached and cached.Value or nil, "Please wait before refreshing your record"
	end
	lastRequest[player] = now

	local value, message = makeProfile(player)
	if not value then return nil, message end
	cache[player] = {At = now, Value = value}
	return value
end

local function getOrCreate(parent, className, name)
	local object = parent:FindFirstChild(name)
	if object and object.ClassName ~= className then
		object:Destroy()
		object = nil
	end
	if not object then
		object = Instance.new(className)
		object.Name = name
		object.Parent = parent
	end
	return object
end

local function bindLobbyPrompts(remotes, lobby)
	local openPanel = getOrCreate(remotes, "RemoteEvent", "OpenLobbyPanel")
	local connected = {}
	local function connectPrompt(item)
		if not item:IsA("ProximityPrompt") or connected[item] then return end
		local panelName = item:GetAttribute("ChocoOpenPanel")
		if type(panelName) ~= "string" or panelName == "" or #panelName > 64 then return end
		connected[item] = true
		item.Triggered:Connect(function(player)
			if player and player.Parent == Players then
				openPanel:FireClient(player, panelName)
			end
		end)
	end
	for _, item in ipairs(lobby:GetDescendants()) do connectPrompt(item) end
	lobby.DescendantAdded:Connect(connectPrompt)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local getProfile = getOrCreate(remotes, "RemoteFunction", "GetLobbyProfile")
	getProfile.OnServerInvoke = Service.GetProfile

	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	if lobby then bindLobbyPrompts(remotes, lobby) end

	Players.PlayerRemoving:Connect(function(player)
		cache[player] = nil
		lastRequest[player] = nil
	end)
end

return Service
