-- Free, once-per-day lobby rewards.
-- Choco Coins are credited to the player's persistent profile by DailySpinService.
-- Integer weights total 10,000 so the published odds are exact.
-- There are no paid spins, extra-spin purchases, or wagers.
local colors = {
	One = Color3.fromRGB(236, 176, 92),
	Five = Color3.fromRGB(116, 205, 160),
	Ten = Color3.fromRGB(112, 184, 244),
	TwentyFive = Color3.fromRGB(183, 145, 245),
	Fifty = Color3.fromRGB(255, 126, 167),
	Hundred = Color3.fromRGB(255, 224, 116),
}

return table.freeze({
	CooldownSeconds = 86400,
	TotalWeight = 10000,
	Rewards = table.freeze({
		table.freeze({Id = "ChocoCoins1", Name = "1 Choco Coin", Type = "Coins", Amount = 1, Weight = 7000, Color = colors.One}),
		table.freeze({Id = "ChocoCoins5", Name = "5 Choco Coins", Type = "Coins", Amount = 5, Weight = 2700, Color = colors.Five}),
		table.freeze({Id = "ChocoCoins10", Name = "10 Choco Coins", Type = "Coins", Amount = 10, Weight = 250, Color = colors.Ten}),
		table.freeze({Id = "ChocoCoins25", Name = "25 Choco Coins", Type = "Coins", Amount = 25, Weight = 40, Color = colors.TwentyFive}),
		table.freeze({Id = "ChocoCoins50", Name = "50 Choco Coins", Type = "Coins", Amount = 50, Weight = 9, Color = colors.Fifty}),
		table.freeze({Id = "ChocoCoins100", Name = "100 Choco Coins", Type = "Coins", Amount = 100, Weight = 1, Color = colors.Hundred}),
	}),
})
