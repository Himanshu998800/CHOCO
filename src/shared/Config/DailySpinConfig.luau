-- Add approved weighted rewards only. Cooldown is 24 hours.
-- Rewards = {{Weight = integer, Type = "ChocoCoins", Amount = integer}}
-- or {Weight = integer, Type = "Character", CharacterId = "ApprovedCharacterId"}
return table.freeze({
	CooldownSeconds = 86400,
	Rewards = {},
})