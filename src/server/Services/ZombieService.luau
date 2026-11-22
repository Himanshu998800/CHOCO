local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WaveConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ZombieWaveConfig)
local Stats = require(script.Parent.PlayerStatsService)
local MatchState = require(script.Parent.MatchStateService)
local TownHeart = require(script.Parent.TownHeartService)

local Service = {}
local active, waveToken, zombieFolder = {}, 0, nil

local function positionOf(target)
	if target:IsA("Player") then
		local character = target.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		return root and root.Position
	elseif target:IsA("Model") or target:IsA("Folder") then
		local root = target:IsA("Model") and (target.PrimaryPart or target:FindFirstChild("HumanoidRootPart") or target:FindFirstChildWhichIsA("BasePart")) or target:FindFirstChildWhichIsA("BasePart")
		return root and root.Position
	elseif target:IsA("BasePart") then
		return target.Position
	end
	return nil
end

local function targetsFor(town)
	local targets = {}
	for _, player in ipairs(MatchState.GetParticipants()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") then table.insert(targets, player) end
	end
	local defenses = town:FindFirstChild("Defenses")
	if defenses then
		for _, model in ipairs(defenses:GetChildren()) do
			if model:IsA("Model") and (tonumber(model:GetAttribute("Health")) or 0) > 0 then table.insert(targets, model) end
		end
	end
	local heart = town:FindFirstChild("Town Heart")
	if heart and (TownHeart.GetHealth() or 0) > 0 then table.insert(targets, heart) end
	return targets
end

local function chooseTarget(zombie, town)
	local root = zombie.PrimaryPart or zombie:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, bestDistance
	for _, candidate in ipairs(targetsFor(town)) do
		local position = positionOf(candidate)
		if position then
			local distance = (position - root.Position).Magnitude
			if not bestDistance or distance < bestDistance then best, bestDistance = candidate, distance end
		end
	end
	return best
end

local function triggerPresentationAction(zombie, action)
	local sequence = tonumber(zombie:GetAttribute("ChocoActionId")) or 0
	zombie:SetAttribute("ChocoAction", action)
	zombie:SetAttribute("ChocoActionId", sequence + 1)
end

local function damageTarget(target, damage, zombie)
	if target:IsA("Player") then
		local character = target.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then humanoid:TakeDamage(damage) end
	elseif target.Name == "Town Heart" and (target:IsA("Model") or target:IsA("Folder")) then
		TownHeart.ApplyDamage(damage, zombie.Name)
	elseif target:IsA("Model") then
		local health = tonumber(target:GetAttribute("Health"))
		if health then
			local nextHealth = math.max(0, health - damage)
			target:SetAttribute("Health", nextHealth)
			if nextHealth <= 0 then target:Destroy() end
		end
	end
end

local function runAI(zombie, token, town)
	local humanoid = zombie:FindFirstChildOfClass("Humanoid")
	local root = zombie.PrimaryPart or zombie:FindFirstChild("HumanoidRootPart")
	local damage = tonumber(zombie:GetAttribute("AttackDamage"))
	local range = tonumber(zombie:GetAttribute("AttackRange"))
	local cooldown = tonumber(zombie:GetAttribute("AttackCooldown"))
	if not humanoid or not root or not damage or damage <= 0 or not range or range <= 0 or not cooldown or cooldown <= 0 then
		warn("[ChocoChaos] Combat template requires Humanoid, root, AttackDamage, AttackRange, AttackCooldown:", zombie.Name)
		zombie:Destroy(); active[zombie] = nil; return
	end
	local nextAttack = 0
	local attackCount = 0
	while zombie.Parent and humanoid.Health > 0 and token == waveToken and MatchState.GetState().Active do
		local target = chooseTarget(zombie, town)
		local position = target and positionOf(target)
		if position then
			if (position - root.Position).Magnitude <= range then
				humanoid:MoveTo(root.Position)
				if os.clock() >= nextAttack then
					nextAttack = os.clock() + cooldown
					triggerPresentationAction(zombie, "Attack")
					damageTarget(target, damage, zombie)
				end
			else
				local path = PathfindingService:CreatePath()
				local ok = pcall(function() path:ComputeAsync(root.Position, position) end)
				if ok and path.Status == Enum.PathStatus.Success then
					local waypoints = path:GetWaypoints()
					local waypoint = waypoints[math.min(2, #waypoints)]
					if waypoint then
						if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
						humanoid:MoveTo(waypoint.Position)
					else humanoid:MoveTo(position) end
				else humanoid:MoveTo(position) end
			end
		end
		task.wait(1.1)
	end
	active[zombie] = nil
end

local function spawnOne(name, spawnPosition, token, templateFolderName)
	local templates = ServerStorage:FindFirstChild(templateFolderName or "ChocoChaosZombieTemplates")
	local template = templates and templates:FindFirstChild(name)
	if not template or not template:IsA("Model") then warn("[ChocoChaos] Missing combat-ready zombie template:", name); return end
	local clone = template:Clone()
	clone.Name, clone.Parent = name, zombieFolder
	clone:SetAttribute("ChocoAction", "Spawn")
	clone:SetAttribute("ChocoActionId", 1)
	local root = clone.PrimaryPart or clone:FindFirstChild("HumanoidRootPart")
	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	local maxHealth = tonumber(clone:GetAttribute("MaxHealth"))
	local speed = tonumber(clone:GetAttribute("MoveSpeed"))
	if not root or not humanoid or not maxHealth or maxHealth <= 0 or not speed or speed <= 0 then
		warn("[ChocoChaos] Template requires HumanoidRootPart, Humanoid, MaxHealth and MoveSpeed:", name)
		clone:Destroy(); return
	end
	local rigScale = tonumber(clone:GetAttribute("ChocoChaosRigScale")) or 1
	local groundOffset = 3 * math.max(0, rigScale - 1)
	clone:PivotTo(CFrame.new(spawnPosition + Vector3.new(0, groundOffset, 0)))
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then descendant.Anchored = false end
	end
	pcall(function() root:SetNetworkOwner(nil) end)
	humanoid.MaxHealth, humanoid.Health, humanoid.WalkSpeed = maxHealth, maxHealth, speed
	active[clone] = true
	humanoid.Died:Connect(function()
		if token == waveToken and MatchState.GetState().Active then
			local userId = tonumber(clone:GetAttribute("LastDamagerUserId"))
			local killer = userId and Players:GetPlayerByUserId(userId)
			if killer then task.spawn(Stats.RecordZombieKill, killer, 1) end
			local dropId = clone:GetAttribute("DropItemId")
			local dropCount = tonumber(clone:GetAttribute("DropCount"))
			if type(dropId) == "string" and dropCount and dropCount > 0 and dropCount == math.floor(dropCount) then
				MatchState.AddCreatureDrop(dropId, dropCount)
			end
		end
		active[clone] = nil
		task.delay(3, function() if clone.Parent then clone:Destroy() end end)
	end)
	task.spawn(runAI, clone, token, zombieFolder.Parent)
	return clone
end

local function clearWave()
	waveToken += 1
	for zombieModel in pairs(active) do
		if zombieModel.Parent then
			local humanoid = zombieModel:FindFirstChildOfClass("Humanoid")
			if humanoid then zombieModel:SetAttribute("LastDamagerUserId", nil); humanoid.Health = 0 else zombieModel:Destroy() end
		end
		active[zombieModel] = nil
	end
end

local function spawnNight(day, isBloodMoon, isBossNight)
	local state = MatchState.GetState()
	zombieFolder:SetAttribute("IsBloodMoon", isBloodMoon == true)
	zombieFolder:SetAttribute("IsBossNight", isBossNight == true)
	local entries = WaveConfig.Waves[day]
	entries = entries and entries[state.Difficulty]
	if type(entries) ~= "table" then
		warn(string.format("[ChocoChaos] No approved wave configured for Day %d / %s", day, tostring(state.Difficulty)))
		return
	end
	local town = workspace.ChocoChaos_Phase1:WaitForChild("Town")
	local gate = town:FindFirstChild("Open Gate Arch")
	local gatePosition = gate and gate.Position or Vector3.new(0, 40, 229)
	local token = waveToken
	for _, entry in ipairs(entries) do
		if type(entry) == "table" and type(entry.Template) == "string" and type(entry.Count) == "number" and entry.Count > 0 and entry.Count == math.floor(entry.Count) then
			for index = 1, math.min(entry.Count, 100) do
				if token ~= waveToken then return end
				local offset = ((index - 1) % 7 - 3) * 5
				spawnOne(entry.Template, Vector3.new(gatePosition.X + offset, 3, gatePosition.Z - 14), token)
				task.wait(0.15)
			end
		end
	end
end

function Service.SpawnBoss(templateName, position)
	return spawnOne(templateName, position, waveToken, "ChocoChaosBossTemplates")
end

function Service.Init(dayNight)
	local root = workspace:WaitForChild("ChocoChaos_Phase1")
	local town = root:WaitForChild("Town")
	zombieFolder = town:FindFirstChild("Active Zombies")
	if not zombieFolder then zombieFolder = Instance.new("Folder"); zombieFolder.Name = "Active Zombies"; zombieFolder.Parent = town end
	dayNight.NightStarted:Connect(spawnNight)
	dayNight.Sunrise:Connect(clearWave)
	MatchState.MatchEnded:Connect(clearWave)
end
return Service