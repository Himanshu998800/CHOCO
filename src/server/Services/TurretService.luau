local RunService = game:GetService("RunService")
local MatchState = require(script.Parent.MatchStateService)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DefenseConfig = require(ReplicatedStorage.ChocoChaosShared.Config.DefenseConfig)
local Service = {}
local lastShot = {}
local scanAccumulator = 0

local function isFinitePositive(value)
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

local function findTarget(turret, zombies, range)
	local pivot = turret.PrimaryPart or turret:FindFirstChildWhichIsA("BasePart")
	if not pivot then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {turret}
	local best, bestDistance
	for _, zombie in ipairs(zombies:GetChildren()) do
		if zombie:IsA("Model") then
			local humanoid = zombie:FindFirstChildOfClass("Humanoid")
			local root = zombie.PrimaryPart or zombie:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				local direction = root.Position - pivot.Position
				local distance = direction.Magnitude
				if distance <= range and (not bestDistance or distance < bestDistance) then
					local hit = workspace:Raycast(pivot.Position, direction, params)
					if hit and hit.Instance:IsDescendantOf(zombie) then best, bestDistance = zombie, distance end
				end
			end
		end
	end
	return best
end

local function tick(deltaTime)
	scanAccumulator += deltaTime
	if scanAccumulator < 0.1 then return end
	scanAccumulator = 0
	local state = MatchState.GetState()
	if not state.Active or DefenseConfig.BalanceApproved ~= true then return end
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local defenses = town and town:FindFirstChild("Defenses")
	local zombies = town and town:FindFirstChild("Active Zombies")
	if not defenses or not zombies then return end
	local now = os.clock()
	for _, turret in ipairs(defenses:GetChildren()) do
		if turret:IsA("Model") and turret:GetAttribute("IsTurret") == true then
			local ammo = tonumber(turret:GetAttribute("AmmoBoxes")) or 0
			local damage = tonumber(turret:GetAttribute("Damage"))
			local range = tonumber(turret:GetAttribute("Range"))
			local fireRate = tonumber(turret:GetAttribute("FireRate"))
			if ammo == math.floor(ammo) and ammo > 0
				and isFinitePositive(damage) and isFinitePositive(range) and isFinitePositive(fireRate) then
				local last = lastShot[turret] or 0
				if now - last >= 1 / fireRate then
					local target = findTarget(turret, zombies, range)
					local humanoid = target and target:FindFirstChildOfClass("Humanoid")
					lastShot[turret] = now -- throttle scans even when no target is visible
					if humanoid and humanoid.Health > 0 and target.Parent == zombies
						and turret.Parent == defenses and MatchState.GetState().Active then
						humanoid:TakeDamage(damage)
						turret:SetAttribute("AmmoBoxes", math.max(0, ammo - 1))
					end
				end
			end
		end
	end
	for turret in pairs(lastShot) do if not turret.Parent then lastShot[turret] = nil end end
end

function Service.Init()
	RunService.Heartbeat:Connect(tick)
end
return Service