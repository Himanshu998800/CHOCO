-- Free, once-per-day lobby rewards.
-- Rewards are temporary lobby cosmetics; they do not change permanent profile data
-- or award Choco Coins. There are no paid spins, extra-spin purchases, or wagers.
local colors = {
	Cocoa = Color3.fromRGB(105, 62, 45),
	Caramel = Color3.fromRGB(224, 151, 72),
	Mint = Color3.fromRGB(104, 196, 166),
	Ruby = Color3.fromRGB(211, 91, 117),
	Vanilla = Color3.fromRGB(241, 218, 171),
	Blueberry = Color3.fromRGB(116, 127, 202),
	Pistachio = Color3.fromRGB(153, 188, 112),
	Mocha = Color3.fromRGB(133, 94, 76),
}

return table.freeze({
	CooldownSeconds = 86400,
	Rewards = table.freeze({
		table.freeze({Id = "CocoaGlow", Name = "Cocoa Glow", Type = "Cosmetic", Weight = 13, Color = colors.Cocoa}),
		table.freeze({Id = "CaramelHalo", Name = "Caramel Halo", Type = "Cosmetic", Weight = 13, Color = colors.Caramel}),
		table.freeze({Id = "MintFrost", Name = "Mint Frost", Type = "Cosmetic", Weight = 13, Color = colors.Mint}),
		table.freeze({Id = "RubyDrizzle", Name = "Ruby Drizzle", Type = "Cosmetic", Weight = 13, Color = colors.Ruby}),
		table.freeze({Id = "VanillaShimmer", Name = "Vanilla Shimmer", Type = "Cosmetic", Weight = 12, Color = colors.Vanilla}),
		table.freeze({Id = "BlueberryBonbon", Name = "Blueberry Bonbon", Type = "Cosmetic", Weight = 12, Color = colors.Blueberry}),
		table.freeze({Id = "PistachioSprinkle", Name = "Pistachio Sprinkle", Type = "Cosmetic", Weight = 12, Color = colors.Pistachio}),
		table.freeze({Id = "MochaRibbon", Name = "Mocha Ribbon", Type = "Cosmetic", Weight = 12, Color = colors.Mocha}),
	}),
})
