local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.GameConfig)

local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
if not remotes then remotes = Instance.new("Folder"); remotes.Name = "ChocoChaosRemotes"; remotes.Parent = ReplicatedStorage end

local services = script.Parent:WaitForChild("Services")
local PlayerData = require(services.PlayerDataService)
local Leaderboards = require(services.LeaderboardService)
local MatchState = require(services.MatchStateService)
local DayNight = require(services.DayNightService)
local Matchmaking = require(services.MatchmakingService)

PlayerData.Init()
Leaderboards.Init()
MatchState.Init()
DayNight.Init(MatchState)
Matchmaking.Init()

print("[ChocoChaos] Core source services initialized. Match PlaceId:", Config.Matchmaking.MatchPlaceId > 0 and Config.Matchmaking.MatchPlaceId or "not configured; launch disabled")