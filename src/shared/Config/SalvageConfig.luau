-- Salvageable home props and their team-resource yields.
-- These are crafting-resource quantities, not shop prices.
return table.freeze({
	Items = table.freeze({
		WoodenChair = table.freeze({Category = "Wood", Amount = 2, DisplayName = "Wooden Chair"}),
		WoodenTable = table.freeze({Category = "Wood", Amount = 3, DisplayName = "Wooden Table"}),
		WallPainting = table.freeze({Category = "Wood", Amount = 1, DisplayName = "Wall Painting"}),
		MetalCan = table.freeze({Category = "Metal", Amount = 2, DisplayName = "Metal Can"}),
		MetalLamp = table.freeze({Category = "Metal", Amount = 2, DisplayName = "Metal Lamp"}),
		MetalShelf = table.freeze({Category = "Metal", Amount = 3, DisplayName = "Metal Shelf"}),
	}),
	SalvageDistance = 12,
	ScrapperDistance = 14,
})
