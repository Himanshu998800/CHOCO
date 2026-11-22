-- Recipe/material values and NPC sale timing are intentionally empty until approved.
-- CreatureProcessing[creatureId] = {Materials = {MaterialId = integer}, RecipeId = "RecipeId"}
-- Recipes[recipeId] = {Ingredients = {MaterialId = integer}, OutputItemId = "ChocolateId", SaleCoins = integer}
-- PayoutBaseMode must be explicitly set to "GrossPerPlayer" or "SharedPool".
return table.freeze({
	CreatureProcessing = {},
	Recipes = {},
	CustomerPurchaseIntervalSeconds = nil,
	PayoutBaseMode = "GrossPerPlayer",
	PartySalePayoutPercent = {[1] = 100, [2] = 75, [3] = 60, [4] = 50},
})