local Config = {
	Data = {ProfileStoreName = "ChocoChaos_PlayerProfile_v1", ProfileSchemaVersion = 1, AutosaveSeconds = 60, SessionLockSeconds = 120, ProfileLoadAttempts = 5},
	Currency = {Name = "Choco Coins", StartingBalance = 0},
	Matchmaking = {MaxPlayers = 4, CountdownSeconds = 20, PadModes = {[1] = {Name = "Solo", Capacity = 1}, [2] = {Name = "Duo", Capacity = 2}, [3] = {Name = "Trio", Capacity = 3}, [4] = {Name = "Squad", Capacity = 4}}, HostDifficulties = {"Easy", "Medium", "Hard", "Insane"}, MatchPlaceId = 0, LobbyPlaceId = 0, RejoinEmptyServerSeconds = 300},
	Survival = {DaySeconds = 300, NightSeconds = 300, MaximumDay = 333, BloodMoonEveryDays = 5, BossEveryDays = 10},
	Leaderboards = {StorePrefix = "ChocoChaos_Global_", PageSize = 10, Stats = {DaysSurvived = "DaysSurvived", ZombiesKilled = "ZombiesKilled", ChocoCoinsEarned = "ChocoCoinsEarned"}},
	ApprovedPersistence = {"ChocoCoins", "PurchasedCharacters"},
	ApprovedCharacters = {Chocoman = true, Chocogolem = true},
	-- Prices, healing values, recipes, yields, crafting costs, revive costs and rewards remain unconfigured until approved.
}
return table.freeze(Config)