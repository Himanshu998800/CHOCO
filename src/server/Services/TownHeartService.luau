local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.TownHeartConfig)
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local defeatHandled = false
local heartModel
local heartRoot
local healthLabel
local healthFill
local upgradePrompt
local destroyed = Instance.new("BindableEvent")
Service.Destroyed = destroyed.Event

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X)
		and finiteNumber(value.Y)
		and finiteNumber(value.Z)
end

local function isParticipant(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return false
	end
	local state = MatchState.GetState()
	if type(state) ~= "table" or state.Active ~= true then return false end
	local participants = MatchState.GetParticipants()
	return type(participants) == "table" and table.find(participants, player) ~= nil
end

local function validUpgradeConfig()
	return Config.UpgradeBalanceApproved == true
		and finiteNumber(Config.UpgradeCost) and Config.UpgradeCost > 0
		and Config.UpgradeCost == math.floor(Config.UpgradeCost)
		and finiteNumber(Config.UpgradeAmount) and Config.UpgradeAmount > 0
		and Config.UpgradeAmount == math.floor(Config.UpgradeAmount)
end

local function updateDisplay()
	if not heartModel then return end
	local health = tonumber(heartModel:GetAttribute("Health")) or 0
	local maximum = tonumber(heartModel:GetAttribute("MaxHealth")) or Config.MaximumHealth
	local ratio = maximum > 0 and math.clamp(health / maximum, 0, 1) or 0
	if healthLabel then
		healthLabel.Text = string.format("TOWN HEART  •  %d / %d HP", math.floor(health), math.floor(maximum))
	end
	if healthFill then
		healthFill.Size = UDim2.fromScale(ratio, 1)
	end
	if upgradePrompt then
		upgradePrompt.Enabled = validUpgradeConfig() and health < maximum
		upgradePrompt.ObjectText = string.format("Town Heart  •  %d / %d HP", math.floor(health), math.floor(maximum))
		if validUpgradeConfig() then
			upgradePrompt.ActionText = string.format("Upgrade +%d HP  •  %d Match Cash", Config.UpgradeAmount, Config.UpgradeCost)
		else
			upgradePrompt.ActionText = "Upgrade unavailable"
		end
	end
end

local function createHealthDisplay()
	local gui = heartRoot:FindFirstChild("Town Heart Health Display")
	if gui then gui:Destroy() end
	gui = Instance.new("BillboardGui")
	gui.Name = "Town Heart Health Display"
	gui.Adornee = heartRoot
	gui.Size = UDim2.fromOffset(300, 64)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 10, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 220
	gui.LightInfluence = 0
	gui.Parent = heartRoot

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(49, 29, 27)
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(231, 183, 105)
	stroke.Thickness = 2
	stroke.Parent = card

	healthLabel = Instance.new("TextLabel")
	healthLabel.Name = "Health"
	healthLabel.Position = UDim2.fromOffset(8, 5)
	healthLabel.Size = UDim2.new(1, -16, 0, 25)
	healthLabel.BackgroundTransparency = 1
	healthLabel.TextColor3 = Color3.fromRGB(255, 231, 192)
	healthLabel.Font = Enum.Font.GothamBold
	healthLabel.TextSize = 16
	healthLabel.Parent = card

	local track = Instance.new("Frame")
	track.Name = "HealthTrack"
	track.Position = UDim2.fromOffset(10, 36)
	track.Size = UDim2.new(1, -20, 0, 16)
	track.BackgroundColor3 = Color3.fromRGB(87, 49, 43)
	track.BorderSizePixel = 0
	track.Parent = card
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	healthFill = Instance.new("Frame")
	healthFill.Name = "HealthFill"
	healthFill.Size = UDim2.fromScale(1, 1)
	healthFill.BackgroundColor3 = Color3.fromRGB(105, 191, 115)
	healthFill.BorderSizePixel = 0
	healthFill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = healthFill
end

function Service.GetHealth()
	return heartModel and tonumber(heartModel:GetAttribute("Health")) or nil
end

function Service.GetMaximumHealth()
	return heartModel and tonumber(heartModel:GetAttribute("MaxHealth")) or nil
end

function Service.ApplyDamage(amount, source)
	local health = Service.GetHealth()
	amount = tonumber(amount)
	if not heartModel or not finiteNumber(health) or not finiteNumber(amount) or amount <= 0 then
		return false, "Town Heart health/damage is not configured"
	end
	local nextHealth = math.max(0, health - amount)
	heartModel:SetAttribute("Health", nextHealth)
	heartModel:SetAttribute("LastDamageSource", tostring(source or "Unknown"))
	updateDisplay()
	if nextHealth <= 0 and not defeatHandled then
		defeatHandled = true
		destroyed:Fire(source)
		MatchState.End("TownHeartDestroyed")
	end
	return true, nextHealth
end

function Service.Upgrade(player)
	if not isParticipant(player) then return false, "You are not in an active match" end
	if not heartRoot then return false, "Town Heart is unavailable" end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 then
		return false, "You must be alive to upgrade the Town Heart"
	end
	if not root or not root:IsA("BasePart") or not finiteNumber(Config.PromptDistance) or Config.PromptDistance <= 0
		or not finiteVector3(root.Position) or not finiteVector3(heartRoot.Position)
		or (root.Position - heartRoot.Position).Magnitude > Config.PromptDistance then
		return false, "Move closer to the Town Heart"
	end
	if not validUpgradeConfig() then return false, "Town Heart upgrade cost and amount are not configured" end
	local health, maximum = Service.GetHealth(), Service.GetMaximumHealth()
	if not finiteNumber(health) or not finiteNumber(maximum) or maximum <= 0 or health < 0 or health >= maximum then return false, "Town Heart is already at maximum health" end
	local paid, result = MatchState.TrySpendMatchCash(player, Config.UpgradeCost)
	if not paid then return false, result end
	local nextHealth = math.min(maximum, health + Config.UpgradeAmount)
	heartModel:SetAttribute("Health", nextHealth)
	heartModel:SetAttribute("LastUpgradeUserId", player.UserId)
	updateDisplay()
	return true, nextHealth
end

function Service.Init()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	heartModel = town and town:FindFirstChild("Town Heart")
	if not heartModel then
		warn("[ChocoChaos] Town Heart model is missing; Town Heart gameplay is disabled in this Place.")
		return
	end
	heartRoot = heartModel:IsA("BasePart") and heartModel or heartModel:FindFirstChildWhichIsA("BasePart", true)
	if not heartRoot or not heartRoot:IsA("BasePart") then
		warn("[ChocoChaos] Town Heart has no BasePart; health service is disabled.")
		return
	end

	local configuredMaximum = finiteNumber(Config.MaximumHealth) and Config.MaximumHealth > 0 and Config.MaximumHealth or 1000
	local maximum = tonumber(heartModel:GetAttribute("MaxHealth"))
	local health = tonumber(heartModel:GetAttribute("Health"))
	if not finiteNumber(maximum) then maximum = configuredMaximum end
	if not finiteNumber(health) then health = finiteNumber(Config.StartingHealth) and Config.StartingHealth or maximum end
	maximum = math.clamp(maximum, 1, configuredMaximum)
	health = math.clamp(health, 0, maximum)
	defeatHandled = health <= 0
	heartModel:SetAttribute("MaxHealth", maximum)
	heartModel:SetAttribute("Health", health)
	createHealthDisplay()

	upgradePrompt = heartRoot:FindFirstChild("Town Heart Upgrade Prompt")
	if upgradePrompt and not upgradePrompt:IsA("ProximityPrompt") then upgradePrompt:Destroy(); upgradePrompt = nil end
	if not upgradePrompt then
		upgradePrompt = Instance.new("ProximityPrompt")
		upgradePrompt.Name = "Town Heart Upgrade Prompt"
		upgradePrompt.HoldDuration = 0.35
		upgradePrompt.MaxActivationDistance = Config.PromptDistance
		upgradePrompt.RequiresLineOfSight = false
		upgradePrompt.Parent = heartRoot
	end
	upgradePrompt.Triggered:Connect(function(player)
		local ok, result = Service.Upgrade(player)
		if not ok then
			warn("[ChocoChaos] Town Heart upgrade rejected:", player.UserId, result)
		end
	end)
	updateDisplay()

	local function enforceMatchStartHealth()
		-- A zero-health Heart loaded from a saved place must immediately end
		-- the match; otherwise defeatHandled would suppress the normal damage path.
		defeatHandled = false
		if (Service.GetHealth() or 0) <= 0 then
			Service.ApplyDamage(1, "Town Heart")
		end
	end
	MatchState.MatchStarted:Connect(enforceMatchStartHealth)
	if MatchState.GetState().Active then enforceMatchStartHealth() end
	if health <= 0 then
		warn("[ChocoChaos] Town Heart is at zero health; any active/new match will immediately end.")
	end
end

return Service
