-- Town Heart baseline confirmed by the owner.
-- Upgrade step size and coin cost remain unconfigured until explicitly approved.
return table.freeze({
	UpgradeBalanceApproved = false,
	StartingHealth = 100,
	MaximumHealth = 1000,
	UpgradeAmount = nil,
	UpgradeCost = nil,
	PromptDistance = 12,
})
