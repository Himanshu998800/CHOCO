-- Salvageable props and resource yields remain unconfigured until owner approval.
-- Keep interaction distances separate from yield/balance values.
return table.freeze({
	BalanceApproved = false,
	Items = table.freeze({}),
	SalvageDistance = 12,
	ScrapperDistance = 14,
})
