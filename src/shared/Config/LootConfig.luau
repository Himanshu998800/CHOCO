-- Configure approved home/chest loot entries and weighted chances here.
-- Homes[modelName] / Chests[modelName] = {Entries = {{Weight = integer, Reward = {...}}}}
-- Reward types: Resource, Chocolate, Healing, Weapon. Permanent Choco Coins are survival-only.
-- No drop amounts, chances, or weapon/healing values are invented.
return table.freeze({
	Homes = {},
	Chests = {},
})