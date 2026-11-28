local PathfindingService = game:GetService("PathfindingService")
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MatchState = require(script.Parent.MatchStateService)
local Production = require(script.Parent.ChocolateProductionService)
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.CustomerConfig)
local RecipeConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ChocolateRecipeConfig)
local ProductionConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ChocolateRecipeConfig)

local Service = {}
local activeCount = 0
local phase = "Day"
local phaseToken = 0
local activeCustomers = {}

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X) and finiteNumber(value.Y) and finiteNumber(value.Z)
end

local function validPoint(part)
	return typeof(part) == "Instance" and part:IsA("BasePart") and finiteVector(part.Position)
end

local function matchIsActive()
	local state = MatchState.GetState()
	return type(state) == "table" and state.Active == true
end

local function getPoints()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local shop = town and town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local interior = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	return interior and interior:FindFirstChild("Customer Spawn Point"),
		interior and interior:FindFirstChild("Customer Checkout Point"), town
end

local function firstStockedItem()
	for itemId, count in pairs(MatchState.GetChocolateStock()) do
		if count > 0 and type(ProductionConfig.SaleMatchCash[itemId]) == "number" and ProductionConfig.SaleMatchCash[itemId] > 0 then
			return itemId
		end
	end
	return nil
end

local function walkTo(customer, humanoid, root, destination, token)
	if not customer or not customer.Parent or not humanoid or humanoid.Health <= 0
		or not root or not root:IsA("BasePart") or not finiteVector(root.Position)
		or not finiteVector(destination) then
		return false
	end
	local path
	local ok = pcall(function()
		path = PathfindingService:CreatePath()
		path:ComputeAsync(root.Position, destination)
	end)
	if not ok or not path or path.Status ~= Enum.PathStatus.Success then return false end
	for _, waypoint in ipairs(path:GetWaypoints()) do
		if token ~= phaseToken or phase ~= "Day" or not customer.Parent or humanoid.Health <= 0
			or not finiteVector(waypoint.Position) then
			return false
		end
		if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
		local reached = false
		local connection = humanoid.MoveToFinished:Connect(function(success) reached = success end)
		local moveOk = pcall(function() humanoid:MoveTo(waypoint.Position) end)
		if not moveOk then
			connection:Disconnect()
			return false
		end
		local deadline = os.clock() + 8
		while not reached and os.clock() < deadline and token == phaseToken and phase == "Day"
			and customer.Parent and humanoid.Health > 0 do
			task.wait(0.12)
		end
		connection:Disconnect()
		if not reached then return false end
	end
	return true
end

local function spawnCustomer(itemId, token)
	if token ~= phaseToken or phase ~= "Day" or not matchIsActive() or RecipeConfig.BalanceApproved ~= true then return false end
	local templates = ServerStorage:FindFirstChild("ChocoChaosCustomerTemplates")
	local template = templates and Config.TemplateName and templates:FindFirstChild(Config.TemplateName)
	local spawnPoint, checkoutPoint, town = getPoints()
	if not template or not template:IsA("Model") or not validPoint(spawnPoint)
		or not validPoint(checkoutPoint) or not town then return false end
	local customerFolder = town:FindFirstChild("Active Customers")
	if not customerFolder then
		customerFolder = Instance.new("Folder")
		customerFolder.Name = "Active Customers"
		customerFolder.Parent = town
	end

	local customer = template:Clone()
	-- Register the clone before any further model operations so every failure
	-- path can remove it from the active set.
	activeCustomers[customer] = true
	local ok, reachedOrError = pcall(function()
		local humanoid = customer:FindFirstChildOfClass("Humanoid")
		local root = customer:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root or not root:IsA("BasePart") then
			return false
		end
		customer.PrimaryPart = root
		customer.Name = "Chocolate Shop Customer"
		customer:SetAttribute("ChocoCustomerAction", "Walk")
		customer.Parent = customerFolder
		local rigScale = tonumber(customer:GetAttribute("ChocoChaosRigScale"))
		if not finiteNumber(rigScale) or rigScale <= 0 or rigScale > 10 then rigScale = 1 end
		customer:PivotTo(spawnPoint.CFrame * CFrame.new(0, 2 * rigScale, 0))

		local reached = walkTo(customer, humanoid, root, checkoutPoint.Position, token)
		if reached and token == phaseToken and phase == "Day" and matchIsActive() then
			customer:SetAttribute("ChocoCustomerAction", "Browse")
			task.wait(1.2)
			if token == phaseToken and customer.Parent then
				local sold, reason = Production.TryCustomerPurchase(itemId)
				if sold then
					customer:SetAttribute("ChocoCustomerAction", "Eat")
					task.wait(1.7)
					if token == phaseToken and customer.Parent then
						customer:SetAttribute("ChocoCustomerAction", "Happy")
						task.wait(0.8)
						walkTo(customer, humanoid, root, spawnPoint.Position, token)
					end
				elseif reason then
					warn("[ChocoChaos] Customer could not purchase stock:", reason)
				end
			end
		end
		return reached
	end)

	-- Destroy the clone even if rig validation failed before it was
	-- parented into the active-customer folder.
	customer:Destroy()
	activeCustomers[customer] = nil
	if not ok then
		warn("[ChocoChaos] Customer lifecycle failed; clone was cleaned up:", reachedOrError)
		return false
	end
	return reachedOrError == true
end

local function clearCustomers()
	phaseToken += 1
	for customer in pairs(activeCustomers) do
		if customer.Parent then customer:Destroy() end
		activeCustomers[customer] = nil
	end
end

function Service.Init(dayNight)
	local interval = tonumber(Config.SpawnIntervalSeconds)
	local maximum = tonumber(Config.MaxActiveCustomers)
	if not finiteNumber(interval) or interval <= 0 or not finiteNumber(maximum)
		or maximum <= 0 or maximum ~= math.floor(maximum)
		or type(Config.TemplateName) ~= "string" or #Config.TemplateName == 0 or #Config.TemplateName > 64 then
		warn("[ChocoChaos] NPC shopper spawning is disabled until CustomerConfig and customer rig assets are configured.")
		return
	end
	local initialPhase = Lighting:GetAttribute("ChocoPhase")
	if initialPhase ~= "Day" and initialPhase ~= "Night" then initialPhase = "Day" end
	phase = initialPhase
	local _, _, town = getPoints()
	if town and not town:FindFirstChild("Active Customers") then
		local folder = Instance.new("Folder")
		folder.Name = "Active Customers"
		folder.Parent = town
	end
	if dayNight then
		dayNight.PhaseChanged:Connect(function(nextPhase)
			phase = nextPhase
			if phase ~= "Day" then clearCustomers() end
		end)
	end
	MatchState.MatchEnded:Connect(clearCustomers)
	task.spawn(function()
		while true do
			task.wait(interval)
			if phase == "Day" and matchIsActive() and RecipeConfig.BalanceApproved == true and activeCount < maximum then
				local itemId = firstStockedItem()
				if itemId then
					activeCount += 1
					local token = phaseToken
					task.spawn(function()
						local ok, err = pcall(spawnCustomer, itemId, token)
						if not ok then warn("[ChocoChaos] Customer spawn failed:", err) end
						activeCount = math.max(0, activeCount - 1)
					end)
				end
			end
		end
	end)
end

return Service
