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
local function active(player)
	local state = MatchState.GetState()
	return state.Active and table.find(MatchState.GetParticipants(), player) ~= nil
end
local function nearShop(player, modelName)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local model = town and town:FindFirstChild(modelName)
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	return model and humanoidRoot and (humanoidRoot.Position - model:GetPivot().Position).Magnitude <= 40
end
local function validPrice(value)
	return type(value) == "number" and value > 0 and value == math.floor(value)
end

function Service.GetCatalog()
	local result = {HealingItems = {}, Weapons = {}}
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
	for id, item in pairs(Catalog.Weapons) do
		if type(item) == "table" then
			local stats = weaponStats[id]
			table.insert(result.Weapons, {
				Id = id, Name = item.Name or id, Price = item.Price,
				Description = stats and (tostring(stats.Class or "Weapon") .. "  •  Damage " .. tostring(stats.Damage) .. "  •  Range " .. tostring(stats.Range)) or "Match-only weapon",
				Class = stats and stats.Class or "Weapon",
			})
		end
	end
	table.sort(result.HealingItems, function(a,b) return a.Name < b.Name end)
	table.sort(result.Weapons, function(a,b) return a.Name < b.Name end)
	return result
end

function Service.PurchaseHealing(player, itemId)
	if not active(player) then return false, "You are not in an active match" end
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
	if not active(player) then return false, "You are not in an active match" end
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
	if not stats or type(stats.Damage) ~= "number" or type(stats.Range) ~= "number" or type(stats.FireRate) ~= "number" then
		return false, "Weapon combat stats are not configured"
	end
	local paid, message = MatchState.TrySpendMatchCash(player, item.Price)
	if not paid then return false, message end
	local tool = template:Clone()
	tool:SetAttribute("UnlimitedAmmo", true)
	tool:SetAttribute("Damage", stats.Damage)
	tool:SetAttribute("Range", stats.Range)
	tool:SetAttribute("FireRate", stats.FireRate)
	tool:SetAttribute("WeaponClass", stats.Class or "Blaster")
	tool:SetAttribute("WeaponId", itemId)
	tool.Parent = backpack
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