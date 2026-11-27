local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.CarryConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local inventories = {}
local selected = {}
local watchedPlayers = {}
local sackInventories = {}
local vacuumOwned = {}
local dropRequestTimes = {}

local function sackInventory(player)
	local slots = sackInventories[player.UserId]
	if not slots then
		slots = table.create(Config.SackSlotCount)
		sackInventories[player.UserId] = slots
	end
	return slots
end

local function sackSnapshot(player)
	local slots, copy = sackInventory(player), {}
	local count = 0
	for index = 1, Config.SackSlotCount do
		local slot = slots[index]
		copy[index] = slot and {Id = slot.Id, Name = slot.Name, Category = slot.Category, Amount = slot.Amount} or false
		if slot then count += 1 end
	end
	return {
		Slots = copy,
		SlotCount = Config.SackSlotCount,
		OccupiedSlots = count,
		StackLimit = Config.SackStackLimit,
	}
end

local function ownsNamedTool(player, name)
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	return (character ~= nil and character:FindFirstChild(name) ~= nil)
		or (backpack ~= nil and backpack:FindFirstChild(name) ~= nil)
end

local function publishSack(player)
	local state = sackSnapshot(player)
	player:SetAttribute("ChocoSackOccupiedSlots", state.OccupiedSlots)
	local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
	local changed = remotes and remotes:FindFirstChild("SackStorageChanged")
	if changed then changed:FireClient(player, state) end
end

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X) and finiteNumber(value.Y) and finiteNumber(value.Z)
end

local function validAmount(value)
	local amount = tonumber(value)
	if not finiteNumber(amount) or amount < 1 or amount ~= math.floor(amount) then return nil end
	return amount
end

