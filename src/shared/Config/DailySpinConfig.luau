-- Daily Spin stays unavailable until an approved non-currency reward is configured.
-- Permanent Choco Coins are awarded only at match end for full in-game days survived.
-- Do not add coin, cash, loot, or paid-spin rewards here.
return table.freeze({
	BalanceApproved = false,
	GrantImplementationReady = false,
	CooldownSeconds = 86400,
	TotalWeight = 0,
	Rewards = table.freeze({}),
})
