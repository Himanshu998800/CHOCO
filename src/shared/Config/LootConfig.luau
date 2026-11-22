-- Reward tables are intentionally game-only and match-scoped.
-- Weights are relative chances; all permanent Choco Coins remain survival-only.
local home = {
	Entries = {
		{Weight = 28, Reward = {Type = "Consumable", Id = "Bandage", Amount = 1}},
		{Weight = 12, Reward = {Type = "Consumable", Id = "FirstAidKit", Amount = 1}},
		{Weight = 8, Reward = {Type = "Consumable", Id = "HealingPotion", Amount = 1}},
		{Weight = 12, Reward = {Type = "Consumable", Id = "SpeedBoostPotion", Amount = 1}},
		{Weight = 10, Reward = {Type = "Consumable", Id = "JumpBoostPotion", Amount = 1}},
		{Weight = 8, Reward = {Type = "Consumable", Id = "DamageBoostPotion", Amount = 1}},
		{Weight = 12, Reward = {Type = "Resource", Id = "Wood", Amount = 18}},
		{Weight = 10, Reward = {Type = "Resource", Id = "Metal", Amount = 12}},
	},
}
local chest = {
	Entries = {
		{Weight = 18, Reward = {Type = "Consumable", Id = "FirstAidKit", Amount = 1}},
		{Weight = 12, Reward = {Type = "Consumable", Id = "RevivalKit", Amount = 1}},
		{Weight = 15, Reward = {Type = "Consumable", Id = "HealingPotion", Amount = 2}},
		{Weight = 12, Reward = {Type = "Consumable", Id = "SpeedBoostPotion", Amount = 1}},
		{Weight = 10, Reward = {Type = "Consumable", Id = "JumpBoostPotion", Amount = 1}},
		{Weight = 10, Reward = {Type = "Consumable", Id = "DamageBoostPotion", Amount = 1}},
		{Weight = 13, Reward = {Type = "Resource", Id = "Metal", Amount = 35}},
		{Weight = 10, Reward = {Type = "Resource", Id = "AmmoBoxes", Amount = 200}},
	},
}
return table.freeze({
	Homes = {},
	Chests = {},
	DefaultHome = table.freeze(home),
	DefaultChest = table.freeze(chest),
	AmmoCrates = {},
	DefaultAmmoCrate = table.freeze({Entries = {{Weight = 100, Reward = {Type = "Resource", Id = "AmmoBoxes", Amount = 200}}}}),
})
