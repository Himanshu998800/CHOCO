local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.SalvageConfig)
local MatchState = require(script.Parent.MatchStateService)
local CarryInventory = require(script.Parent.CarryInventoryService)

local Service = {}
local town
local busy = {}

local function active(player)
	local state = MatchState.GetState()
	return state.Active and table.find(MatchState.GetParticipants(), player) ~= nil
end

local function near(player, part, distance)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root and part and (root.Position - part.Position).Magnitude <= distance
end

local function hostOf(model)
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

function Service.Salvage(player, model)
	if not active(player) then return false, "You are not in an active match" end
	if not model or not model:IsA("Model") or not town or not model:IsDescendantOf(town) or model:GetAttribute("Salvageable") ~= true then
		return false, "This object cannot be salvaged"
	end
	local id = model:GetAttribute("ScrapId")
	local definition = type(id) == "string" and Config.Items[id]
	local host = hostOf(model)
	if not definition or not host or not near(player, host, Config.SalvageDistance) then return false, "Move closer to a salvageable object" end
	if model:GetAttribute("SalvageClaimed") == true then return false, "This object has already been salvaged" end
	if model:GetAttribute("ScrapType") ~= definition.Category or tonumber(model:GetAttribute("ScrapYield")) ~= definition.Amount then
		return false, "Salvage data does not match the approved configuration"
	end
	model:SetAttribute("SalvageClaimed", true)
	local ok, result = CarryInventory.AddItem(player, id, definition.DisplayName, definition.Category, definition.Amount)
	if not ok then
		model:SetAttribute("SalvageClaimed", false)
		return false, result
	end
	model:Destroy()
	return true, string.format("%s salvaged: +%d %s", definition.DisplayName, definition.Amount, definition.Category)
end

function Service.Deposit(player, scrapper)
	if not active(player) then return false, "You are not in an active match" end
	if busy[player.UserId] then return false, "Scrapper is processing your items" end
	if not scrapper or not scrapper:IsA("Model") or scrapper.Name ~= "ChocoChaosScrapper" or not town or not scrapper:IsDescendantOf(town) then
		return false, "Town scrapper is unavailable"
	end
	local host = hostOf(scrapper)
	if not host or not near(player, host, Config.ScrapperDistance) then return false, "Move closer to the Town Scrapper" end
	local inventory = CarryInventory.GetInventory(player)
	if type(inventory) ~= "table" then return false, "Inventory is unavailable" end

	local amounts, total = {}, {Wood = 0, Metal = 0}
	for _, slot in ipairs(inventory.Slots) do
		if slot and (slot.Category == "Wood" or slot.Category == "Metal") then
			local entry = amounts[slot.Id] or {Category = slot.Category, Amount = 0}
			entry.Amount += slot.Amount
			amounts[slot.Id] = entry
			total[slot.Category] += slot.Amount
		end
	end
	if total.Wood == 0 and total.Metal == 0 then return false, "No wood or metal in your six hand slots" end

	busy[player.UserId] = true
	local removed = {}
	for id, entry in pairs(amounts) do
		local ok, result = CarryInventory.RemoveItem(player, id, entry.Amount)
		if not ok then
			for restoreId, restoreEntry in pairs(removed) do
				CarryInventory.AddItem(player, restoreId, restoreEntry.Name or restoreId, restoreEntry.Category, restoreEntry.Amount)
			end
			busy[player.UserId] = nil
			return false, result or "Could not move items into the scrapper"
		end
		removed[id] = {Category = entry.Category, Amount = entry.Amount, Name = id}
	end

	local ok, result = true, nil
	if total.Wood > 0 then ok, result = MatchState.AddTeamResource("Wood", total.Wood) end
	if ok and total.Metal > 0 then ok, result = MatchState.AddTeamResource("Metal", total.Metal) end
	if not ok then
		for restoreId, entry in pairs(removed) do
			CarryInventory.AddItem(player, restoreId, entry.Name, entry.Category, entry.Amount)
		end
		busy[player.UserId] = nil
		return false, result or "Team resource deposit failed"
	end
	busy[player.UserId] = nil
	return true, string.format("Scrapped into team storage: Wood +%d  •  Metal +%d", total.Wood, total.Metal)
end

local function attachSalvagePrompt(model)
	local host = hostOf(model)
	if not host then return end
	local prompt = host:FindFirstChild("SalvagePrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText = "SalvagePrompt", "Salvage"
		prompt.ObjectText = tostring(model:GetAttribute("DisplayName") or model.Name)
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.6, 9, false
		prompt.Parent = host
	end
	prompt.Triggered:Connect(function(player)
		local ok, message = Service.Salvage(player, model)
		local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
		local resultRemote = remotes and remotes:FindFirstChild("SalvageResult")
		if resultRemote then resultRemote:FireClient(player, ok, message) end
	end)
end

local function attachScrapperPrompt(model)
	local host = hostOf(model)
	if not host then return end
	local prompt = host:FindFirstChild("ScrapInventoryPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = "ScrapInventoryPrompt", "Scrap Carried Materials", "Town Scrapper"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.8, 10, false
		prompt.Parent = host
	end
	prompt.Triggered:Connect(function(player)
		local ok, message = Service.Deposit(player, model)
		local remotes = ReplicatedStorage:FindFirstChild("ChocoChaosRemotes")
		local resultRemote = remotes and remotes:FindFirstChild("SalvageResult")
		if resultRemote then resultRemote:FireClient(player, ok, message) end
	end)
end

function Service.Init()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	town = root and root:FindFirstChild("Town")
	if not town then
		warn("[ChocoChaos] SalvageService: Town folder unavailable; salvage disabled")
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local resultRemote = remotes:FindFirstChild("SalvageResult") or Instance.new("RemoteEvent")
	resultRemote.Name, resultRemote.Parent = "SalvageResult", remotes
	for _, descendant in ipairs(town:GetDescendants()) do
		if descendant:IsA("Model") and descendant:GetAttribute("Salvageable") == true then attachSalvagePrompt(descendant) end
	end
	local scrapper = town:FindFirstChild("ChocoChaosScrapper")
	if scrapper and scrapper:IsA("Model") then attachScrapperPrompt(scrapper) end
	Players.PlayerRemoving:Connect(function(player) busy[player.UserId] = nil end)
	print("[ChocoChaos] Salvage and scrapper services initialized.")
end

return Service
