local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.ChocolateRecipeConfig)
local MatchState = require(script.Parent.MatchStateService)
local Data = require(script.Parent.PlayerDataService)

local Service = {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end
local function validCount(value)
	return finiteNumber(value) and value > 0 and value == math.floor(value)
end
local function finitePosition(part)
	if not part or not part:IsA("BasePart") then return false end
	local position = part.Position
	return finiteNumber(position.X) and finiteNumber(position.Y) and finiteNumber(position.Z)
end
local function validMaterials(materials)
	if type(materials) ~= "table" then return false end
	local count = 0
	for id, amount in pairs(materials) do
		count += 1
		-- Remote mixer requests must stay bounded. The current creature roster
		-- is smaller than this ceiling, while malformed oversized payloads are
		-- rejected before they can trigger unbounded validation/consumption work.
		if count > 64 then return false end
		if type(id) ~= "string" or #id == 0 or #id > 64 or not validCount(amount) then return false end
	end
	return count > 0
end
local function inMatch(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	if type(participants) ~= "table" or table.find(participants, player) == nil then return false end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end
local function nearFacility(player, partName)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local shop = town and town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local facilities = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	local station = facilities and facilities:FindFirstChild(partName)
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not station or not station:IsA("BasePart") or not finitePosition(station)
		or not humanoidRoot or not finitePosition(humanoidRoot) then
		return false
	end
	local distance = (humanoidRoot.Position - station.Position).Magnitude
	return finiteNumber(distance) and distance <= 18
end
local function getMixableMaterialIds()
	local allowed = {}
	for _, definition in pairs(Config.CreatureProcessing) do
		if type(definition) == "table" and type(definition.Materials) == "table" then
			for materialId in pairs(definition.Materials) do allowed[materialId] = true end
		end
	end
	return allowed
end
local function getChocolateCatalog()
	local folder = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
	local result = {}
	if folder then
		for _, item in ipairs(folder:GetChildren()) do
			if item:IsA("Model") then table.insert(result, item.Name) end
		end
	end
	table.sort(result)
	return result
end
local function hasChocolate(itemId)
	local folder = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
	local item = folder and folder:FindFirstChild(itemId)
	return item ~= nil and item:IsA("Model")
end
local function restoreMaterials(materials)
	for id, amount in pairs(materials) do MatchState.AddTeamResource(id, amount) end
end

function Service.ProcessCreatureDrop(player, creatureId)
	if Config.BalanceApproved ~= true then return false, "Chocolate production is awaiting owner approval" end
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Creature Scrapper Bowl") then return false, "Move to the Creature Scrapper" end
	local definition = Config.CreatureProcessing[creatureId]
	if type(definition) ~= "table" or not validMaterials(definition.Materials) then return false, "Creature material output is not configured" end
	local consumed, message = MatchState.ConsumeCreatureDrop(creatureId, 1)
	if not consumed then return false, message end
	local added = {}
	for materialId, amount in pairs(definition.Materials) do
		local ok, result = MatchState.AddTeamResource(materialId, amount)
		if not ok then
			MatchState.TryConsumeTeamResources(added)
			MatchState.AddCreatureDrop(creatureId, 1)
			return false, result
		end
		added[materialId] = amount
	end
	return true, "Creature materials processed"
end

function Service.MixChocolate(player, itemId, ingredients)
	if Config.BalanceApproved ~= true then return false, "Chocolate production is awaiting owner approval" end
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Chocolate Mixer Bowl") then return false, "Move to the Chocolate Mixer" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 or not hasChocolate(itemId) then return false, "Choose a valid chocolate from the catalog" end
	if not validMaterials(ingredients) then return false, "Choose at least one creature material" end
	local allowed = getMixableMaterialIds()
	for materialId in pairs(ingredients) do
		if not allowed[materialId] then return false, "Only processed creature materials can be mixed" end
	end
	local outputCount = Config.MixOutputCount
	if not validCount(outputCount) then return false, "Mixer output amount is not configured" end
	local consumed, message = MatchState.TryConsumeTeamResources(ingredients)
	if not consumed then return false, message end
	local added, addMessage = MatchState.AddPlayerChocolate(player, itemId, outputCount)
	if not added then
		restoreMaterials(ingredients)
		return false, addMessage
	end
	return true, itemId .. " x" .. outputCount .. " mixed"
end

function Service.Restock(player, itemId, amount)
	if Config.BalanceApproved ~= true then return false, "Chocolate production is awaiting owner approval" end
	if not inMatch(player) then return false, "You are not in an active match" end
	if not nearFacility(player, "Chocolate Stock Tables Top") then return false, "Move to the Chocolate Stock Tables" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 or not hasChocolate(itemId) then
		return false, "Choose a valid chocolate from the catalog"
	end
	amount = tonumber(amount)
	if not validCount(amount) then return false, "Invalid restock amount" end
	local consumed, message = MatchState.ConsumePlayerChocolate(player, itemId, amount)
	if not consumed then return false, message end
	local added, addMessage = MatchState.AddChocolateStock(itemId, amount)
	if not added then
		MatchState.AddPlayerChocolate(player, itemId, amount)
		return false, addMessage
	end
	return true, "Chocolate stock replenished"
end

function Service.TryCustomerPurchase(itemId)
	if Config.BalanceApproved ~= true then return false, "Chocolate sale prices are awaiting owner approval" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 then return false, "Invalid customer chocolate" end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false, "No active match" end
	local players = MatchState.GetParticipants()
	if #players == 0 then return false, "No active players" end
	local saleCoins = Config.SaleMatchCash[itemId]
	if Config.PayoutBaseMode ~= "GrossPerPlayer" then return false, "Payout mode is not configured" end
	if not validCount(saleCoins) then return false, "Chocolate sale price is not configured" end
	local percent = Config.PartySalePayoutPercent[#players]
	if not percent then return false, "Party payout is not configured" end
	local perPlayer = math.floor(saleCoins * percent / 100)
	if not validCount(perPlayer) then return false, "Payout is below one Match Cash" end
	local consumed, message = MatchState.ConsumeChocolateStock(itemId, 1)
	if not consumed then return false, message end
	local paid, payment = MatchState.AddMatchCashToParticipants(players, perPlayer)
	if not paid then
		MatchState.AddChocolateStock(itemId, 1)
		return false, payment
	end
	return true, perPlayer
end

function Service.GetProductionState(player)
	local state = MatchState.GetProductionState(player)
	if not state then return nil, "Production data is only available to active match participants" end
	local allowed = getMixableMaterialIds()
	local materials = {}
	for materialId in pairs(allowed) do
		table.insert(materials, {Id = materialId, Count = state.TeamResources[materialId] or 0})
	end
	table.sort(materials, function(a,b) return a.Id < b.Id end)
	state.ProductionAvailable = Config.BalanceApproved == true
	state.MixableMaterials = materials
	state.AvailableChocolates = getChocolateCatalog()
	state.SaleMatchCash = table.clone(Config.SaleMatchCash)
	state.MixOutputCount = Config.MixOutputCount
	return state
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("ProcessCreatureDrop", Service.ProcessCreatureDrop)
	bind("MixChocolate", Service.MixChocolate)
	bind("RestockChocolate", Service.Restock)
	bind("GetProductionState", Service.GetProductionState)
end
return Service