local function active(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function inventory(player)
	local slots = inventories[player.UserId]
	if not slots then
		slots = table.create(Config.SlotCount)
		inventories[player.UserId] = slots
	end
	return slots
end

local function snapshot(player)
	local slots, copy = inventory(player), {}
	for i = 1, Config.SlotCount do
		local slot = slots[i]
		copy[i] = slot and {Id = slot.Id, Name = slot.Name, Category = slot.Category, Amount = slot.Amount} or false
	end
	return {Slots = copy, SlotCount = Config.SlotCount, StackLimit = Config.StackLimit, SelectedSlot = selected[player.UserId] or 1}
end

local function publish(player)
	player:SetAttribute("ChocoInventorySlotCount", (function()
		local count = 0
		for i = 1, Config.SlotCount do if inventory(player)[i] then count += 1 end end
		return count
	end)())
	local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
	local changed = remotes and remotes:FindFirstChild("InventoryChanged")
	if changed then changed:FireClient(player, snapshot(player)) end
end

function Service.GetInventory(player)
	if not active(player) then return nil, "Not in an active match" end
	return snapshot(player)
end

function Service.AddItem(player, id, name, category, amount)
	if not active(player) then return false, "Not in an active match" end
	if type(id) ~= "string" or #id < 1 or #id > 48 or type(category) ~= "string" or not Config.StackableCategories[category] then
		return false, "Only zombie, wood and metal items fit these slots"
	end
	amount = validAmount(amount)
	if not amount or amount > Config.SlotCount * Config.StackLimit then return false, "Invalid amount" end
	local slots = inventory(player)
	local capacity = 0
	for i = 1, Config.SlotCount do
		local slot = slots[i]
		if not slot then
			capacity += Config.StackLimit
		elseif slot.Id == id and slot.Category == category then
			capacity += math.max(0, Config.StackLimit - slot.Amount)
		end
	end
	if capacity < amount then
		return false, "Not enough free space. Six slots maximum; each stack holds twelve.", snapshot(player)
	end
	local remaining = amount
	for i = 1, Config.SlotCount do
		local slot = slots[i]
		if slot and slot.Id == id and slot.Category == category and slot.Amount < Config.StackLimit then
			local add = math.min(remaining, Config.StackLimit - slot.Amount)
			slot.Amount += add
			remaining -= add
		end
	end
	for i = 1, Config.SlotCount do
		if remaining <= 0 then break end
		if not slots[i] then
			local add = math.min(remaining, Config.StackLimit)
			slots[i] = {Id = id, Name = string.sub(tostring(name or id), 1, 48), Category = category, Amount = add}
			remaining -= add
		end
	end
	publish(player)
	return true, snapshot(player)
end

function Service.RemoveItem(player, id, amount)
	if not active(player) then return false, "Not in an active match" end
	if type(id) ~= "string" or #id < 1 or #id > 48 then return false, "Invalid item id" end
	amount = validAmount(amount)
	if not amount or amount > Config.SlotCount * Config.StackLimit then return false, "Invalid amount" end
	local slots = inventory(player)
	local available = 0
	for i = 1, Config.SlotCount do
		local slot = slots[i]
		if slot and slot.Id == id then available += slot.Amount end
	end
	if available < amount then return false, "Not enough items" end
	local remaining = amount
	for i = Config.SlotCount, 1, -1 do
		local slot = slots[i]
		if slot and slot.Id == id then
			local take = math.min(remaining, slot.Amount)
			slot.Amount -= take
			remaining -= take
			if slot.Amount <= 0 then slots[i] = nil end
			if remaining == 0 then break end
		end
	end
	publish(player)
	return true, snapshot(player)
end

function Service.SelectSlot(player, index)
	if not active(player) then return false, "Not in an active match" end
	index = tonumber(index)
	if not finiteNumber(index) or index ~= math.floor(index) or index < 1 or index > Config.SlotCount then return false, "Invalid slot" end
	selected[player.UserId] = index
	publish(player)
	return true, snapshot(player)
end

function Service.DropItem(player, index, amount)
	if not active(player) then return false, "Not in an active match" end
	index, amount = tonumber(index), validAmount(amount)
	if not finiteNumber(index) or index ~= math.floor(index) or index < 1 or index > Config.SlotCount or not amount or amount > Config.StackLimit then
		return false, "Invalid drop request"
	end
	local slot = inventory(player)[index]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not slot or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") or amount > slot.Amount then
		return false, "Selected slot does not contain that amount or your character is unavailable"
	end
	if not finiteVector3(root.Position) or not finiteVector3(root.CFrame.LookVector)
		or not finiteNumber(Config.DropDistance) or Config.DropDistance <= 0 then
		return false, "Drop position is unavailable"
	end
	local dropPosition = root.Position + root.CFrame.LookVector * Config.DropDistance + Vector3.new(0, 2, 0)
	if not finiteVector3(dropPosition) then return false, "Drop position is unavailable" end
	local now = os.clock()
	local lastDrop = dropRequestTimes[player.UserId]
	if lastDrop and now - lastDrop < 0.5 then return false, "Please wait before dropping another item" end
	dropRequestTimes[player.UserId] = now
	local pickup = Instance.new("Part")
	pickup.Name, pickup.Shape, pickup.Size = "ChocoCarryPickup", Enum.PartType.Ball, Vector3.new(1.4, 1.4, 1.4)
	pickup.CanCollide, pickup.CanTouch, pickup.CanQuery = true, true, true
	pickup.Anchored, pickup.Position = false, dropPosition
	pickup.Color = slot.Category == "Wood" and Color3.fromRGB(156, 105, 65) or slot.Category == "Metal" and Color3.fromRGB(164, 177, 184) or Color3.fromRGB(105, 173, 93)
	pickup:SetAttribute("CarryItemId", slot.Id)
	pickup:SetAttribute("CarryItemName", slot.Name)
	pickup:SetAttribute("CarryCategory", slot.Category)
	pickup:SetAttribute("CarryAmount", amount)
	pickup.Parent = workspace:FindFirstChild("ChocoChaosCarryPickups") or workspace
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance = "Collect", slot.Name .. " x" .. amount, 0.25, 9
	prompt.Parent = pickup
	local claimed = false
	prompt.Triggered:Connect(function(other)
		if claimed or not pickup.Parent or not pickup:IsA("BasePart") then return end
		if not active(other) then return end
		local character = other.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return end
		-- ProximityPrompt.Triggered must not be trusted as proof of distance:
		-- exploit clients can invoke prompt events without physically reaching them.
		local distance = (root.Position - pickup.Position).Magnitude
		if not finiteNumber(distance) or distance > 12 then return end
		local ok = Service.AddItem(other, slot.Id, slot.Name, slot.Category, amount)
		if ok then claimed = true; pickup:Destroy() end
	end)
	slot.Amount -= amount
	if slot.Amount == 0 then inventory(player)[index] = nil end
	publish(player)
	task.delay(Config.PickupLifetimeSeconds, function() if pickup.Parent then pickup:Destroy() end end)
	return true, "Dropped " .. slot.Name .. " x" .. amount
end

local function giveStarterSack(player)
	local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not backpack then return end
	if backpack:FindFirstChild(Config.StarterSackName) or (player.Character and player.Character:FindFirstChild(Config.StarterSackName)) then return end
	local carryTools = ServerStorage:FindFirstChild("ChocoChaosCarryTools")
	local template = carryTools and carryTools:FindFirstChild(Config.StarterSackName)
	local tool
	if template and template:IsA("Tool") and template:FindFirstChild("Handle") then
		tool = template:Clone()
	else
		tool = Instance.new("Tool")
		tool.Name = Config.StarterSackName
		tool.RequiresHandle = false
	end
	tool.Name = Config.StarterSackName
	tool.CanBeDropped = false
	tool.ToolTip = "Starter Sack • 6 separate storage slots"
	tool:SetAttribute("EquipmentType", "Sack")
	tool:SetAttribute("SackCapacity", Config.StarterSackCapacity)
	tool.Parent = backpack
end

local function giveVacuumBag(player)
	if not vacuumOwned[player.UserId] then return false, "Vacuum Bag is not owned" end
	local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not backpack then return false, "Player backpack is unavailable" end
	if ownsNamedTool(player, Config.VacuumBagName) then return true, "Vacuum Bag already available" end
	local carryTools = ServerStorage:FindFirstChild("ChocoChaosCarryTools")
	local template = carryTools and carryTools:FindFirstChild(Config.VacuumBagName)
	if not template or not template:IsA("Tool") or not template:FindFirstChild("Handle") then
		return false, "Vacuum Bag model is missing; run GenerateCarryAndSalvageModels.luau"
	end
	local tool = template:Clone()
	tool.Name = Config.VacuumBagName
	tool.CanBeDropped = false
	tool.ToolTip = "Vacuum Bag • captures up to 15 eligible zombies"
	tool:SetAttribute("EquipmentType", "VacuumBag")
	tool:SetAttribute("VacuumCapacity", Config.VacuumBagCapacity)
	tool.Parent = backpack
	return true, "Vacuum Bag equipped in inventory"
end

function Service.HasVacuumBag(player, equippedOnly)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	if equippedOnly then
		local character = player.Character
		local tool = character and character:FindFirstChild(Config.VacuumBagName)
		return tool ~= nil and tool:IsA("Tool") and tool:GetAttribute("EquipmentType") == "VacuumBag"
	end
	return ownsNamedTool(player, Config.VacuumBagName)
end

local function notifyVacuumGranted(player, message)
	local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
	local result = remotes and remotes:FindFirstChild("CarryEquipmentResult")
	if result then result:FireClient(player, "Vacuum", true, message) end
end

function Service.GrantVacuumBag(player)
	if not active(player) then return false, "You are not in an active match" end
	if Service.HasVacuumBag(player, false) then
		vacuumOwned[player.UserId] = true
		local message = "You already have a Vacuum Bag"
		notifyVacuumGranted(player, message)
		return true, message
	end
	vacuumOwned[player.UserId] = true
	local ok, message = giveVacuumBag(player)
	if not ok then vacuumOwned[player.UserId] = nil; return false, message end
	notifyVacuumGranted(player, message)
	return true, message
end

function Service.GetSackStorage(player)
	if not active(player) then return nil, "Not in an active match" end
	if not ownsNamedTool(player, Config.StarterSackName) then return nil, "Starter Sack is unavailable" end
	return sackSnapshot(player)
end

function Service.StoreSelectedToSack(player, handSlotIndex)
	if not active(player) then return false, "You are not in an active match" end
	if not ownsNamedTool(player, Config.StarterSackName) then return false, "Starter Sack is unavailable" end
	handSlotIndex = tonumber(handSlotIndex)
	if not finiteNumber(handSlotIndex) or handSlotIndex ~= math.floor(handSlotIndex)
		or handSlotIndex < 1 or handSlotIndex > Config.SlotCount then
		return false, "Select a valid hand slot"
	end
	local handSlots = inventory(player)
	local item = handSlots[handSlotIndex]
	if not item then return false, "The selected hand slot is empty" end
	if not Config.StackableCategories[item.Category] then return false, "This item cannot be stored in the Starter Sack" end

	local bagSlots = sackInventory(player)
	local matchingStacks, emptySlots = {}, {}
	local availableCapacity = 0
	for index = 1, Config.SackSlotCount do
		local stored = bagSlots[index]
		if stored and stored.Id == item.Id and stored.Category == item.Category then
			table.insert(matchingStacks, stored)
			availableCapacity += math.max(0, Config.SackStackLimit - stored.Amount)
		elseif not stored then
			table.insert(emptySlots, index)
			availableCapacity += Config.SackStackLimit
		end
	end
	if availableCapacity < item.Amount then
		if #matchingStacks > 0 then return false, "Starter Sack has no remaining space for that stack" end
		return false, "Starter Sack is full: six different item slots maximum"
	end

	-- Fill every existing matching stack first, then use empty slots for any
	-- remaining amount. Capacity is checked before mutation so the hand slot
	-- is never lost on a failed transfer.
	local remaining = item.Amount
	for _, stored in ipairs(matchingStacks) do
		if remaining <= 0 then break end
		local add = math.min(remaining, math.max(0, Config.SackStackLimit - stored.Amount))
		stored.Amount += add
		remaining -= add
	end
	for _, emptyIndex in ipairs(emptySlots) do
		if remaining <= 0 then break end
		local add = math.min(remaining, Config.SackStackLimit)
		bagSlots[emptyIndex] = {
			Id = item.Id,
			Name = item.Name,
			Category = item.Category,
			Amount = add,
		}
		remaining -= add
	end
	handSlots[handSlotIndex] = nil
	publish(player)
	publishSack(player)
	return true, string.format("Stored %s x%d in Starter Sack", item.Name, item.Amount)
end

function Service.WithdrawFromSack(player, sackSlotIndex)
	if not active(player) then return false, "You are not in an active match" end
	if not ownsNamedTool(player, Config.StarterSackName) then return false, "Starter Sack is unavailable" end
	sackSlotIndex = tonumber(sackSlotIndex)
	if not finiteNumber(sackSlotIndex) or sackSlotIndex ~= math.floor(sackSlotIndex)
		or sackSlotIndex < 1 or sackSlotIndex > Config.SackSlotCount then
		return false, "Select a valid sack slot"
	end
	local bagSlots = sackInventory(player)
	local item = bagSlots[sackSlotIndex]
	if not item then return false, "That sack slot is empty" end
	local ok, result = Service.AddItem(player, item.Id, item.Name, item.Category, item.Amount)
	if not ok then return false, result end
	bagSlots[sackSlotIndex] = nil
	publishSack(player)
	return true, string.format("Moved %s x%d to hand slots", item.Name, item.Amount)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	local changed = remotes:FindFirstChild("InventoryChanged")
	if changed and not changed:IsA("RemoteEvent") then changed:Destroy(); changed = nil end
	if not changed then changed = Instance.new("RemoteEvent") end
	changed.Name, changed.Parent = "InventoryChanged", remotes
	bind("GetInventory", Service.GetInventory)
	bind("SelectInventorySlot", Service.SelectSlot)
	bind("DropInventoryItem", Service.DropItem)
	bind("GetSackStorage", Service.GetSackStorage)
	bind("StoreSelectedToSack", Service.StoreSelectedToSack)
	bind("WithdrawFromSack", Service.WithdrawFromSack)
	local sackChanged = remotes:FindFirstChild("SackStorageChanged")
	if sackChanged and not sackChanged:IsA("RemoteEvent") then sackChanged:Destroy(); sackChanged = nil end
	if not sackChanged then sackChanged = Instance.new("RemoteEvent") end
	sackChanged.Name, sackChanged.Parent = "SackStorageChanged", remotes
	local function setupPlayer(player)
		if not watchedPlayers[player.UserId] then
			watchedPlayers[player.UserId] = true
			player.CharacterAdded:Connect(function()
				task.defer(function()
					if active(player) then
						inventory(player)
						sackInventory(player)
						giveStarterSack(player)
						if vacuumOwned[player.UserId] then giveVacuumBag(player) end
						publish(player)
						publishSack(player)
					end
				end)
			end)
		end
		if active(player) then
			inventory(player)
			sackInventory(player)
			giveStarterSack(player)
			if vacuumOwned[player.UserId] then giveVacuumBag(player) end
			publish(player)
			publishSack(player)
		end
	end
	MatchState.PlayerJoined:Connect(setupPlayer)
	for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end
	Players.PlayerAdded:Connect(setupPlayer)
	MatchState.MatchEnded:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			inventories[player.UserId], selected[player.UserId], sackInventories[player.UserId], vacuumOwned[player.UserId] = nil, nil, nil, nil
			dropRequestTimes[player.UserId] = nil
			player:SetAttribute("ChocoInventorySlotCount", 0)
			player:SetAttribute("ChocoSackOccupiedSlots", 0)
			for _, container in pairs({player.Character, player:FindFirstChildOfClass("Backpack"), player:FindFirstChild("StarterGear")}) do
				if container then
					for _, name in ipairs({Config.StarterSackName, Config.VacuumBagName}) do
						local tool = container:FindFirstChild(name)
						if tool then tool:Destroy() end
					end
				end
			end
		end
		table.clear(inventories)
		table.clear(selected)
		table.clear(sackInventories)
		table.clear(vacuumOwned)
		table.clear(dropRequestTimes)
		local folder = workspace:FindFirstChild("ChocoChaosCarryPickups")
		if folder then folder:ClearAllChildren() end
	end)
	Players.PlayerRemoving:Connect(function(player)
		-- Keep match inventory by UserId while the reserved server's rejoin
		-- window is open. Only Player-instance listeners/throttles are retired.
		watchedPlayers[player.UserId] = nil
		dropRequestTimes[player.UserId] = nil
	end)
end

return Service
