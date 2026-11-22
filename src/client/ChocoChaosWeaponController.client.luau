local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local fireRemote = remotes:WaitForChild("FireWeapon")
local mouse = player:GetMouse()
local UserInputService = game:GetService("UserInputService")
local bound = setmetatable({}, {__mode = "k"})
local equippedState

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
	local state = {Tracks = {}, LastUse = 0, EquipStarted = os.clock(), Character = character, Class = tool:GetAttribute("WeaponClass") or "Blaster", PhaseOffset = math.random() * math.pi * 2}
	state.RightShoulder = character:FindFirstChild("Right Shoulder", true) or character:FindFirstChild("RightShoulder", true)
	state.LeftShoulder = character:FindFirstChild("Left Shoulder", true) or character:FindFirstChild("LeftShoulder", true)
	state.Procedural = not (clips and (validId(clips.Equip) or validId(clips.Idle) or validId(clips.Use)))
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

local function showWeaponEffect(tool, state)
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return end
	local effect = Instance.new("Part")
	effect.Name = state.Class == "Melee" and "ChocoCandySlash" or "ChocoWeaponFlash"
	effect.Anchored = true
	effect.CanCollide = false
	effect.CanTouch = false
	effect.CanQuery = false
	effect.Material = Enum.Material.Neon
	effect.Transparency = 0.16
	local color = state.Class == "Magic" and Color3.fromRGB(147, 190, 255)
		or state.Class == "Energy" and Color3.fromRGB(119, 235, 211)
		or state.Class == "HeavyEnergy" and Color3.fromRGB(255, 157, 91)
		or state.Class == "Melee" and Color3.fromRGB(255, 221, 151)
		or Color3.fromRGB(255, 193, 119)
	effect.Color = color
	if state.Class == "Melee" then
		effect.Size = Vector3.new(0.16, 2.8, 0.28)
		effect.CFrame = handle.CFrame * CFrame.new(0, 0, -1.7) * CFrame.Angles(0, 0, math.rad(-35))
	else
		effect.Shape = Enum.PartType.Ball
		effect.Size = Vector3.new(0.42, 0.42, 0.42)
		effect.CFrame = handle.CFrame * CFrame.new(0, 0.12, -3.4)
	end
	effect.Parent = workspace
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 1.2
	light.Range = 8
	light.Parent = effect
	local targetSize = state.Class == "Melee" and Vector3.new(0.08, 4.2, 0.16) or Vector3.new(1.2, 1.2, 1.2)
	TweenService:Create(effect, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetSize,
		Transparency = 1,
	}):Play()
	Debris:AddItem(effect, 0.18)
end

local function bindTool(tool)
	if not tool:IsA("Tool") or bound[tool] then return end
	bound[tool] = true
	local state
	tool.Equipped:Connect(function()
		if state then stopTracks(state) end
		state = loadTracks(tool)
		equippedState = state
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
		local camera = workspace.CurrentCamera
		local direction
		if UserInputService.TouchEnabled and camera then
			direction = camera.CFrame.LookVector
		else
			local target = mouse.Hit.Position
			direction = target - head.Position
		end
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
		if state then showWeaponEffect(tool, state) end
	end)
	tool.Unequipped:Connect(function()
		if state then
			stopTracks(state)
			if state.RightShoulder then state.RightShoulder.Transform = CFrame.identity end
			if state.LeftShoulder then state.LeftShoulder.Transform = CFrame.identity end
			if equippedState == state then equippedState = nil end
			state = nil
		end
	end)
	tool.Destroying:Connect(function()
		if state then
			stopTracks(state)
			if equippedState == state then equippedState = nil end
			state = nil
		end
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

RunService.RenderStepped:Connect(function()
	local state = equippedState
	if not state or not state.Procedural or not state.Character or not state.Character.Parent then return end
	local now = os.clock()
	local elapsed = now - state.LastUse
	local recoil = elapsed < 0.18 and math.sin(math.clamp(elapsed / 0.18, 0, 1) * math.pi) * 0.55 or 0
	local hold = state.Class == "Melee" and -0.75 or state.Class == "HeavyEnergy" and -0.95 or -0.42
	local humanoid = state.Character:FindFirstChildOfClass("Humanoid")
	local movement = humanoid and math.clamp(humanoid.MoveDirection.Magnitude, 0, 1) or 0
	local phase = now * 2.15 + (state.PhaseOffset or 0)
	local sway = math.sin(phase) * 0.026
	local bob = math.sin(now * 8.2 + (state.PhaseOffset or 0)) * 0.038 * movement
		+ math.sin(phase * 0.55) * 0.009
	local roll = state.Class == "Melee" and 0.42 or state.Class == "HeavyEnergy" and 0.12 or 0.18
	if state.RightShoulder and state.RightShoulder.Parent then
		state.RightShoulder.Transform = CFrame.new(0, bob, 0)
			* CFrame.Angles(hold - recoil + sway, 0, roll + sway * 0.35)
	end
	if state.LeftShoulder and state.LeftShoulder.Parent then
		state.LeftShoulder.Transform = CFrame.new(0, bob * 0.7, 0)
			* CFrame.Angles(-0.12 + sway * 0.22, 0, -0.12 - sway * 0.22)
	end
end)

local backpack = player:WaitForChild("Backpack")
watchContainer(backpack)
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end
