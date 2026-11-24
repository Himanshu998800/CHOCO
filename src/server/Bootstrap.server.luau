local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.GameConfig)

local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "ChocoChaosRemotes"
	remotes.Parent = ReplicatedStorage
end

local services = script.Parent:WaitForChild("Services")
local PlayerData = require(services.PlayerDataService)
local Leaderboards = require(services.LeaderboardService)
local MatchState = require(services.MatchStateService)
local DayNight = require(services.DayNightService)
local Matchmaking = require(services.MatchmakingService)
local TownHeart = require(services.TownHeartService)
local Zombies = require(services.ZombieService)
local ChocolateProduction = require(services.ChocolateProductionService)
local Rejoin = require(services.RejoinService)
local Shops = require(services.ShopService)
local Combat = require(services.CombatService)
local Defense = require(services.DefenseService)
local Turrets = require(services.TurretService)
local Spikes = require(services.SpikeService)
local Loot = require(services.LootService)
local LeaderboardBoards = require(services.LeaderboardBoardService)
local NPCShoppers = require(services.NPCShopperService)
local Consumables = require(services.ConsumableService)
local Citizens = require(services.CitizenService)
local Bosses = require(services.BossService)
local CharacterAppearance = require(services.CharacterAppearanceService)
local CharacterShop = require(services.CharacterShopService)
local DailySpin = require(services.DailySpinService)
local LobbyHub = require(services.LobbyHubService)
local MatchResult = require(services.MatchResultService)
local PlayerOverhead = require(services.PlayerOverheadService)
local CarryInventory = require(services.CarryInventoryService)
local VacuumBag = require(services.VacuumBagService)
local Salvage = require(services.SalvageService)

PlayerData.Init()
PlayerOverhead.Init()
Leaderboards.Init()
Rejoin.Init()
CharacterAppearance.Init()
MatchState.Init(Rejoin)
CarryInventory.Init()
MatchResult.Init()
Consumables.Init()
DayNight.Init(MatchState)

local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = worldRoot and worldRoot:FindFirstChild("Town")
local lobby = worldRoot and worldRoot:FindFirstChild("Lobby")

if town then
	TownHeart.Init()
	Zombies.Init(DayNight)
	Bosses.Init(DayNight)
	ChocolateProduction.Init()
	Shops.Init()
	Combat.Init()
	Defense.Init()
	Turrets.Init()
	Spikes.Init()
	Loot.Init()
	Salvage.Init()
	VacuumBag.Init()
	NPCShoppers.Init(DayNight)
	Citizens.Init(DayNight)
end

if lobby then
	Matchmaking.Init()
	CharacterShop.Init()
	DailySpin.Init()
	LobbyHub.Init()
	LeaderboardBoards.Init()
end

print("[ChocoChaos] Core source services initialized. Match PlaceId:",
	Config.Matchmaking.MatchPlaceId > 0 and Config.Matchmaking.MatchPlaceId or "not configured; launch disabled")
