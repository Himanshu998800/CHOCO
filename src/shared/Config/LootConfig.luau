-- Loot tables remain empty until reward types, amounts, and weighted chances are approved.
-- Permanent Choco Coins remain survival-only and are never a loot reward.
return table.freeze({
	BalanceApproved = false,
	Homes = table.freeze({}),
	Chests = table.freeze({}),
	DefaultHome = table.freeze({Entries = table.freeze({})}),
	DefaultChest = table.freeze({Entries = table.freeze({})}),
	AmmoCrates = table.freeze({}),
	DefaultAmmoCrate = table.freeze({Entries = table.freeze({})}),
})
