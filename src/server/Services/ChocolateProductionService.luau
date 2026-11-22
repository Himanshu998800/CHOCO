local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.ChocolateRecipeConfig)
local MatchState = require(script.Parent.MatchStateService)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local function validCount(value)
	return type(value) == "number" and value > 0 and value == math.floor(value)
end
local function validMaterials(materials)
	if type(materials) ~= "table" or next(materials) == nil then return false end
	for id, amount in pairs(materials) do
		if type(id) ~= "string" or #id == 0 or #id > 64 or not validCount(amount) then return false end
	end
	return true
end
local function inMatch(player)
	local state = MatchState.GetState()
	return state.Active and table.find(MatchState.GetParticipants(), player) ~= nil
end
local function nearFacility(player, partName, distance)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local shop = town and town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local facilities = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	local part = facilities and facilities:FindFirstChild(partName)
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	return part ~= nil and humanoidRoot ~= nil and (humanoidRoot.Position - part.Position).Magnitude <= (distance or 18)
end

function Service.ProcessCreatureDrop(player, creatureId)
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Creature Scrapper Bowl") then return false, "Go to the Creature Scrapper" end
	local definition = Config.CreatureProcessing[creatureId]
	if type(definition) ~= "table" or not validMaterials(definition.Materials) or type(definition.RecipeId) ~= "string" then
		return false, "This creature has no approved processing recipe yet"
	end
	local ok, message = MatchState.ConsumeCreatureDrop(creatureId, 1)
	if not ok then return false, message end
	for material, amount in pairs(definition.Materials) do
		local added, result = MatchState.AddTeamResource(material, amount)
		if not added then
			warn("[ChocoChaos] Invalid material output in recipe config:", material, result)
			return false, "Processing configuration error"
		end
	end
	local unlocked, isNew = MatchState.UnlockRecipe(definition.RecipeId)
	return unlocked, isNew and "Recipe unlocked" or "Materials processed"
end

function Service.MixChocolate(player, recipeId)
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Chocolate Mixer Bowl") then return false, "Go to the Chocolate Mixer" end
	local recipe = Config.Recipes[recipeId]
	if type(recipe) ~= "table" or not validMaterials(recipe.Ingredients) or type(recipe.OutputItemId) ~= "string" or not validCount(recipe.OutputCount) then
		return false, "Recipe is not configured"
	end
	if not MatchState.HasRecipe(recipeId) then return false, "Process the matching creature to unlock this recipe" end
	local consumed, message = MatchState.TryConsumeTeamResources(recipe.Ingredients)
	if not consumed then return false, message end
	local added, result = MatchState.AddPlayerChocolate(player, recipe.OutputItemId, recipe.OutputCount)
	if not added then
		for material, amount in pairs(recipe.Ingredients) do MatchState.AddTeamResource(material, amount) end
		return false, result
	end
	return true, "Chocolate mixed"
end

function Service.RestockChocolate(player, itemId, amount)
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Chocolate Stock Tables Top") then return false, "Go to the Chocolate Stock Tables" end
	if not validCount(amount) then return false, "Invalid restock amount" end
	local consumed, message = MatchState.ConsumePlayerChocolate(player, itemId, amount)
	if not consumed then return false, message end
	local stocked, result = MatchState.AddChocolateStock(itemId, amount)
	if not stocked then
		MatchState.AddPlayerChocolate(player, itemId, amount)
		return false, result
	end
	return true, result
end

function Service.TryCustomerPurchase(itemId)
	local recipe
	for _, definition in pairs(Config.Recipes) do
		if definition.OutputItemId == itemId then recipe = definition break end
	end
	if not recipe or not validCount(recipe.SaleCoins) then return false, "Sale price is not configured" end
	if Config.PayoutBaseMode ~= "GrossPerPlayer" and Config.PayoutBaseMode ~= "SharedPool" then
		return false, "Sale payout base needs owner approval"
	end
	local players = MatchState.GetParticipants()
	local partySize = #players
	local percentage = Config.PartySalePayoutPercent[partySize]
	if not percentage or partySize == 0 then return false, "No active party" end
	local pool = recipe.SaleCoins * percentage / 100
	local perPlayer = Config.PayoutBaseMode == "GrossPerPlayer" and pool or pool / partySize
	if perPlayer ~= math.floor(perPlayer) then return false, "Sale payout must resolve to whole Choco Coins" end
	for _, player in ipairs(players) do
		if not Data.GetProfile(player) then return false, "Player profile is not ready for Choco Coin payout" end
	end
	local consumed, message = MatchState.ConsumeChocolateStock(itemId, 1)
	if not consumed then return false, message end
	for _, player in ipairs(players) do
		local paid, payment = Data.AddChocoCoins(player, perPlayer)
		if not paid then
			MatchState.AddChocolateStock(itemId, 1)
			return false, payment
		end
	end
	return true, perPlayer
end

function Service.Init()
	local interval = tonumber(Config.CustomerPurchaseIntervalSeconds)
	if interval and interval > 0 then
		task.spawn(function()
			while true do
				task.wait(interval)
				if MatchState.GetState().Active then
					for itemId, count in pairs(MatchState.GetChocolateStock()) do
						if count > 0 then
							local sold, reason = Service.TryCustomerPurchase(itemId)
							if not sold then warn("[ChocoChaos] NPC purchase skipped:", itemId, reason) end
							break
						end
					end
				end
			end
		end)
	end

	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function remote(name, callback)
		local item = remotes:FindFirstChild(name)
		if not item then item = Instance.new("RemoteFunction"); item.Name = name; item.Parent = remotes end
		item.OnServerInvoke = callback
	end
	remote("GetProductionState", function(player)
		if not inMatch(player) then return nil, "Not in a match" end
		return MatchState.GetProductionState(player)
	end)
	remote("ProcessCreatureDrop", Service.ProcessCreatureDrop)
	remote("MixChocolate", Service.MixChocolate)
	remote("RestockChocolate", Service.RestockChocolate)
end
return Service