local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.ChocoChaosShared.Config.ShopCatalog)
local MatchState = require(script.Parent.MatchStateService)
local Consumables = require(script.Parent.ConsumableService)
local WeaponRoster = require(ReplicatedStorage.ChocoChaosShared.Config.WeaponRosterConfig)
local ConsumableConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ConsumableConfig)

local Service = {}
local weaponStats = {}
for _, entry in ipairs(WeaponRoster.Weapons) do
	if type(entry.Id) == "string" then weaponStats[entry.Id] = entry end
end
local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function active(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	if type(participants) ~= "table" or table.find(participants, player) == nil then return false end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function nearShop(player, modelName)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	if type(modelName) ~= "string" or #modelName == 0 or #modelName > 64 then return false end
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local model = town and town:FindFirstChild(modelName)
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not model or not humanoidRoot or not humanoidRoot:IsA("BasePart") then return false end
	local shopPosition
	local ok = pcall(function()
		if model:IsA("Model") then
			shopPosition = model:GetPivot().Position
		elseif model:IsA("BasePart") then
			shopPosition = model.Position
		end
	end)
	if not ok or typeof(shopPosition) ~= "Vector3" then return false end
	local playerPosition = humanoidRoot.Position
	if not finiteNumber(playerPosition.X) or not finiteNumber(playerPosition.Y) or not finiteNumber(playerPosition.Z)
		or not finiteNumber(shopPosition.X) or not finiteNumber(shopPosition.Y) or not finiteNumber(shopPosition.Z) then
		return false
	end
	local distance = (playerPosition - shopPosition).Magnitude
	return finiteNumber(distance) and distance <= 40
end

local function validPrice(value)
	return finiteNumber(value) and value > 0 and value == math.floor(value)
end

local function validWeaponStats(stats)
	return type(stats) == "table"
		and finiteNumber(stats.Damage) and stats.Damage > 0
		and finiteNumber(stats.Range) and stats.Range > 0
		and finiteNumber(stats.FireRate) and stats.FireRate > 0
end

function Service.GetCatalog()
	local result = {HealingItems = {}, Weapons = {}}
	if Catalog.BalanceApproved ~= true then return result end
	if ConsumableConfig.BalanceApproved == true then
	for id, item in pairs(Catalog.HealingItems) do
		if type(item) == "table" then
			local definition = ConsumableConfig.Items[item.ConsumableId]
			table.insert(result.HealingItems, {
				Id = id, Name = item.Name or id, Price = item.Price,
				Description = definition and definition.Description or "Match-only consumable",
				Icon = definition and definition.Icon or "＋",
			})
		end
	end
	end
	if WeaponRoster.BalanceApproved == true then
	for id, item in pairs(Catalog.Weapons) do
		local stats = weaponStats[id]
		if type(item) == "table" and stats and validWeaponStats(stats) then
			table.insert(result.Weapons, {
				Id = id, Name = item.Name or id, Price = item.Price,
				Description = tostring(stats.Class or "Weapon") .. "  •  Damage " .. tostring(stats.Damage) .. "  •  Range " .. tostring(stats.Range),
				Class = stats.Class or "Weapon",
			})
		end
	end
	end
	table.sort(result.HealingItems, function(a,b) return a.Name < b.Name end)
	table.sort(result.Weapons, function(a,b) return a.Name < b.Name end)
	return result
end

function Service.PurchaseHealing(player, itemId)
	if Catalog.BalanceApproved ~= true or ConsumableConfig.BalanceApproved ~= true then return false, "Healing shop balance is awaiting owner approval" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 then return false, "Invalid shop item" end
	if not active(player) then return false, "You must be alive in an active match" end
	if not nearShop(player, "Healing Shop") then return false, "Go to the Healing Shop" end
	local item = Catalog.HealingItems[itemId]
	if type(item) ~= "table" or not validPrice(item.Price) or type(item.ConsumableId) ~= "string" then
		return false, "Healing item is not configured"
	end
	local paid, message = MatchState.TrySpendMatchCash(player, item.Price)
	if not paid then return false, message end
	local granted, result = Consumables.Grant(player, item.ConsumableId, 1)
	if not granted then MatchState.AddMatchCash(player, item.Price); return false, result end
	return true, item.Name .. " added to inventory"
end

function Service.PurchaseWeapon(player, itemId)
	if Catalog.BalanceApproved ~= true or WeaponRoster.BalanceApproved ~= true then return false, "Weapon shop balance is awaiting owner approval" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 then return false, "Invalid shop item" end
	if not active(player) then return false, "You must be alive in an active match" end
	if not nearShop(player, "Gun and Weapons Shop") then return false, "Go to the Gun and Weapons Shop" end
	local item = Catalog.Weapons[itemId]
	if type(item) ~= "table" or not validPrice(item.Price) or type(item.ToolTemplate) ~= "string" then
		return false, "Weapon is not configured"
	end
	local folder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
	local template = folder and folder:FindFirstChild(item.ToolTemplate)
	if not template or not template:IsA("Tool") then return false, "Weapon tool asset is unavailable" end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return false, "Player inventory is not ready" end
	if backpack:FindFirstChild(template.Name) or (player.Character and player.Character:FindFirstChild(template.Name)) then
		return false, "You already own this weapon in the current match"
	end
	local stats = weaponStats[itemId]
	if not validWeaponStats(stats) then
		return false, "Weapon combat stats are not configured"
	end
	-- Prepare the Tool before charging. A failed clone/configuration must never
	-- consume the player's match cash.
	local ok, toolOrError = pcall(function()
		local tool = template:Clone()
		tool:SetAttribute("UnlimitedAmmo", true)
		tool:SetAttribute("Damage", stats.Damage)
		tool:SetAttribute("Range", stats.Range)
		tool:SetAttribute("FireRate", stats.FireRate)
		tool:SetAttribute("WeaponClass", type(stats.Class) == "string" and stats.Class or "Blaster")
		tool:SetAttribute("WeaponId", itemId)
		return tool
	end)
	if not ok or not toolOrError then
		warn("[ChocoChaos] Could not prepare shop weapon:", itemId, toolOrError)
		return false, "Weapon could not be prepared"
	end
	local tool = toolOrError
	local paid, message = MatchState.TrySpendMatchCash(player, item.Price)
	if not paid then
		tool:Destroy()
		return false, message
	end
	local parented, parentError = pcall(function() tool.Parent = backpack end)
	if not parented then
		tool:Destroy()
		MatchState.AddMatchCash(player, item.Price)
		warn("[ChocoChaos] Could not deliver purchased weapon:", itemId, parentError)
		return false, "Weapon could not be added to inventory"
	end
	return true, "Weapon purchased"
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetShopCatalog", function() return Service.GetCatalog() end)
	bind("PurchaseHealing", Service.PurchaseHealing)
	bind("PurchaseWeapon", Service.PurchaseWeapon)
end
return Service