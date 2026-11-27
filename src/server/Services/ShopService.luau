local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.ChocoChaosShared.Config.ShopCatalog)
local MatchState = require(script.Parent.MatchStateService)
local Consumables = require(script.Parent.ConsumableService)
local WeaponRoster = require(ReplicatedStorage.ChocoChaosShared.Config.WeaponRosterConfig)
local ConsumableConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ConsumableConfig)

local Service = {}
local weaponRestoreBound = {}
local purchaseBusy = {}
local weaponStats = {}
for _, entry in ipairs(WeaponRoster.Weapons) do
	if type(entry.Id) == "string" then weaponStats[entry.Id] = entry end
end
local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function isInMatch(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function active(player)
	if not isInMatch(player) then return false end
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

local function createWeaponTool(itemId)
	local item = Catalog.Weapons[itemId]
	local stats = weaponStats[itemId]
	-- Match ownership is independent of shop price approval. Loot grants use
	-- the stable weapon roster ID, whose template is the same ID unless the
	-- optional shop catalog explicitly maps it elsewhere.
	local templateName = type(item) == "table" and type(item.ToolTemplate) == "string"
		and item.ToolTemplate or itemId
	if not validWeaponStats(stats) then return nil end
	local folder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
	local template = folder and folder:FindFirstChild(templateName)
	if not template or not template:IsA("Tool") then return nil end
	local ok, tool = pcall(function()
		local clone = template:Clone()
		clone:SetAttribute("UnlimitedAmmo", true)
		clone:SetAttribute("Damage", stats.Damage)
		clone:SetAttribute("Range", stats.Range)
		clone:SetAttribute("FireRate", stats.FireRate)
		clone:SetAttribute("WeaponClass", type(stats.Class) == "string" and stats.Class or "Blaster")
		clone:SetAttribute("WeaponId", itemId)
		return clone
	end)
	if not ok then
		warn("[ChocoChaos] Could not prepare match weapon:", itemId, tool)
		return nil
	end
	return tool
end

local function hasWeaponTool(player, toolName)
	for _, container in ipairs({player.Character, player:FindFirstChildOfClass("Backpack")}) do
		if container and container:FindFirstChild(toolName) then return true end
	end
	return false
end

local function restoreMatchWeapons(player)
	task.spawn(function()
		local backpack = player:WaitForChild("Backpack", 8)
		if not backpack or not isInMatch(player) or WeaponRoster.BalanceApproved ~= true then return end
		for _, itemId in ipairs(MatchState.GetPlayerWeapons(player)) do
			if not isInMatch(player) then return end
			local item = Catalog.Weapons[itemId]
			local templateName = type(item) == "table" and type(item.ToolTemplate) == "string"
				and item.ToolTemplate or itemId
			if weaponStats[itemId] and not hasWeaponTool(player, templateName) then
				local tool = createWeaponTool(itemId)
				if tool then tool.Parent = backpack end
			end
		end
	end)
end

local function bindWeaponRestore(player)
	if not weaponRestoreBound[player] then
		weaponRestoreBound[player] = true
		player.CharacterAdded:Connect(function()
			task.delay(0.25, function()
				if player.Parent == Players then restoreMatchWeapons(player) end
			end)
		end)
	end
	restoreMatchWeapons(player)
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

local function purchaseHealing(player, itemId)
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
	local callOk, granted, result = pcall(Consumables.Grant, player, item.ConsumableId, 1)
	if not callOk or not granted then
		MatchState.AddMatchCash(player, item.Price)
		if not callOk then
			warn("[ChocoChaos] Healing purchase grant failed unexpectedly:", player.UserId, itemId, granted)
			return false, "Healing item could not be added to inventory"
		end
		return false, result
	end
	return true, (item.Name or itemId) .. " added to inventory"
end

local function purchaseWeapon(player, itemId)
	if Catalog.BalanceApproved ~= true or WeaponRoster.BalanceApproved ~= true then return false, "Weapon shop balance is awaiting owner approval" end
	if type(itemId) ~= "string" or #itemId == 0 or #itemId > 64 then return false, "Invalid shop item" end
	if not active(player) then return false, "You must be alive in an active match" end
	if not nearShop(player, "Gun and Weapons Shop") then return false, "Go to the Gun and Weapons Shop" end
	local item = Catalog.Weapons[itemId]
	if type(item) ~= "table" or not validPrice(item.Price) or type(item.ToolTemplate) ~= "string" then
		return false, "Weapon is not configured"
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return false, "Player inventory is not ready" end
	if table.find(MatchState.GetPlayerWeapons(player), itemId) or hasWeaponTool(player, item.ToolTemplate) then
		return false, "You already own this weapon in the current match"
	end
	local tool = createWeaponTool(itemId)
	if not tool then return false, "Weapon tool or combat stats are unavailable" end
	local paid, message = MatchState.TrySpendMatchCash(player, item.Price)
	if not paid then tool:Destroy(); return false, message end
	local parented, parentError = pcall(function() tool.Parent = backpack end)
	if not parented then
		tool:Destroy()
		MatchState.AddMatchCash(player, item.Price)
		warn("[ChocoChaos] Could not deliver purchased weapon:", itemId, parentError)
		return false, "Weapon could not be added to inventory"
	end
	local recordCallOk, recorded, recordMessage = pcall(MatchState.AddPlayerWeapon, player, itemId)
	if not recordCallOk or not recorded then
		tool:Destroy()
		MatchState.AddMatchCash(player, item.Price)
		if not recordCallOk then
			warn("[ChocoChaos] Weapon ownership registration failed unexpectedly:", player.UserId, itemId, recorded)
			return false, "Weapon could not be registered for rejoin"
		end
		return false, recordMessage or "Weapon could not be registered for rejoin"
	end
	return true, "Weapon purchased"
end

local function withPurchaseLock(player, callback)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false, "Player is not connected"
	end
	if purchaseBusy[player] then return false, "A shop purchase is already processing" end
	purchaseBusy[player] = true
	local ok, success, message = pcall(callback)
	purchaseBusy[player] = nil
	if not ok then
		warn("[ChocoChaos] Match shop purchase failed unexpectedly:", player.UserId, success)
		return false, "Purchase could not be completed. Please try again."
	end
	return success, message
end

function Service.PurchaseHealing(player, itemId)
	return withPurchaseLock(player, function() return purchaseHealing(player, itemId) end)
end

function Service.PurchaseWeapon(player, itemId)
	return withPurchaseLock(player, function() return purchaseWeapon(player, itemId) end)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetShopCatalog", function() return Service.GetCatalog() end)
	bind("PurchaseHealing", Service.PurchaseHealing)
	bind("PurchaseWeapon", Service.PurchaseWeapon)
	MatchState.PlayerJoined:Connect(bindWeaponRestore)
	MatchState.MatchEnded:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			for _, itemId in ipairs(MatchState.GetPlayerWeapons(player)) do
				local item = Catalog.Weapons[itemId]
				local toolName = type(item) == "table" and type(item.ToolTemplate) == "string"
					and item.ToolTemplate or itemId
				if type(toolName) == "string" then
					for _, container in ipairs({player.Character, player:FindFirstChildOfClass("Backpack"), player:FindFirstChild("StarterGear")}) do
						local tool = container and container:FindFirstChild(toolName)
						if tool and tool:IsA("Tool") then tool:Destroy() end
					end
				end
			end
		end
	end)
	for _, player in ipairs(Players:GetPlayers()) do if isInMatch(player) then bindWeaponRestore(player) end end
	Players.PlayerRemoving:Connect(function(player)
		weaponRestoreBound[player] = nil
		purchaseBusy[player] = nil
	end)
end
return Service