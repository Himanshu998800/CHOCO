local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local fireRemote = remotes:WaitForChild("FireWeapon")
local mouse = player:GetMouse()
local bound = setmetatable({}, {__mode = "k"})

local function validId(value)
	return type(value) == "string" and value ~= "" and string.match(value, "^%d+$") ~= nil
end

local function stopTracks(state)
	for _, track in pairs(state.Tracks) do
		pcall(function() track:Stop(Config.Playback.FadeTime); track:Destroy() end)
	end
	table.clear(state.Tracks)
end

local function loadTracks(tool)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return nil end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then animator = Instance.new("Animator"); animator.Parent = humanoid end
	local clips = Config.Weapons[tool.Name] or Config.WeaponDefault
	local state = {Tracks = {}, LastUse = 0}
	for name, id in pairs(clips or {}) do
		if validId(id) then
			local animation = Instance.new("Animation")
			animation.AnimationId = "rbxassetid://" .. id
			local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
			if ok and track then
				track.Priority = name == "Idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Action
				state.Tracks[name] = track
			end
			animation:Destroy()
		end
	end
	return state
end

local function bindTool(tool)
	if not tool:IsA("Tool") or bound[tool] then return end
	bound[tool] = true
	local state
	tool.Equipped:Connect(function()
		if state then stopTracks(state) end
		state = loadTracks(tool)
		if state and state.Tracks.Equip then
			state.Tracks.Equip:Play(Config.Playback.FadeTime)
			state.Tracks.Equip.Ended:Once(function()
				if tool.Parent == player.Character and state and state.Tracks.Idle then state.Tracks.Idle:Play(Config.Playback.FadeTime) end
			end)
		elseif state and state.Tracks.Idle then
			state.Tracks.Idle:Play(Config.Playback.FadeTime)
		end
	end)
	tool.Activated:Connect(function()
		if player:GetAttribute("InChocoMatch") ~= true then return end
		local character = player.Character
		local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
		if not head then return end
		local target = mouse.Hit.Position
		local direction = target - head.Position
		if direction.Magnitude < 0.1 then
			local camera = workspace.CurrentCamera
			direction = camera and camera.CFrame.LookVector or head.CFrame.LookVector
		end
		local fireRate = tonumber(tool:GetAttribute("FireRate")) or 1
		local now = os.clock()
		if state and now - state.LastUse < 1 / math.max(0.1, fireRate) then return end
		if state then
			state.LastUse = now
			if state.Tracks.Use then state.Tracks.Use:Play(Config.Playback.FadeTime) end
		end
		fireRemote:FireServer(tool.Name, direction.Unit)
	end)
	tool.Unequipped:Connect(function()
		if state then stopTracks(state); state = nil end
	end)
	tool.Destroying:Connect(function()
		if state then stopTracks(state); state = nil end
		bound[tool] = nil
	end)
end

local function watchContainer(container)
	if not container then return end
	for _, child in ipairs(container:GetChildren()) do bindTool(child) end
	container.ChildAdded:Connect(bindTool)
end

local function watchCharacter(character)
	watchContainer(character)
	character.ChildAdded:Connect(function(child) if child:IsA("Tool") then bindTool(child) end end)
end

local backpack = player:WaitForChild("Backpack")
watchContainer(backpack)
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end
