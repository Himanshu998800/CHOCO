-- Shared carry limits. Sack, Vacuum Bag, and weapon Tools are separate equipment
-- and never consume these six inventory slots or use the 12-item stack cap.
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
	VacuumBagCapacity = 15,
	DropDistance = 8,
	PickupLifetimeSeconds = 180,
})
