local RunService = game:GetService("RunService")
local MatchState = require(script.Parent.MatchStateService)

local Service = {}
local nextHit = {}
local scanAccumulator = 0

local function tick(deltaTime)
	scanAccumulator += deltaTime
	if scanAccumulator < 0.25 then return end
	scanAccumulator = 0
	if not MatchState.GetState().Active then return end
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
			if damage > 0 and radius > 0 then
				local center = trap:GetPivot().Position
				for _, zombie in ipairs(zombies:GetChildren()) do
					if zombie:IsA("Model") then
						local humanoid = zombie:FindFirstChildOfClass("Humanoid")
						local zombieRoot = zombie.PrimaryPart or zombie:FindFirstChild("HumanoidRootPart")
						if humanoid and humanoid.Health > 0 and zombieRoot and (zombieRoot.Position - center).Magnitude <= radius then
							local key = trap:GetDebugId() .. ":" .. zombie:GetDebugId()
							if now >= (nextHit[key] or 0) then
								nextHit[key] = now + interval
								humanoid:TakeDamage(damage)
							end
						end
					end
				end
			end
		end
	end
	for key, expires in pairs(nextHit) do if expires < now - 3 then nextHit[key] = nil end end
end

function Service.Init()
	RunService.Heartbeat:Connect(tick)
end

return Service
