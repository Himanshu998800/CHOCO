-- Add only approved crafting recipes, defense stats and repair costs.
-- Recipes[id] = {Name, Template, Costs, MaxHealth, RepairCosts, RepairCoins, IsTurret}
return table.freeze({
	Recipes = {},
	TurretAmmoBoxesRequired = 200,
})