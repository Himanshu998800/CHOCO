local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.CarryConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local inventories = {}
local selected = {}
local watchedPlayers = {}

local function active(player)
	local state = MatchState.GetState()
	return state.Active and table.find(MatchState.GetParticipants(), player) ~= nil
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
	amount = tonumber(amount)
	if not amount or amount < 1 or amount ~= math.floor(amount) then return false, "Invalid amount" end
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
	if type(id) ~= "string" then return false, "Invalid item id" end
	amount = tonumber(amount)
	if not amount or amount < 1 or amount ~= math.floor(amount) then return false, "Invalid amount" end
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
	if not index or index ~= math.floor(index) or index < 1 or index > Config.SlotCount then return false, "Invalid slot" end
	selected[player.UserId] = index
	publish(player)
	return true, snapshot(player)
end

function Service.DropItem(player, index, amount)
	if not active(player) then return false, "Not in an active match" end
	index, amount = tonumber(index), tonumber(amount)
	if not index or index ~= math.floor(index) or index < 1 or index > Config.SlotCount or not amount or amount < 1 or amount ~= math.floor(amount) then
		return false, "Invalid drop request"
	end
	local slot = inventory(player)[index]
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not slot or not root or amount > slot.Amount then return false, "Selected slot does not contain that amount" end
	local pickup = Instance.new("Part")
	pickup.Name, pickup.Shape, pickup.Size = "ChocoCarryPickup", Enum.PartType.Ball, Vector3.new(1.4, 1.4, 1.4)
	pickup.Anchored, pickup.Position = false, root.Position + root.CFrame.LookVector * Config.DropDistance + Vector3.new(0, 2, 0)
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
		if claimed then return end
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

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	local changed = remotes:FindFirstChild("InventoryChanged") or Instance.new("RemoteEvent")
	changed.Name, changed.Parent = "InventoryChanged", remotes
	bind("GetInventory", Service.GetInventory)
	bind("SelectInventorySlot", Service.SelectSlot)
	bind("DropInventoryItem", Service.DropItem)
	local function setupPlayer(player)
		if not watchedPlayers[player.UserId] then
			watchedPlayers[player.UserId] = true
			player.CharacterAdded:Connect(function()
				task.defer(function() if active(player) then inventory(player); giveStarterSack(player); publish(player) end end)
			end)
		end
		if active(player) then inventory(player); giveStarterSack(player); publish(player) end
	end
	MatchState.MatchStarted:Connect(function()
		for _, player in ipairs(MatchState.GetParticipants()) do setupPlayer(player) end
	end)
	for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end
	Players.PlayerAdded:Connect(setupPlayer)
	MatchState.MatchEnded:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do inventories[player.UserId], selected[player.UserId] = nil, nil; player:SetAttribute("ChocoInventorySlotCount", 0) end
		local folder = workspace:FindFirstChild("ChocoChaosCarryPickups")
		if folder then folder:ClearAllChildren() end
	end)
	Players.PlayerRemoving:Connect(function(player) inventories[player.UserId], selected[player.UserId], watchedPlayers[player.UserId] = nil, nil, nil end)
end

return Service
