local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.SalvageConfig)
local MatchState = require(script.Parent.MatchStateService)
local CarryInventory = require(script.Parent.CarryInventoryService)

local Service = {}
local town
local busy = {}

local function active(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function near(player, part, distance)
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not finiteNumber(distance) or distance <= 0 then return false end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return false end
	if not finiteNumber(root.Position.X) or not finiteNumber(root.Position.Y) or not finiteNumber(root.Position.Z)
		or not finiteNumber(part.Position.X) or not finiteNumber(part.Position.Y) or not finiteNumber(part.Position.Z) then
		return false
	end
	local magnitude = (root.Position - part.Position).Magnitude
	return finiteNumber(magnitude) and magnitude <= distance
end

local function hostOf(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") then return nil end
	local host = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	return host and host:IsA("BasePart") and host or nil
end

function Service.Salvage(player, model)
	if Config.BalanceApproved ~= true then return false, "Salvage yields are awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not town or not model:IsDescendantOf(town) or model:GetAttribute("Salvageable") ~= true then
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
	if typeof(scrapper) ~= "Instance" or not scrapper:IsA("Model") or scrapper.Name ~= "ChocoChaosScrapper" or not town or not scrapper:IsDescendantOf(town) then
		return false, "Town scrapper is unavailable"
	end
	local host = hostOf(scrapper)
	if not host or not near(player, host, Config.ScrapperDistance) then return false, "Move closer to the Town Scrapper" end
	local inventory = CarryInventory.GetInventory(player)
	if type(inventory) ~= "table" or type(inventory.Slots) ~= "table" then return false, "Inventory is unavailable" end

	local amounts, total = {}, {Wood = 0, Metal = 0}
	for _, slot in ipairs(inventory.Slots) do
		if slot and (slot.Category == "Wood" or slot.Category == "Metal") then
			if type(slot.Id) ~= "string" or #slot.Id == 0 or #slot.Id > 48
				or type(slot.Amount) ~= "number" or not finiteNumber(slot.Amount)
				or slot.Amount < 1 or slot.Amount ~= math.floor(slot.Amount) then
					return false, "Inventory contains invalid material data"
			end
			local entry = amounts[slot.Id] or {Category = slot.Category, Amount = 0, Name = slot.Name or slot.Id}
			if entry.Category ~= slot.Category then return false, "Inventory material category is inconsistent" end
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
		removed[id] = {Category = entry.Category, Amount = entry.Amount, Name = entry.Name or id}
	end

	local ok, result = true, nil
	local added = {}
	if total.Wood > 0 then
		ok, result = MatchState.AddTeamResource("Wood", total.Wood)
		if ok then added.Wood = total.Wood end
	end
	if ok and total.Metal > 0 then
		ok, result = MatchState.AddTeamResource("Metal", total.Metal)
		if ok then added.Metal = total.Metal end
	end
	if not ok then
		-- If the second resource fails, remove any first resource already credited
		-- before restoring the player's carried items. This prevents duplication.
		local rolledBack, rollbackMessage = true, nil
		if next(added) ~= nil then rolledBack, rollbackMessage = MatchState.TryConsumeTeamResources(added) end
		if not rolledBack then
			warn("[ChocoChaos] Scrapper rollback failed; carried materials remain consumed to prevent duplication:", rollbackMessage)
			busy[player.UserId] = nil
			return false, "Deposit could not be rolled back safely. Materials were not restored."
		end
		for restoreId, entry in pairs(removed) do
			local restored, restoreMessage = CarryInventory.AddItem(player, restoreId, entry.Name, entry.Category, entry.Amount)
			if not restored then
				warn("[ChocoChaos] Scrapper inventory restore failed:", restoreId, restoreMessage)
			end
		end
		busy[player.UserId] = nil
		return false, result or "Team resource deposit failed"
	end
	busy[player.UserId] = nil
	return true, string.format("Scrapped into team storage: Wood +%d  •  Metal +%d", total.Wood, total.Metal)
end

local function attachSalvagePrompt(model)
	if Config.BalanceApproved ~= true then return end
	local host = hostOf(model)
	if not host then return end
	local prompt = host:FindFirstChild("SalvagePrompt")
	if prompt and not prompt:IsA("ProximityPrompt") then prompt:Destroy(); prompt = nil end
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
	if prompt and not prompt:IsA("ProximityPrompt") then prompt:Destroy(); prompt = nil end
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
	local resultRemote = remotes:FindFirstChild("SalvageResult")
	if resultRemote and not resultRemote:IsA("RemoteEvent") then resultRemote:Destroy(); resultRemote = nil end
	if not resultRemote then resultRemote = Instance.new("RemoteEvent") end
	resultRemote.Name, resultRemote.Parent = "SalvageResult", remotes
	for _, descendant in ipairs(town:GetDescendants()) do
		if descendant:IsA("Model") and descendant:GetAttribute("Salvageable") == true then
			local scrapId = descendant:GetAttribute("ScrapId")
			if type(scrapId) == "string" and type(Config.Items[scrapId]) == "table" then
				attachSalvagePrompt(descendant)
			end
		end
	end
	local scrapper = town:FindFirstChild("ChocoChaosScrapper")
	if scrapper and scrapper:IsA("Model") then attachScrapperPrompt(scrapper) end
	Players.PlayerRemoving:Connect(function(player) busy[player.UserId] = nil end)
	print("[ChocoChaos] Salvage and scrapper services initialized.")
end

return Service
