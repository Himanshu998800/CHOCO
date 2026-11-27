local RunService = game:GetService("RunService")
local MatchState = require(script.Parent.MatchStateService)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DefenseConfig = require(ReplicatedStorage.ChocoChaosShared.Config.DefenseConfig)

local Service = {}
local nextHit = {}
local scanAccumulator = 0

local function finitePositive(value)
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

local function tick(deltaTime)
	scanAccumulator += deltaTime
	if scanAccumulator < 0.25 then return end
	scanAccumulator = 0
	if not MatchState.GetState().Active or DefenseConfig.BalanceApproved ~= true then return end
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local defenses = town and town:FindFirstChild("Defenses")
	local zombies = town and town:FindFirstChild("Active Zombies")
	if not defenses or not zombies then return end
	local now = os.clock()
	for _, trap in ipairs(defenses:GetChildren()) do
		if trap:IsA("Model") and trap:GetAttribute("DefenseId") == "Spikes" then
			local damage = tonumber(trap:GetAttribute("Damage")) or 0
			local radius = tonumber(trap:GetAttribute("Range")) or 0
			local interval = 1 / math.max(0.1, tonumber(trap:GetAttribute("FireRate")) or 1)
			if finitePositive(damage) and finitePositive(radius) and finitePositive(interval) then
				local center = trap:GetPivot().Position
				local hitTimes = nextHit[trap]
				if not hitTimes then hitTimes = {}; nextHit[trap] = hitTimes end
				for _, zombie in ipairs(zombies:GetChildren()) do
					if zombie:IsA("Model") then
						local humanoid = zombie:FindFirstChildOfClass("Humanoid")
						local zombieRoot = zombie.PrimaryPart or zombie:FindFirstChild("HumanoidRootPart")
						if humanoid and humanoid.Health > 0 and zombieRoot and (zombieRoot.Position - center).Magnitude <= radius then
							if now >= (hitTimes[zombie] or 0) then
								hitTimes[zombie] = now + interval
								humanoid:TakeDamage(damage)
							end
						end
					end
				end
			end
		end
	end
	for trap, hitTimes in pairs(nextHit) do
		if not trap.Parent then
			nextHit[trap] = nil
		else
			for zombie, expires in pairs(hitTimes) do
				if not zombie.Parent or expires < now - 3 then hitTimes[zombie] = nil end
			end
		end
	end
end

function Service.Init()
	RunService.Heartbeat:Connect(tick)
end

return Service
