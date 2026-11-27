local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.DefenseConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local actionResultRemote

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X)
		and finiteNumber(value.Y)
		and finiteNumber(value.Z)
end
local function active(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end
local function getWorld()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	if not town then return nil end
	local defenses = town:FindFirstChild("Defenses")
	if not defenses then defenses = Instance.new("Folder"); defenses.Name = "Defenses"; defenses.Parent = town end
	return town, defenses
end
local function inPlacementZone(position)
	local town = getWorld()
	local zones = town and town:FindFirstChild("DefensePlacementZones")
	if not zones or not finiteVector3(position) then return false end
	for _, zone in ipairs(zones:GetChildren()) do
		if zone:IsA("BasePart") then
			local localPoint = zone.CFrame:PointToObjectSpace(position)
			local half = zone.Size / 2
			if math.abs(localPoint.X) <= half.X and math.abs(localPoint.Z) <= half.Z and math.abs(localPoint.Y) <= half.Y + 20 then
				return true
			end
		end
	end
	return false
end
local function validModel(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") then return false end
	local town, defenses = getWorld()
	return town ~= nil and model.Parent == defenses
end
local function nearPosition(player, position, distance)
	if not finiteVector3(position) or not finiteNumber(distance) or distance <= 0 then return false end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	-- Eliminated participants must not craft, place, move, repair or reload defenses.
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") or not finiteVector3(root.Position) then return false end
	local separation = (root.Position - position).Magnitude
	return finiteNumber(separation) and separation <= distance
end
local function nearCraftingTable(player)
	local town = getWorld()
	local tableModel = town and town:FindFirstChild("Crafting Table", true)
	if not tableModel or not (tableModel:IsA("Model") or tableModel:IsA("BasePart")) then return false end
	local position
	local ok = pcall(function()
		position = tableModel:IsA("Model") and tableModel:GetPivot().Position or tableModel.Position
	end)
	return ok and finiteVector3(position) and nearPosition(player, position, 20)
end
local function overlapsExistingDefense(sizeOrModel, position, ignoreModel)
	if not finiteVector3(position) then return true end
	local newSize
	if typeof(sizeOrModel) == "Vector3" then
		newSize = sizeOrModel
	elseif typeof(sizeOrModel) == "Instance" and sizeOrModel:IsA("Model") then
		local ok, result = pcall(function() return sizeOrModel:GetExtentsSize() end)
		if not ok then return true end
		newSize = result
	else
		return true
	end
	if not finiteVector3(newSize) or newSize.X <= 0 or newSize.Y <= 0 or newSize.Z <= 0 then return true end
	local _, defenses = getWorld()
	if not defenses then return true end
	for _, existing in ipairs(defenses:GetChildren()) do
		if existing:IsA("Model") and existing ~= ignoreModel then
			-- A malformed or transiently unavailable defense must not make its
			-- occupied area disappear from the placement check.
			local ok, existingCf, existingSize = pcall(function()
				local boundsCFrame, boundsSize = existing:GetBoundingBox()
				return boundsCFrame, boundsSize
			end)
			if not ok or typeof(existingCf) ~= "CFrame" or not finiteVector3(existingCf.Position)
				or not finiteVector3(existingSize) or existingSize.X <= 0 or existingSize.Y <= 0 or existingSize.Z <= 0 then
				return true
			end
			local delta = existingCf.Position - position
			local combined = (newSize + existingSize) / 2
			if math.abs(delta.X) < combined.X + 2 and math.abs(delta.Y) < combined.Y + 2 and math.abs(delta.Z) < combined.Z + 2 then
				return true
			end
		end
	end
	return false
end

local function validCosts(costs)
	if type(costs) ~= "table" or next(costs) == nil then return false end
	for key, amount in pairs(costs) do
		if type(key) ~= "string" or not finiteNumber(amount) or amount < 0 or amount ~= math.floor(amount) then return false end
	end
	return true
end

function Service.GetCatalog()
	local result = {}
	if Config.BalanceApproved ~= true then return {Recipes = result, TurretAmmoBoxesRequired = nil, BalanceApproved = false} end
	for id, recipe in pairs(Config.Recipes) do
		if type(recipe) == "table" then table.insert(result, {Id = id, Name = recipe.Name or id, Costs = recipe.Costs}) end
	end
	table.sort(result, function(a,b) return a.Name < b.Name end)
	return {Recipes = result, TurretAmmoBoxesRequired = Config.TurretAmmoBoxesRequired}
end

function Service.Craft(player, defenseId)
	if Config.BalanceApproved ~= true then return false, "Defense balance is awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if not nearCraftingTable(player) then return false, "Go to the Crafting Table" end
	local recipe = Config.Recipes[defenseId]
	if type(recipe) ~= "table" or type(recipe.Template) ~= "string" or not validCosts(recipe.Costs) then return false, "Defense recipe is not configured" end
	local templates = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")
	local template = templates and templates:FindFirstChild(recipe.Template)
	if not template or not template:IsA("Model") then return false, "Defense template is unavailable" end
	local consumed, message = MatchState.TryConsumeTeamResources(recipe.Costs)
	if not consumed then return false, message end
	local added, result = MatchState.AddCraftedDefense(defenseId, 1)
	if not added then
		for resource, amount in pairs(recipe.Costs) do MatchState.AddTeamResource(resource, amount) end
		return false, result
	end
	return true, "Defense crafted"
end

local function attachDefensePrompts(model, recipe)
	local host = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not host then return end

	local healthGui = Instance.new("BillboardGui")
	healthGui.Name = "DefenseHealthStatus"
	healthGui.Size = UDim2.fromOffset(164, 38)
	healthGui.StudsOffsetWorldSpace = Vector3.new(0, recipe.IsTurret == true and 6.6 or 4.2, 0)
	healthGui.MaxDistance = 100
	healthGui.AlwaysOnTop = true
	healthGui.Parent = host
	local healthTrack = Instance.new("Frame")
	healthTrack.Name = "Track"
	healthTrack.Position = UDim2.fromOffset(3, 3)
	healthTrack.Size = UDim2.new(1, -6, 0, 13)
	healthTrack.BackgroundColor3 = Color3.fromRGB(64, 42, 42)
	healthTrack.BorderSizePixel = 0
	healthTrack.Parent = healthGui
	local healthTrackCorner = Instance.new("UICorner")
	healthTrackCorner.CornerRadius = UDim.new(0, 6)
	healthTrackCorner.Parent = healthTrack
	local healthFill = Instance.new("Frame")
	healthFill.Name = "Fill"
	healthFill.Size = UDim2.fromScale(1, 1)
	healthFill.BackgroundColor3 = Color3.fromRGB(103, 194, 129)
	healthFill.BorderSizePixel = 0
	healthFill.Parent = healthTrack
	local healthFillCorner = Instance.new("UICorner")
	healthFillCorner.CornerRadius = UDim.new(0, 6)
	healthFillCorner.Parent = healthFill
	local healthText = Instance.new("TextLabel")
	healthText.Name = "Value"
	healthText.Position = UDim2.fromOffset(0, 18)
	healthText.Size = UDim2.new(1, 0, 0, 18)
	healthText.BackgroundTransparency = 1
	healthText.Font = Enum.Font.GothamBold
	healthText.TextColor3 = Color3.fromRGB(255, 235, 205)
	healthText.TextSize = 11
	healthText.Parent = healthGui
	local function refreshHealth()
		local maximum = tonumber(model:GetAttribute("MaxHealth")) or 0
		local current = tonumber(model:GetAttribute("Health")) or 0
		local ratio = maximum > 0 and math.clamp(current / maximum, 0, 1) or 0
		healthFill.Size = UDim2.fromScale(ratio, 1)
		healthFill.BackgroundColor3 = ratio <= 0.25 and Color3.fromRGB(220, 91, 86) or (ratio <= 0.55 and Color3.fromRGB(224, 174, 82) or Color3.fromRGB(103, 194, 129))
		healthText.Text = string.format("%s  •  %d / %d", recipe.Name or model.Name, math.ceil(current), math.ceil(maximum))
	end
	model:GetAttributeChangedSignal("Health"):Connect(refreshHealth)
	model:GetAttributeChangedSignal("MaxHealth"):Connect(refreshHealth)
	refreshHealth()

	if recipe.IsTurret == true then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "LoadTurretAmmoPrompt"
		prompt.ActionText = "Load 200 Ammo Boxes"
		prompt.ObjectText = recipe.Name or "Turret"
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = host
		local ammoGui = Instance.new("BillboardGui")
		ammoGui.Name = "TurretAmmoStatus"
		ammoGui.Size = UDim2.fromOffset(150, 34)
		ammoGui.StudsOffsetWorldSpace = Vector3.new(0, 4.4, 0)
		ammoGui.MaxDistance = 90
		ammoGui.AlwaysOnTop = true
		ammoGui.Parent = host
		local ammoText = Instance.new("TextLabel")
		ammoText.Name = "AmmoText"
		ammoText.Size = UDim2.fromScale(1, 1)
		ammoText.BackgroundColor3 = Color3.fromRGB(38, 25, 28)
		ammoText.BackgroundTransparency = 0.12
		ammoText.TextColor3 = Color3.fromRGB(255, 226, 180)
		ammoText.Font = Enum.Font.GothamBold
		ammoText.TextSize = 13
		ammoText.Parent = ammoGui
		local ammoCorner = Instance.new("UICorner")
		ammoCorner.CornerRadius = UDim.new(0, 8)
		ammoCorner.Parent = ammoText
		local function refreshAmmo()
			local amount = tonumber(model:GetAttribute("AmmoBoxes")) or 0
			ammoText.Text = amount > 0 and ("AMMO  " .. amount) or "AMMO EMPTY"
			ammoText.TextColor3 = amount > 0 and Color3.fromRGB(255, 226, 180) or Color3.fromRGB(255, 128, 116)
		end
		model:GetAttributeChangedSignal("AmmoBoxes"):Connect(refreshAmmo)
		refreshAmmo()
		prompt.Triggered:Connect(function(user)
			local ok, message = Service.LoadTurret(user, model)
			if actionResultRemote then actionResultRemote:FireClient(user, ok, message) end
		end)
	end
	if validCosts(recipe.RepairCosts) and finiteNumber(recipe.RepairMatchCash) and recipe.RepairMatchCash > 0 then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "RepairDefensePrompt"
		prompt.ActionText = "Repair Defense"
		prompt.ObjectText = recipe.Name or model.Name
		prompt.HoldDuration = 0.7
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = host
		prompt.Triggered:Connect(function(user)
			local ok, message = Service.Repair(user, model)
			if actionResultRemote then actionResultRemote:FireClient(user, ok, message) end
		end)
	end
end

function Service.Place(player, defenseId, position)
	if Config.BalanceApproved ~= true then return false, "Defense balance is awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if not finiteVector3(position) or not inPlacementZone(position) then return false, "Choose a marked defense placement zone" end
	if not nearPosition(player, position, 35) then return false, "Move closer to the placement area" end
	local recipe = Config.Recipes[defenseId]
	if type(recipe) ~= "table" or type(recipe.Template) ~= "string" or not finiteNumber(recipe.MaxHealth) or recipe.MaxHealth <= 0 then return false, "Defense placement data is not configured" end
	local templates = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")
	local template = templates and templates:FindFirstChild(recipe.Template)
	if not template or not template:IsA("Model") then return false, "Defense template is unavailable" end
	if overlapsExistingDefense(template:GetExtentsSize(), position) then return false, "That placement overlaps another defense" end
	local clone = template:Clone()
	clone.Name = defenseId
	clone:SetAttribute("DefenseId", defenseId)
	clone:SetAttribute("DefenseType", defenseId)
	clone:SetAttribute("Health", recipe.MaxHealth)
	clone:SetAttribute("MaxHealth", recipe.MaxHealth)
	clone:SetAttribute("OwnerUserId", player.UserId)
	if recipe.IsTurret == true then clone:SetAttribute("IsTurret", true); clone:SetAttribute("AmmoBoxes", 0) end
	for _, attribute in ipairs({"Damage", "Range", "FireRate"}) do
		if type(recipe[attribute]) == "number" then clone:SetAttribute(attribute, recipe[attribute]) end
	end
	for _, part in ipairs(clone:GetDescendants()) do if part:IsA("BasePart") then part.Anchored = true end end
	-- Ground the complete model by its bounding-box bottom, not the PrimaryPart
	-- center. Generated/custom templates may have an off-center PrimaryPart.
	local boundsCFrame, boundsSize = clone:GetBoundingBox()
	local bottomOffset = clone:GetPivot().Position.Y - (boundsCFrame.Position.Y - boundsSize.Y / 2)
	clone:PivotTo(CFrame.new(position + Vector3.new(0, bottomOffset, 0)) * (clone:GetPivot() - clone:GetPivot().Position))
	local town, defenses = getWorld()
	clone.Parent = defenses
	attachDefensePrompts(clone, recipe)
	local consumed, message = MatchState.ConsumeCraftedDefense(defenseId, 1)
	if not consumed then clone:Destroy(); return false, message end
	return true, "Defense placed"
end

function Service.Move(player, model, position)
	if Config.BalanceApproved ~= true then return false, "Defense balance is awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if not validModel(model) or model:GetAttribute("OwnerUserId") ~= player.UserId or typeof(position) ~= "Vector3" or not inPlacementZone(position) or not nearPosition(player, model:GetPivot().Position, 20) or not nearPosition(player, position, 35) then return false, "Invalid defense, range or placement zone" end
	if overlapsExistingDefense(model:GetExtentsSize(), position, model) then return false, "That placement overlaps another defense" end
	-- Use the full model bounds so moving a defense keeps its base on the ground.
	local boundsCFrame, boundsSize = model:GetBoundingBox()
	local bottomOffset = model:GetPivot().Position.Y - (boundsCFrame.Position.Y - boundsSize.Y / 2)
	model:PivotTo(CFrame.new(position + Vector3.new(0, bottomOffset, 0)) * (model:GetPivot() - model:GetPivot().Position))
	return true
end

function Service.Repair(player, model)
	if Config.BalanceApproved ~= true then return false, "Defense balance is awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if not validModel(model) or not nearPosition(player, model:GetPivot().Position, 20) then return false, "Move closer to a placed defense" end
	local recipe = Config.Recipes[model:GetAttribute("DefenseId")]
	if type(recipe) ~= "table" or not validCosts(recipe.RepairCosts) or not finiteNumber(recipe.RepairMatchCash) or recipe.RepairMatchCash <= 0 then
		return false, "Repair costs are not configured"
	end
	local health, maximum = tonumber(model:GetAttribute("Health")), tonumber(model:GetAttribute("MaxHealth"))
	if not finiteNumber(health) or not finiteNumber(maximum) or maximum <= 0 or health <= 0 or health >= maximum then return false, "Defense does not need repair" end
	local consumed, message = MatchState.TryConsumeTeamResources(recipe.RepairCosts)
	if not consumed then return false, message end
	local paid, paymentMessage = MatchState.TrySpendMatchCash(player, recipe.RepairMatchCash)
	if not paid then
		for resource, amount in pairs(recipe.RepairCosts) do MatchState.AddTeamResource(resource, amount) end
		return false, paymentMessage
	end
	model:SetAttribute("Health", maximum)
	return true, "Defense repaired"
end

function Service.LoadTurret(player, model)
	if Config.BalanceApproved ~= true then return false, "Defense balance is awaiting owner approval" end
	if not active(player) then return false, "You are not in an active match" end
	if not validModel(model) or not nearPosition(player, model:GetPivot().Position, 20) then return false, "Move closer to a placed turret" end
	local recipe = Config.Recipes[model:GetAttribute("DefenseId")]
	if type(recipe) ~= "table" or recipe.IsTurret ~= true then return false, "Selected defense is not a turret" end
	local required = Config.TurretAmmoBoxesRequired
	if not finiteNumber(required) or required ~= 200 then return false, "Turret ammo rule is not configured correctly" end
	local currentAmmo = model:GetAttribute("AmmoBoxes")
	if type(currentAmmo) ~= "number" or not finiteNumber(currentAmmo)
		or currentAmmo < 0 or currentAmmo ~= math.floor(currentAmmo) then
		return false, "Turret ammunition state is invalid"
	end
	local newAmmo = currentAmmo + required
	if not finiteNumber(newAmmo) or newAmmo ~= math.floor(newAmmo) then
		return false, "Turret ammunition limit reached"
	end
	local consumed, message = MatchState.TryConsumeTeamResources({AmmoBoxes = required})
	if not consumed then return false, message end
	model:SetAttribute("AmmoBoxes", newAmmo)
	return true, "200 ammo boxes loaded"
end

function Service.GetState(player)
	if not active(player) then return nil, "Not in an active match" end
	return {Catalog = Service.GetCatalog(), CraftedDefenses = MatchState.GetCraftedDefenses(), TeamResources = MatchState.GetTeamResources()}
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	actionResultRemote = remotes:FindFirstChild("DefenseActionResult")
	if actionResultRemote and not actionResultRemote:IsA("RemoteEvent") then actionResultRemote:Destroy(); actionResultRemote = nil end
	if not actionResultRemote then actionResultRemote = Instance.new("RemoteEvent") end
	actionResultRemote.Name, actionResultRemote.Parent = "DefenseActionResult", remotes
	local town = getWorld()
	local craftingTable = town and town:FindFirstChild("Crafting Table")
	local meter = craftingTable and craftingTable:FindFirstChild("Team Resource Meter", true)
	local meterText = meter and meter:FindFirstChild("Value")
	if meterText and meterText:IsA("TextLabel") then
		task.spawn(function()
			while meterText.Parent do
				local resources = MatchState.GetTeamResources()
				meterText.Text = string.format("WOOD %d  •  METAL %d  •  AMMO %d",
					resources.Wood or 0, resources.Metal or 0, resources.AmmoBoxes or 0)
				task.wait(1)
			end
		end)
	end
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local function bind(name, callback)
		local remote = remotes:FindFirstChild(name)
		if remote and not remote:IsA("RemoteFunction") then remote:Destroy(); remote = nil end
		if not remote then remote = Instance.new("RemoteFunction") end
		remote.Name, remote.Parent, remote.OnServerInvoke = name, remotes, callback
	end
	bind("GetCraftingCatalog", function() return Service.GetCatalog() end)
	bind("GetCraftingState", Service.GetState)
	bind("CraftDefense", Service.Craft)
	bind("PlaceDefense", Service.Place)
	bind("MoveDefense", Service.Move)
	bind("RepairDefense", Service.Repair)
	bind("LoadTurretAmmo", Service.LoadTurret)
end
return Service