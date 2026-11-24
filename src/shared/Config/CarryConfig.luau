-- Shared carry limits. Sack and Vacuum Bag are independent, match-scoped equipment.
return table.freeze({
	SlotCount = 6,
	StackLimit = 12,
	StackableCategories = table.freeze({
		Zombie = true,
		Wood = true,
		Metal = true,
	}),
	StarterSackName = "Starter Sack",
	StarterSackCapacity = 6,
	SackSlotCount = 6,
	SackStackLimit = 12,
	VacuumBagName = "Vacuum Bag",
	VacuumBagCapacity = 15,
	VacuumRange = 16,
	VacuumCooldownSeconds = 1.1,
	VacuumReleaseDistance = 14,
	VacuumReleaseCooldownSeconds = 1.5,
	VacuumMaximumActiveZombies = 48,
	DropDistance = 8,
	PickupLifetimeSeconds = 180,
})
