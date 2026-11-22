local PathfindingService = game:GetService("PathfindingService")
local ServerStorage = game:GetService("ServerStorage")
local MatchState = require(script.Parent.MatchStateService)
local Production = require(script.Parent.ChocolateProductionService)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.CustomerConfig)
local ProductionConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ChocolateRecipeConfig)

local Service = {}
local activeCount = 0

local function getPoints()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local shop = town and town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local interior = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	return interior and interior:FindFirstChild("Customer Spawn Point"), interior and interior:FindFirstChild("Customer Checkout Point")
end

local function firstStockedItem()
	for itemId, count in pairs(MatchState.GetChocolateStock()) do
		if count > 0 and type(ProductionConfig.SaleCoins[itemId]) == "number" and ProductionConfig.SaleCoins[itemId] > 0 then return itemId end
	end
	return nil
end

local function walkTo(humanoid, root, destination)
	local path = PathfindingService:CreatePath()
	local ok = pcall(function() path:ComputeAsync(root.Position, destination) end)
	if not ok or path.Status ~= Enum.PathStatus.Success then return false end
	for _, waypoint in ipairs(path:GetWaypoints()) do
		if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
		humanoid:MoveTo(waypoint.Position)
		local reached = humanoid.MoveToFinished:Wait()
		if not reached then return false end
	end
	return true
end

local function spawnCustomer(itemId)
	local templates = ServerStorage:FindFirstChild("ChocoChaosCustomerTemplates")
	local template = templates and Config.TemplateName and templates:FindFirstChild(Config.TemplateName)
	local spawnPoint, checkoutPoint = getPoints()
	if not template or not template:IsA("Model") or not spawnPoint or not checkoutPoint then return false end
	local customer = template:Clone()
	local humanoid = customer:FindFirstChildOfClass("Humanoid")
	local root = customer:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then customer:Destroy(); return false end
	customer.PrimaryPart = root
	customer.Name = "Chocolate Shop Customer"
	customer.Parent = workspace
	local rigScale = tonumber(customer:GetAttribute("ChocoChaosRigScale")) or 1
	customer:PivotTo(spawnPoint.CFrame * CFrame.new(0, 2 * rigScale, 0))
	local reached = walkTo(humanoid, root, checkoutPoint.Position)
	if reached and MatchState.GetState().Active then
		local sold, reason = Production.TryCustomerPurchase(itemId)
		if not sold then warn("[ChocoChaos] Customer could not purchase stock:", reason) end
	end
	customer:Destroy()
	return reached
end

function Service.Init()
	local interval = tonumber(Config.SpawnIntervalSeconds)
	local maximum = tonumber(Config.MaxActiveCustomers)
	if not interval or interval <= 0 or not maximum or maximum <= 0 or maximum ~= math.floor(maximum) or type(Config.TemplateName) ~= "string" then
		warn("[ChocoChaos] NPC shopper spawning is disabled until CustomerConfig and customer rig assets are configured.")
		return
	end
	task.spawn(function()
		while true do
			task.wait(interval)
			if MatchState.GetState().Active and activeCount < maximum then
				local itemId = firstStockedItem()
				if itemId then
					activeCount += 1
					task.spawn(function()
						local ok, err = pcall(spawnCustomer, itemId)
						if not ok then warn("[ChocoChaos] Customer spawn failed:", err) end
						activeCount = math.max(0, activeCount - 1)
					end)
				end
			end
		end
	end)
end
return Service