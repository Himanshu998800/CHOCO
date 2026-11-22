-- Add approved non-currency rewards only. Permanent Choco Coins are survival-only.
-- Rewards = {{Weight = integer, Type = "Character", CharacterId = "ApprovedCharacterId"}}
return table.freeze({
	CooldownSeconds = 86400,
	Rewards = {},
})