-- Populate only with owner-approved prices, item effects and weapon template names.
-- HealingItems[itemId] = {Name = "Healing Chocolate", Price = integer, HealAmount = number}
-- Weapons[itemId] = {Name = "Weapon Name", Price = integer, ToolTemplate = "ToolName"}
return table.freeze({
	HealingItems = {},
	Weapons = {},
})