-- Chocolate production: no recipe discovery or unlocks.
-- Any non-empty combination of processed creature materials may be mixed.
-- One mixer action currently outputs one selected chocolate item.
return table.freeze({
	BalanceApproved = false,
	CreatureProcessing = {},
	MixOutputCount = 1,
	SaleMatchCash = {},
	PayoutBaseMode = "GrossPerPlayer",
	PartySalePayoutPercent = {[1] = 100, [2] = 75, [3] = 60, [4] = 50},
})