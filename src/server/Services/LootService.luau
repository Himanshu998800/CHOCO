local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.LootConfig)
local MatchState = require(script.Parent.MatchStateService)
local Consumables = require(script.Parent.ConsumableService)
local WeaponRoster = require(ReplicatedStorage.ChocoChaosShared.Config.WeaponRosterConfig)
local CarryInventory = require(script.Parent.CarryInventoryService)
local weaponStats = {}
for _, entry in ipairs(WeaponRoster.Weapons) do weaponStats[entry.Id] = entry end

local Service = {}
local resultRemote

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end
local function validAmount(value)
	return finiteNumber(value) and value > 0 and value == math.floor(value)
end
local function finitePosition(part)
	if not part or not part:IsA("BasePart") then return false end
	local p = part.Position
	return finiteNumber(p.X) and finiteNumber(p.Y) and finiteNumber(p.Z)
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
local function findHost(model)
	local foundation = model:FindFirstChild("Foundation", true)
	if foundation and foundation:IsA("BasePart") then return foundation end
	local primary = model.PrimaryPart
	if primary and primary:IsA("BasePart") then return primary end
	return model:FindFirstChildWhichIsA("BasePart", true)
end
local function chooseEntry(tableConfig)
	if type(tableConfig) ~= "table" or type(tableConfig.Entries) ~= "table" then return nil end
	local total = 0
	for _, entry in ipairs(tableConfig.Entries) do
		if type(entry) == "table" and finiteNumber(entry.Weight) and entry.Weight > 0 then
			local nextTotal = total + entry.Weight
			if not finiteNumber(nextTotal) then return nil end
			total = nextTotal
		end
	end
	if total <= 0 then return nil end
	local roll = math.random() * total
	for _, entry in ipairs(tableConfig.Entries) do
		if type(entry) == "table" and finiteNumber(entry.Weight) and entry.Weight > 0 then
			roll -= entry.Weight
			if roll <= 0 then return entry end
		end
	end
	return nil
end

local function grant(player, reward)
	if type(reward) ~= "table" then return false, "Loot reward is invalid" end
	local rewardType = reward.Type
	if rewardType == "Resource" then
		if type(reward.Id) ~= "string" or #reward.Id == 0 or #reward.Id > 64 or not validAmount(reward.Amount) then return false, "Resource reward is not configured" end
		local ok, value = MatchState.AddTeamResource(reward.Id, reward.Amount)
		return ok, ok and (reward.Id .. " +" .. reward.Amount) or value
	elseif rewardType == "Chocolate" then
		if type(reward.Id) ~= "string" or #reward.Id == 0 or #reward.Id > 64 or not validAmount(reward.Amount) then return false, "Chocolate reward is not configured" end
		local catalog = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
		local chocolate = catalog and catalog:FindFirstChild(reward.Id)
		if not chocolate or not chocolate:IsA("Model") then return false, "Chocolate reward asset is unavailable" end
		local ok, value = MatchState.AddPlayerChocolate(player, reward.Id, reward.Amount)
		return ok, ok and (reward.Id .. " +" .. reward.Amount) or value
	elseif rewardType == "Healing" then
		if not finiteNumber(reward.HealAmount) or reward.HealAmount <= 0 then return false, "Healing reward is not configured" end
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 or humanoid.Health >= humanoid.MaxHealth then return false, "Healing is not needed right now" end
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + reward.HealAmount)
		return true, "Healing chocolate used"
	elseif rewardType == "Consumable" then
		if type(reward.Id) ~= "string" or #reward.Id == 0 or #reward.Id > 64 or not validAmount(reward.Amount) then return false, "Consumable reward is not configured" end
		local ok, value = Consumables.Grant(player, reward.Id, reward.Amount)
		return ok, ok and (reward.Id .. " +" .. reward.Amount) or value
	elseif rewardType == "Equipment" then
		if reward.Id == "VacuumBag" then
			return CarryInventory.GrantVacuumBag(player)
		end
		return false, "Unknown carry equipment reward"
	elseif rewardType == "Weapon" then
		if WeaponRoster.BalanceApproved ~= true then return false, "Weapon rewards are awaiting balance approval" end
		if type(reward.ToolTemplate) ~= "string" or #reward.ToolTemplate == 0 or #reward.ToolTemplate > 64 then
			return false, "Weapon reward is not configured"
		end
		local stats = weaponStats[reward.ToolTemplate]
		if type(stats) ~= "table" then return false, "Weapon combat stats are unavailable" end
		local folder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
		local template = folder and folder:FindFirstChild(reward.ToolTemplate)
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not template or not template:IsA("Tool") or not backpack then return false, "Weapon reward asset is unavailable" end
		-- Keep loot-granted weapons in the same match-only ownership registry
		-- as shop purchases so same-reserved-server rejoin/respawn restores them.
		if table.find(MatchState.GetPlayerWeapons(player), reward.ToolTemplate) then
			return false, "You already own this match weapon"
		end
		if backpack:FindFirstChild(template.Name) or (player.Character and player.Character:FindFirstChild(template.Name)) then return false, "You already have this weapon" end
		if not stats or not finiteNumber(stats.Damage) or stats.Damage <= 0
			or not finiteNumber(stats.Range) or stats.Range <= 0
			or not finiteNumber(stats.FireRate) or stats.FireRate <= 0 then
			return false, "Weapon combat stats are unavailable"
		end
		local ok, toolOrError = pcall(function()
			local tool = template:Clone()
			tool:SetAttribute("UnlimitedAmmo", true)
			tool:SetAttribute("Damage", stats.Damage)
			tool:SetAttribute("Range", stats.Range)
			tool:SetAttribute("FireRate", stats.FireRate)
			tool:SetAttribute("WeaponClass", type(stats.Class) == "string" and stats.Class or "Blaster")
			tool:SetAttribute("WeaponId", reward.ToolTemplate)
			return tool
		end)
		if not ok or not toolOrError then
			warn("[ChocoChaos] Could not prepare loot weapon:", reward.ToolTemplate, toolOrError)
			return false, "Weapon reward could not be prepared"
		end
		local tool = toolOrError
		local registered, registerError = MatchState.AddPlayerWeapon(player, reward.ToolTemplate)
		if not registered then
			tool:Destroy()
			return false, registerError or "Weapon ownership could not be recorded"
		end
		local delivered, deliveryError = pcall(function() tool.Parent = backpack end)
		if not delivered then
			MatchState.RemovePlayerWeapon(player, reward.ToolTemplate)
			tool:Destroy()
			warn("[ChocoChaos] Could not deliver loot weapon:", reward.ToolTemplate, deliveryError)
			return false, "Weapon reward could not be added to inventory"
		end
		return true, "Weapon found: " .. template.Name
	end
	return false, "Unknown loot reward type"
