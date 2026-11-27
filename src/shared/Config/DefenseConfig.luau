-- DRAFT match-only defense crafting and turret values; owner balance review is still required before release.
-- These are abstract game balance values for the original candy-fantasy props.
return table.freeze({
	BalanceApproved = false, -- Draft values remain unavailable until the owner approves the balance.
	Recipes = table.freeze({
		WoodenFence = table.freeze({Name = "Wooden Fence", Template = "Wooden Fence", Costs = {Wood = 24}, MaxHealth = 220, RepairCosts = {Wood = 8}, RepairMatchCash = 8}),
		MetalFence = table.freeze({Name = "Metal Fence", Template = "Metal Fence", Costs = {Wood = 12, Metal = 36}, MaxHealth = 420, RepairCosts = {Metal = 12}, RepairMatchCash = 12}),
		Spikes = table.freeze({Name = "Chocolate Spikes", Template = "Spikes", Costs = {Wood = 18, Metal = 22}, MaxHealth = 180, RepairCosts = {Wood = 6, Metal = 6}, RepairMatchCash = 10, Damage = 14, Range = 5, FireRate = 1.2}),
		Turret = table.freeze({Name = "Cocoa Turret", Template = "Turret", Costs = {Wood = 35, Metal = 55}, MaxHealth = 520, RepairCosts = {Wood = 10, Metal = 18}, RepairMatchCash = 18, IsTurret = true, Damage = 18, Range = 82, FireRate = 1.1}),
		AdvancedTurret = table.freeze({Name = "Advanced Cocoa Turret", Template = "Advanced Turret", Costs = {Wood = 50, Metal = 90}, MaxHealth = 760, RepairCosts = {Wood = 15, Metal = 28}, RepairMatchCash = 28, IsTurret = true, Damage = 30, Range = 110, FireRate = 1.35}),
	}),
	TurretAmmoBoxesRequired = 200,
})
