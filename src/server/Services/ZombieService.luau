local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WaveConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ZombieWaveConfig)
local Stats = require(script.Parent.PlayerStatsService)
local MatchState = require(script.Parent.MatchStateService)
local TownHeart = require(script.Parent.TownHeartService)
local CarryConfig = require(ReplicatedStorage.ChocoChaosShared.Config.CarryConfig)

local Service = {}
local active, waveToken, zombieFolder = {}, 0, nil

local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function finiteVector3(value)
	return typeof(value) == "Vector3"
		and finiteNumber(value.X)
		and finiteNumber(value.Y)
		and finiteNumber(value.Z)
end

local function positionOf(target)
	if target:IsA("Player") then
		local character = target.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		return root and root:IsA("BasePart") and root.Position
	elseif target:IsA("Model") or target:IsA("Folder") then
		local root = target:IsA("Model") and (target.PrimaryPart or target:FindFirstChild("HumanoidRootPart") or target:FindFirstChildWhichIsA("BasePart")) or target:FindFirstChildWhichIsA("BasePart")
		return root and root:IsA("BasePart") and root.Position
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
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then table.insert(targets, player) end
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

local function triggerPresentationAction(zombie, action, duration)
	local sequence = tonumber(zombie:GetAttribute("ChocoActionId")) or 0
	zombie:SetAttribute("ChocoAction", action)
	zombie:SetAttribute("ChocoActionDuration", duration or 0.5)
	zombie:SetAttribute("ChocoActionId", sequence + 1)
end

local function targetStillValid(target)
	if not target then return false end
	if target:IsA("Player") then
		if target.Parent ~= Players or not table.find(MatchState.GetParticipants(), target) then return false end
		local character = target.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return humanoid ~= nil and humanoid.Health > 0
	elseif target.Name == "Town Heart" then
		return target.Parent ~= nil and (TownHeart.GetHealth() or 0) > 0
	elseif target:IsA("Model") then
		return target.Parent ~= nil and (tonumber(target:GetAttribute("Health")) or 0) > 0
	end
	return false
end

