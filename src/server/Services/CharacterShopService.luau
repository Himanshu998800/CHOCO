local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.ChocoChaosShared.Config.CharacterCatalog)
local GameConfig = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Data = require(script.Parent.PlayerDataService)
local Appearance = require(script.Parent.CharacterAppearanceService)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local purchaseBusy = {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function validPlayer(player)
	return typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X) and finiteNumber(value.Y) and finiteNumber(value.Z)
end

local function nearShop(player)
	if not validPlayer(player) then return false end
	local match = MatchState.GetState()
	if type(match) == "table" and match.Active == true
		and table.find(MatchState.GetParticipants(), player) ~= nil then
		return false
	end
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	-- Character purchases and selection are lobby-only; never fall back to a
	-- similarly named town object or allow an active match participant through.
	local shop = lobby and lobby:FindFirstChild("Character Shop")
	if not shop or not (shop:IsA("Model") or shop:IsA("BasePart")) then return false end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not humanoidRoot or not humanoidRoot:IsA("BasePart") then
		return false
	end

	local shopPosition
	local ok = pcall(function()
		shopPosition = shop:GetPivot().Position
	end)
	if not ok or not finiteVector3(shopPosition) or not finiteVector3(humanoidRoot.Position) then
		return false
	end
	return (humanoidRoot.Position - shopPosition).Magnitude <= 40
end
local function templateReady(item)
	if type(item) ~= "table" or type(item.Template) ~= "string"
		or #item.Template == 0 or #item.Template > 64 then
		return false
	end
	local folder = ServerStorage:FindFirstChild("ChocoChaosCharacterTemplates")
	local model = folder and folder:FindFirstChild(item.Template)
	local humanoidRoot = model and model:FindFirstChild("HumanoidRootPart")
	return model ~= nil and model:IsA("Model")
		and model:FindFirstChildOfClass("Humanoid") ~= nil
		and humanoidRoot ~= nil and humanoidRoot:IsA("BasePart")
end

function Service.GetCatalog(player)
	if not validPlayer(player) then return {} end
	local result = {}
	for id, item in pairs(Catalog.Characters) do
		-- Keep a malformed draft catalog row from breaking the entire lobby
		-- catalog response. Invalid rows remain visible but cannot be purchased.
		if type(id) == "string" and #id > 0 and #id <= 64 then
			local validItem = type(item) == "table"
			local price = validItem and item.Price or nil
			local validPrice = finiteNumber(price) and price > 0 and price == math.floor(price)
			local name = validItem and type(item.Name) == "string" and item.Name ~= "" and item.Name or id
			table.insert(result, {
				Id = id, Name = name, Price = validPrice and price or nil,
				Owned = Data.OwnsCharacter(player, id),
				-- Match the purchase validator so the UI never offers BUY for an
				-- approved rig whose price is missing, fractional, or non-finite.
				Available = validItem and Catalog.BalanceApproved == true
					and GameConfig.ApprovedCharacters[id] == true
					and validPrice and templateReady(item) == true,
			})
		end
	end
	table.sort(result, function(a,b) return a.Name < b.Name end)
	return result
end

function Service.Purchase(player, id)
	if not validPlayer(player) then return false, "Player is not connected" end
	if purchaseBusy[player] then return false, "A character purchase is already processing" end
	purchaseBusy[player] = true

	-- Serialize purchases per player. RemoteFunction calls can overlap while
	-- the client retries; without a lock two requests could both pass the
	-- ownership check and charge the same character twice.
	local ok, purchased, message = pcall(function()
		if Catalog.BalanceApproved ~= true then return false, "Character prices are awaiting owner approval" end
		if type(id) ~= "string" or #id == 0 or #id > 64 then return false, "Invalid character selection" end
		if not nearShop(player) then return false, "Go to the Character Shop" end
		local item = Catalog.Characters[id]
		if type(item) ~= "table" or GameConfig.ApprovedCharacters[id] ~= true then return false, "Character is not approved" end
		if Data.OwnsCharacter(player, id) then return false, "You already own this character" end
		if not templateReady(item) then return false, "Character rig asset is unavailable" end
		if not finiteNumber(item.Price) or item.Price <= 0 or item.Price ~= math.floor(item.Price) then return false, "Character price is not configured" end
		local paid, payMessage = Data.TrySpendChocoCoins(player, item.Price)
		if not paid then return false, payMessage end
		local recorded, recordMessage = Data.RecordPurchasedCharacter(player, id)
		if not recorded then
			Data.AddChocoCoins(player, item.Price, false)
			return false, recordMessage
		end
		player:SetAttribute("SelectedCharacter", id)
		local applied = Appearance.Apply(player)
		if not applied then
			-- Ownership and payment are committed; keep the selection so the
			-- CharacterAdded retry can apply it after the character is ready.
			return true, "Character purchased; appearance will retry when your character is ready"
		end
		return true, "Character purchased"
	end)

	purchaseBusy[player] = nil
	if not ok then
		warn("[ChocoChaos] Character purchase failed unexpectedly:", player.UserId, purchased)
		return false, "Purchase could not be completed. Please try again."
	end
	return purchased, message
end

function Service.Select(player, id)
	if not validPlayer(player) then return false, "Player is not connected" end
	if purchaseBusy[player] then return false, "Another character shop action is already processing" end
	purchaseBusy[player] = true

	-- Purchases and selections share one per-player mutation lock. A selection
	-- can yield while applying a rig or saving the preference; without the lock,
	-- overlapping selections can leave the live appearance and saved preference
	-- pointing at different characters.
	local ok, selected, message = pcall(function()
		if type(id) ~= "string" or #id == 0 or #id > 64 then
			return false, "Invalid character selection"
		end
		local item = Catalog.Characters[id]
		if type(item) ~= "table" or not Data.OwnsCharacter(player, id) then
			return false, "Character is not owned"
		end
		if not nearShop(player) then return false, "Go to the Character Shop" end
		if not templateReady(item) then return false, "Character rig asset is unavailable" end

		local previousSelection = player:GetAttribute("SelectedCharacter")
		player:SetAttribute("SelectedCharacter", id)
		local applied, applyMessage = Appearance.Apply(player)
		if not applied then
			player:SetAttribute("SelectedCharacter", previousSelection)
			return false, applyMessage
		end

		local preferred, preferenceMessage = Data.SetPreferredCharacter(player, id)
		if not preferred then
			player:SetAttribute("SelectedCharacter", previousSelection)
			if type(previousSelection) == "string" then
				pcall(Appearance.Apply, player)
			end
			return false, preferenceMessage
		end
		return true, "Character selected"
	end)

	purchaseBusy[player] = nil
	if not ok then
		warn("[ChocoChaos] Character selection failed unexpectedly:", player.UserId, selected)
		return false, "Selection could not be completed. Please try again."
	end
	return selected, message
end

function Service.Init()
	Players.PlayerRemoving:Connect(function(player)
		purchaseBusy[player] = nil
	end)
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then
			remote:Destroy()
			remote = nil
		end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetCharacterCatalog", Service.GetCatalog)
	bind("PurchaseCharacter", Service.Purchase)
	bind("SelectCharacter", Service.Select)
end
return Service