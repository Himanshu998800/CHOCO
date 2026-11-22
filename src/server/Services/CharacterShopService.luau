local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.ChocoChaosShared.Config.CharacterCatalog)
local GameConfig = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Data = require(script.Parent.PlayerDataService)
local Appearance = require(script.Parent.CharacterAppearanceService)

local Service = {}
local function nearShop(player)
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local lobby = root and root:FindFirstChild("Lobby")
	local shop = (town and town:FindFirstChild("Character Shop")) or (lobby and lobby:FindFirstChild("Character Shop"))
	local character = player.Character
	local humanoidRoot = character and character:FindFirstChild("HumanoidRootPart")
	return shop and humanoidRoot and (humanoidRoot.Position - shop:GetPivot().Position).Magnitude <= 40
end
local function templateReady(item)
	local folder = ServerStorage:FindFirstChild("ChocoChaosCharacterTemplates")
	local model = folder and folder:FindFirstChild(item.Template)
	return model and model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("HumanoidRootPart")
end

function Service.GetCatalog(player)
	local result = {}
	for id, item in pairs(Catalog.Characters) do
		table.insert(result, {
			Id = id, Name = item.Name or id, Price = item.Price,
			Owned = Data.OwnsCharacter(player, id),
			Available = GameConfig.ApprovedCharacters[id] == true and templateReady(item) ~= nil,
		})
	end
	table.sort(result, function(a,b) return a.Name < b.Name end)
	return result
end

function Service.Purchase(player, id)
	if not nearShop(player) then return false, "Go to the Character Shop" end
	local item = Catalog.Characters[id]
	if type(item) ~= "table" or GameConfig.ApprovedCharacters[id] ~= true then return false, "Character is not approved" end
	if Data.OwnsCharacter(player, id) then return false, "You already own this character" end
	if not templateReady(item) then return false, "Character rig asset is unavailable" end
	if type(item.Price) ~= "number" or item.Price <= 0 or item.Price ~= math.floor(item.Price) then return false, "Character price is not configured" end
	local paid, message = Data.TrySpendChocoCoins(player, item.Price)
	if not paid then return false, message end
	local recorded, recordMessage = Data.RecordPurchasedCharacter(player, id)
	if not recorded then Data.AddChocoCoins(player, item.Price, false); return false, recordMessage end
	player:SetAttribute("SelectedCharacter", id)
	Appearance.Apply(player)
	return true, "Character purchased"
end

function Service.Select(player, id)
	local item = Catalog.Characters[id]
	if type(item) ~= "table" or not Data.OwnsCharacter(player, id) then return false, "Character is not owned" end
	if not nearShop(player) then return false, "Go to the Character Shop" end
	if not templateReady(item) then return false, "Character rig asset is unavailable" end
	player:SetAttribute("SelectedCharacter", id)
	local ok, message = Appearance.Apply(player)
	if not ok then return false, message end
	return true, "Character selected"
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetCharacterCatalog", Service.GetCatalog)
	bind("PurchaseCharacter", Service.Purchase)
	bind("SelectCharacter", Service.Select)
end
return Service