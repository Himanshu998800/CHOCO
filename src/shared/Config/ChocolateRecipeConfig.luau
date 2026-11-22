-- Chocolate production: no recipe discovery or unlocks.
-- Any non-empty combination of processed creature materials may be mixed.
-- One mixer action currently outputs one selected chocolate item.
return table.freeze({
	CreatureProcessing = {},
	MixOutputCount = 1,
	SaleCoins = {},
	PayoutBaseMode = "GrossPerPlayer",
	PartySalePayoutPercent = {[1] = 100, [2] = 75, [3] = 60, [4] = 50},
})