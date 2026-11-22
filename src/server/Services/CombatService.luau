local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MatchState = require(script.Parent.MatchStateService)
local Service = {}
local lastShot = {}

local function getEquippedTool(player, name)
	local character = player.Character
	if not character then return nil end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") and child.Name == name then return child end
	end
	return nil
end

local function getZombieModel(hitInstance, zombieFolder)
	local current = hitInstance
	while current and current ~= workspace do
		if current:IsA("Model") and current.Parent == zombieFolder then return current end
		current = current.Parent
	end
	return nil
end

local function fire(player, toolName, aimDirection)
	if type(toolName) ~= "string" or typeof(aimDirection) ~= "Vector3" then return end
	local match = MatchState.GetState()
	if not match.Active or not table.find(MatchState.GetParticipants(), player) then return end
	if aimDirection.Magnitude < 0.9 or aimDirection.Magnitude > 1.1 then return end
	local stateRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = stateRoot and stateRoot:FindFirstChild("Town")
	local zombies = town and town:FindFirstChild("Active Zombies")
	if not zombies then return end
	local tool = getEquippedTool(player, toolName)
	if not tool or tool:GetAttribute("UnlimitedAmmo") ~= true then return end
	local damage = tonumber(tool:GetAttribute("Damage"))
	local range = tonumber(tool:GetAttribute("Range"))
	local fireRate = tonumber(tool:GetAttribute("FireRate"))
	if not damage or damage <= 0 or not range or range <= 0 or not fireRate or fireRate <= 0 then return end

	local key = tostring(player.UserId) .. ":" .. toolName
	local now = os.clock()
	local interval = 1 / fireRate
	if lastShot[key] and now - lastShot[key] < interval then return end
	lastShot[key] = now

	local character = player.Character
	local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid or humanoid.Health <= 0 then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = true
	local result = workspace:Raycast(head.Position, aimDirection.Unit * range, params)
	if not result then return end
	local zombie = getZombieModel(result.Instance, zombies)
	if not zombie then return end
	local zombieHumanoid = zombie:FindFirstChildOfClass("Humanoid")
	if not zombieHumanoid or zombieHumanoid.Health <= 0 then return end
	zombie:SetAttribute("LastDamagerUserId", player.UserId)
	local actionSequence = tonumber(zombie:GetAttribute("ChocoActionId")) or 0
	zombie:SetAttribute("ChocoAction", "HitReact")
	zombie:SetAttribute("ChocoActionId", actionSequence + 1)
	local boostUntil = tonumber(player:GetAttribute("ChocoDamageBoostUntil")) or 0
	local boostMultiplier = tonumber(player:GetAttribute("ChocoDamageBoostMultiplier")) or 1
	if boostUntil > os.clock() then damage *= math.clamp(boostMultiplier, 1, 2) end
	zombieHumanoid:TakeDamage(damage)
end

function Service.Init()
	local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
	local remote = remotes:FindFirstChild("FireWeapon") or Instance.new("RemoteEvent")
	remote.Name, remote.Parent = "FireWeapon", remotes
	remote.OnServerEvent:Connect(fire)
	Players.PlayerRemoving:Connect(function(player)
		local prefix = tostring(player.UserId) .. ":"
		for key in pairs(lastShot) do if string.sub(key, 1, #prefix) == prefix then lastShot[key] = nil end end
	end)
end
return Service