local function activeCount()
	local count = 0
	for model in pairs(active) do
		if model.Parent and model:FindFirstChildOfClass("Humanoid") then count += 1 end
	end
	return count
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
	if not humanoid or not root or not root:IsA("BasePart") or not finiteNumber(damage) or damage <= 0 or not finiteNumber(range) or range <= 0 or not finiteNumber(cooldown) or cooldown <= 0 then
		warn("[ChocoChaos] Combat template requires Humanoid, root, AttackDamage, AttackRange, AttackCooldown:", zombie.Name)
		zombie:Destroy()
		active[zombie] = nil
		return
	end

	local nextAttack = 0
	local attackBusy = false
	local nextPathAt = 0
	local lastPathTarget
	while zombie.Parent and active[zombie] == true and humanoid.Health > 0
		and token == waveToken and MatchState.GetState().Active do
		local target = chooseTarget(zombie, town)
		local position = target and positionOf(target)
		local now = os.clock()
		if position then
			local distance = (position - root.Position).Magnitude
			if finiteNumber(distance) and distance <= range then
				humanoid:MoveTo(root.Position)
				if now >= nextAttack and not attackBusy then
					nextAttack = now + cooldown
					attackBusy = true
					triggerPresentationAction(zombie, "Attack", 0.68)
					-- The visible strike has a short wind-up. Damage is only applied
					-- if the target is still alive and in range when the swing connects.
					task.delay(0.29, function()
						if zombie.Parent and active[zombie] == true and humanoid.Health > 0
							and token == waveToken and MatchState.GetState().Active
							and targetStillValid(target) then
							local currentPosition = positionOf(target)
							if currentPosition and (currentPosition - root.Position).Magnitude <= range + 1.25 then
								damageTarget(target, damage, zombie)
							end
						end
						attackBusy = false
					end)
				end
			else
				local targetMoved = not lastPathTarget or (position - lastPathTarget).Magnitude >= 7
				if now >= nextPathAt or targetMoved then
					nextPathAt = now + 0.85
					lastPathTarget = position
					local path = PathfindingService:CreatePath({
						AgentRadius = 2,
						AgentHeight = 5,
						AgentCanJump = true,
						WaypointSpacing = 6,
					})
					local ok = pcall(function() path:ComputeAsync(root.Position, position) end)
					if ok and path.Status == Enum.PathStatus.Success then
						local waypoints = path:GetWaypoints()
						local waypoint = waypoints[math.min(2, #waypoints)]
						if waypoint then
							if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
							humanoid:MoveTo(waypoint.Position)
						else
							humanoid:MoveTo(position)
						end
					else
						humanoid:MoveTo(position)
					end
				end
			end
		end
		task.wait(0.28)
	end
	active[zombie] = nil
end
local function spawnOne(name, spawnPosition, token, templateFolderName)
	if type(name) ~= "string" or not finiteVector3(spawnPosition) then
		warn("[ChocoChaos] Rejected invalid creature spawn request.")
		return nil
	end
	local templates = ServerStorage:FindFirstChild(templateFolderName or "ChocoChaosZombieTemplates")
	local template = templates and templates:FindFirstChild(name)
	if not template or not template:IsA("Model") then warn("[ChocoChaos] Missing combat-ready zombie template:", name); return end
	local clone = template:Clone()
	clone.Name = name
	local isBoss = templateFolderName == "ChocoChaosBossTemplates"
	clone:SetAttribute("IsBoss", isBoss)
	clone:SetAttribute("VacuumCaptureAllowed", not isBoss and template:GetAttribute("VacuumCaptureAllowed") == true)
	clone:SetAttribute("CaptureTemplateName", template.Name)
	clone:SetAttribute("ChocoAction", "Spawn")
	clone:SetAttribute("ChocoActionDuration", 0.72)
	clone:SetAttribute("ChocoActionId", 1)
	local root = clone.PrimaryPart or clone:FindFirstChild("HumanoidRootPart")
	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	local maxHealth = tonumber(clone:GetAttribute("MaxHealth"))
	local speed = tonumber(clone:GetAttribute("MoveSpeed"))
	local damage = tonumber(clone:GetAttribute("AttackDamage"))
	local range = tonumber(clone:GetAttribute("AttackRange"))
	local cooldown = tonumber(clone:GetAttribute("AttackCooldown"))
	if not root or not root:IsA("BasePart") or not humanoid or not finiteNumber(maxHealth) or maxHealth <= 0 or not finiteNumber(speed) or speed <= 0
		or not finiteNumber(damage) or damage <= 0 or not finiteNumber(range) or range <= 0 or not finiteNumber(cooldown) or cooldown <= 0 then
		warn("[ChocoChaos] Template requires HumanoidRootPart, Humanoid, MaxHealth, MoveSpeed, AttackDamage, AttackRange and AttackCooldown:", name)
		clone:Destroy(); return
	end
	local rigScale = tonumber(clone:GetAttribute("ChocoChaosRigScale")) or 1
	local groundOffset = 3 * math.max(0, rigScale - 1)
	clone:PivotTo(CFrame.new(spawnPosition + Vector3.new(0, groundOffset, 0)))
	clone.Parent = zombieFolder
	humanoid.AutoRotate = true
	humanoid.BreakJointsOnDeath = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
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
	task.spawn(function()
		local ok, err = pcall(runAI, clone, token, zombieFolder.Parent)
		if not ok then
			-- A pathfinding/movement exception must not leave an inert enemy
			-- model occupying the world or consuming the active-zombie budget.
			active[clone] = nil
			warn("[ChocoChaos] Zombie AI stopped unexpectedly; cleaning up rig:", name, err)
			if clone.Parent then clone:Destroy() end
		end
	end)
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

local MAX_WAVE_SPAWNS_PER_NIGHT = 100

local function spawnNight(day, isBloodMoon, isBossNight)
	if WaveConfig.BalanceApproved ~= true then return end
	local state = MatchState.GetState()
	zombieFolder:SetAttribute("IsBloodMoon", isBloodMoon == true)
	zombieFolder:SetAttribute("IsBossNight", isBossNight == true)
	local waves = type(WaveConfig.Waves) == "table" and WaveConfig.Waves or {}
	local dayEntries = waves[day]
	local entries = type(dayEntries) == "table" and dayEntries[state.Difficulty] or nil
	if type(entries) ~= "table" then
		warn(string.format("[ChocoChaos] No approved wave configured for Day %d / %s", day, tostring(state.Difficulty)))
		return
	end
	local town = workspace.ChocoChaos_Phase1:WaitForChild("Town")
	local gate = town:FindFirstChild("Open Gate Arch")
	local gatePosition = gate and gate.Position or Vector3.new(0, 40, 399)
	local token = waveToken
	local spawnedThisNight = 0
	for _, entry in ipairs(entries) do
		if token ~= waveToken or not MatchState.GetState().Active then return end
		if type(entry) == "table" and type(entry.Template) == "string"
			and type(entry.Count) == "number" and entry.Count == entry.Count
			and entry.Count > 0 and entry.Count < math.huge and entry.Count == math.floor(entry.Count) then
			local remainingBudget = MAX_WAVE_SPAWNS_PER_NIGHT - spawnedThisNight
			if remainingBudget <= 0 then
				warn(string.format("[ChocoChaos] Day %d wave reached the %d-spawn safety cap; remaining entries were skipped.", day, MAX_WAVE_SPAWNS_PER_NIGHT))
				break
			end
			local spawnCount = math.min(entry.Count, remainingBudget)
			if spawnCount < entry.Count then
				warn(string.format("[ChocoChaos] Day %d entry %s was capped from %d to %d spawns.", day, entry.Template, entry.Count, spawnCount))
			end
			for index = 1, spawnCount do
				if token ~= waveToken or not MatchState.GetState().Active then return end
				local offset = ((spawnedThisNight % 9) - 4) * 6
				-- Spawn just outside the expanded south gate, still on Town Ground.
				spawnOne(entry.Template, Vector3.new(gatePosition.X + offset, 3, gatePosition.Z + 8), token)
				spawnedThisNight += 1
				task.wait(0.32)
			end
		else
			warn(string.format("[ChocoChaos] Skipping malformed wave entry on Day %d.", day))
		end
	end
end

function Service.CanVacuumCapture(model)
	if not zombieFolder or not model or not model:IsA("Model") or model.Parent ~= zombieFolder then return false end
	if active[model] ~= true or model:GetAttribute("VacuumCaptureAllowed") ~= true
		or model:GetAttribute("CaptureImmune") == true or model:GetAttribute("IsBoss") == true then return false end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	return humanoid ~= nil and humanoid.Health > 0 and root ~= nil and root:IsA("BasePart")
end

function Service.CaptureZombie(model)
	if not Service.CanVacuumCapture(model) then return false, "This zombie cannot be captured" end
	local templateName = tostring(model:GetAttribute("CaptureTemplateName") or model.Name)
	local displayName = tostring(model:GetAttribute("DisplayName") or model.Name)
	local rosterId = tostring(model:GetAttribute("RosterId") or templateName)
	active[model] = nil
	model:SetAttribute("CapturedByVacuum", true)
	model:Destroy()
	return true, templateName, displayName, rosterId
end

function Service.SpawnCapturedZombie(templateName, spawnPosition)
	if type(templateName) ~= "string" or not finiteVector3(spawnPosition) then
		return nil, "Invalid captured zombie release request"
	end
	if not MatchState.GetState().Active then return nil, "The match is not active" end
	if activeCount() >= CarryConfig.VacuumMaximumActiveZombies then
		return nil, "Too many zombies are active to release another one"
	end
	local templates = ServerStorage:FindFirstChild("ChocoChaosZombieTemplates")
	local template = templates and templates:FindFirstChild(templateName)
	if not template or not template:IsA("Model") or template:GetAttribute("VacuumCaptureAllowed") ~= true
		or template:GetAttribute("CaptureImmune") == true then
		return nil, "That captured zombie template is no longer available"
	end
	return spawnOne(templateName, spawnPosition, waveToken, "ChocoChaosZombieTemplates")
end

function Service.SpawnBoss(templateName, position)
	return spawnOne(templateName, position, waveToken, "ChocoChaosBossTemplates")
end

function Service.GetActiveCount()
	return activeCount()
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