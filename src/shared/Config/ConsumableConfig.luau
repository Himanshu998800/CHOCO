-- DRAFT match-only consumable effects; owner balance review is still required before release.
-- Effects are server-authoritative and intentionally
-- independent from shop prices; items enter inventory through configured loot rewards.
return table.freeze({
	BalanceApproved = false, -- Draft values remain unavailable until the owner approves the balance.
	MaxStack = 9,
	Items = table.freeze({
		Bandage = table.freeze({Name = "Bandage", Description = "Gradually restores 24 health.", Kind = "HealOverTime", HealAmount = 24, Ticks = 4, Duration = 4, Icon = "＋"}),
		FirstAidKit = table.freeze({Name = "First Aid Kit", Description = "Restores 60 health.", Kind = "Heal", HealAmount = 60, Icon = "✚"}),
		RevivalKit = table.freeze({Name = "Revival Kit", Description = "Revives a nearby eliminated teammate.", Kind = "Revive", Icon = "↻"}),
		HealingPotion = table.freeze({Name = "Healing Potion", Description = "Restores 42 health.", Kind = "Heal", HealAmount = 42, Icon = "♥"}),
		SpeedBoostPotion = table.freeze({Name = "Speed Potion", Description = "Increases movement speed for 20 seconds.", Kind = "Speed", Multiplier = 1.35, Duration = 20, Icon = "»"}),
		JumpBoostPotion = table.freeze({Name = "Jump Potion", Description = "Increases jump power for 20 seconds.", Kind = "Jump", Multiplier = 1.4, Duration = 20, Icon = "↑"}),
		DamageBoostPotion = table.freeze({Name = "Damage Potion", Description = "Increases game damage by 30% for 20 seconds.", Kind = "Damage", Multiplier = 1.3, Duration = 20, Icon = "✦"}),
	}),
})