end

function Service.Search(player, model, tableConfig)
	if Config.BalanceApproved ~= true then return false, "Loot rewards are awaiting owner approval" end
	if not inMatch(player) then return false, "You are not in an active match" end
	if typeof(model) ~= "Instance" or not model:IsA("Model") then return false, "Loot location unavailable" end
	local host = findHost(model)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not host or not root or not finitePosition(root) or not finitePosition(host) then return false, "Loot location unavailable" end
	local distance = (root.Position - host.Position).Magnitude
	if not finiteNumber(distance) or distance > 14 then return false, "Move closer to search" end
	if not model:IsDescendantOf(workspace) then return false, "Loot location unavailable" end
	local configuredId = model:GetAttribute("LootLocationId")
	local locationId = configuredId
	if configuredId == nil then locationId = (model.Parent and model.Parent.Name or "Loot") .. ":" .. model.Name end
	if type(locationId) ~= "string" or #locationId == 0 or #locationId > 128 then return false, "Loot location is not configured" end
	if MatchState.HasLootedLocation(locationId) then return false, "This location has already been searched" end
	local entry = chooseEntry(tableConfig)
	if not entry then return false, "No loot table configured for this location" end
	if not MatchState.MarkLootedLocation(locationId) then return false, "This location has already been searched" end
	local callOk, ok, message = pcall(grant, player, entry.Reward)
	if not callOk then
		MatchState.UnmarkLootedLocation(locationId)
		warn("[ChocoChaos] Loot reward grant failed:", model:GetFullName(), ok)
		return false, "Loot reward could not be granted"
	end
	if not ok then MatchState.UnmarkLootedLocation(locationId); return false, message end
	return true, message
end

local function attachPrompt(model, tableConfig, action)
	if Config.BalanceApproved ~= true then return end
	if type(tableConfig) ~= "table" or type(tableConfig.Entries) ~= "table" or #tableConfig.Entries == 0 then return end
	local host = findHost(model)
	if not host or not host:IsA("BasePart") then return end
	local prompt = host:FindFirstChild("ChocoChaosLootPrompt")
	if prompt then prompt:Destroy() end
	prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "ChocoChaosLootPrompt", action, model.Name
	prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.4, 10, false
	prompt.Parent = host
	prompt.Triggered:Connect(function(player)
		local ok, message = Service.Search(player, model, tableConfig)
		if resultRemote then resultRemote:FireClient(player, ok, message) end
	end)
end

function Service.Init()
	local root = workspace:WaitForChild("ChocoChaos_Phase1")
	local town = root:FindFirstChild("Town")
	if not town then return end
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	resultRemote = remotes:FindFirstChild("LootResult")
	if resultRemote and not resultRemote:IsA("RemoteEvent") then resultRemote:Destroy(); resultRemote = nil end
	if not resultRemote then resultRemote = Instance.new("RemoteEvent") end
	resultRemote.Name, resultRemote.Parent = "LootResult", remotes

	local homes = town:FindFirstChild("NPC Homes - loot locations")
	if homes then
		for _, model in ipairs(homes:GetChildren()) do
			if model:IsA("Model") then attachPrompt(model, Config.Homes[model.Name] or Config.DefaultHome, "Search Home") end
		end
	end
	local chests = town:FindFirstChild("Rare Chests")
	if chests then
		for _, model in ipairs(chests:GetChildren()) do
			if model:IsA("Model") then attachPrompt(model, Config.Chests[model.Name] or Config.DefaultChest, "Open Chest") end
		end
	end
	local ammoCrates = town:FindFirstChild("Ammo Supply Crates")
	if ammoCrates then
		for _, model in ipairs(ammoCrates:GetChildren()) do
			if model:IsA("Model") then attachPrompt(model, Config.AmmoCrates[model.Name] or Config.DefaultAmmoCrate, "Open Ammo Crate") end
		end
	end
end
return Service