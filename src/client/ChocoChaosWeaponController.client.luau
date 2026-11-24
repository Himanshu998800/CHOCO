local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local fireRemote = remotes:WaitForChild("FireWeapon")
local hitFeedbackRemote = remotes:WaitForChild("WeaponHitConfirmed")

local feedbackGui = Instance.new("ScreenGui")
feedbackGui.Name = "ChocoChaosHitFeedback"
feedbackGui.ResetOnSpawn = false
feedbackGui.IgnoreGuiInset = true
feedbackGui.DisplayOrder = 28
feedbackGui.Parent = player:WaitForChild("PlayerGui")

local hitMarker = Instance.new("Frame")
hitMarker.Name = "HitMarker"
hitMarker.AnchorPoint = Vector2.new(0.5, 0.5)
hitMarker.Position = UDim2.fromScale(0.5, 0.5)
hitMarker.Size = UDim2.fromOffset(1, 1)
hitMarker.BackgroundTransparency = 1
hitMarker.Parent = feedbackGui

local markerParts = {}
for index = 1, 4 do
	local segment = Instance.new("Frame")
	segment.Name = "Segment" .. index
	segment.AnchorPoint = Vector2.new(0.5, 0.5)
	segment.Size = UDim2.fromOffset(9, 2)
	segment.BackgroundColor3 = Color3.fromRGB(255, 236, 190)
	segment.BorderSizePixel = 0
	segment.Visible = false
	segment.Parent = hitMarker
	markerParts[index] = segment
end
markerParts[1].Position = UDim2.fromOffset(-6, -6)
markerParts[1].Rotation = 45
markerParts[2].Position = UDim2.fromOffset(6, -6)
markerParts[2].Rotation = -45
markerParts[3].Position = UDim2.fromOffset(-6, 6)
markerParts[3].Rotation = -45
markerParts[4].Position = UDim2.fromOffset(6, 6)
markerParts[4].Rotation = 45

local hitLabel = Instance.new("TextLabel")
hitLabel.Name = "HitLabel"
hitLabel.AnchorPoint = Vector2.new(0.5, 0)
hitLabel.Position = UDim2.new(0.5, 0, 0.5, 18)
hitLabel.Size = UDim2.fromOffset(100, 20)
hitLabel.BackgroundTransparency = 1
hitLabel.Font = Enum.Font.GothamBlack
hitLabel.TextSize = 11
hitLabel.TextColor3 = Color3.fromRGB(255, 236, 190)
hitLabel.TextStrokeTransparency = 0.45
hitLabel.Text = ""
hitLabel.Visible = false
hitLabel.Parent = feedbackGui

local feedbackToken = 0
local function showHitFeedback(defeated)
	feedbackToken += 1
	local token = feedbackToken
	local color = defeated and Color3.fromRGB(255, 191, 103) or Color3.fromRGB(255, 236, 190)
	for _, segment in ipairs(markerParts) do
		segment.Visible = true
		segment.BackgroundColor3 = color
		segment.Size = UDim2.fromOffset(9, 2)
	end
	hitLabel.Text = defeated and "DOWN!" or "HIT"
	hitLabel.TextColor3 = color
	hitLabel.Visible = true
	hitLabel.TextTransparency = 0
	task.delay(0.24, function()
		if feedbackToken ~= token then return end
		for _, segment in ipairs(markerParts) do
			segment.Visible = false
		end
		hitLabel.Visible = false
	end)
end
hitFeedbackRemote.OnClientEvent:Connect(showHitFeedback)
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

local function showCandyBurst(origin, color, state)
	local count = state.Class == "HeavyEnergy" and 9
		or state.Class == "Magic" and 7
		or state.Class == "Energy" and 6
		or state.Class == "Melee" and 4
		or 5
	local spread = state.Class == "HeavyEnergy" and 1.15 or 0.72
	for index = 1, count do
		local angle = (math.pi * 2 * index / count) + (state.PhaseOffset or 0)
		local direction = Vector3.new(math.cos(angle), math.sin(angle), (index % 2 == 0) and -0.45 or 0.25).Unit
		local bead = Instance.new("Part")
		bead.Name = "ChocoMuzzleSpark"
		bead.Shape = index % 3 == 0 and Enum.PartType.Block or Enum.PartType.Ball
		bead.Size = Vector3.new(0.16, 0.16, 0.16)
		bead.Material = Enum.Material.Neon
		bead.Color = color
		bead.Anchored = true
		bead.CanCollide = false
		bead.CanTouch = false
		bead.CanQuery = false
		bead.CastShadow = false
		bead.CFrame = CFrame.new(origin)
		bead.Parent = workspace
		local destination = origin + direction * spread
		TweenService:Create(bead, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = destination,
			Size = Vector3.new(0.035, 0.035, 0.035),
			Transparency = 1,
		}):Play()
		Debris:AddItem(bead, 0.19)
	end
end

local function showWeaponEffect(tool, state)
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return end
	local muzzle = handle:FindFirstChild("ChocoMuzzle")
	local muzzleFrame = muzzle and muzzle:IsA("Attachment") and muzzle.WorldCFrame
		or handle.CFrame * CFrame.new(0, 0.12, -3.4)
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
		effect.CFrame = muzzleFrame
	end
	effect.Parent = workspace
	if state.Class ~= "Melee" then
		showCandyBurst(muzzleFrame.Position, color, state)
	end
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

local function showCandyTrail(tool, direction, state)
	if state.Class == "Melee" then return end
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return end

	local muzzle = handle:FindFirstChild("ChocoMuzzle")
	local origin = muzzle and muzzle:IsA("Attachment") and muzzle.WorldPosition
		or (handle.Position + handle.CFrame.LookVector * math.max(0.7, handle.Size.Z * 0.5))
	local range = math.clamp(tonumber(tool:GetAttribute("Range")) or 120, 8, 500)
	local character = player.Character
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = character and {character, tool} or {tool}
	params.IgnoreWater = true
	local result = workspace:Raycast(origin, direction.Unit * range, params)
	local finish = result and result.Position or (origin + direction.Unit * range)
	local distance = (finish - origin).Magnitude
	if distance < 0.5 then return end

	local color = state.Class == "Magic" and Color3.fromRGB(147, 190, 255)
		or state.Class == "Energy" and Color3.fromRGB(119, 235, 211)
		or state.Class == "HeavyEnergy" and Color3.fromRGB(255, 157, 91)
		or Color3.fromRGB(255, 211, 137)
	local trail = Instance.new("Part")
	trail.Name = "LocalChocoTrail"
	trail.Anchored = true
	trail.CanCollide = false
	trail.CanTouch = false
	trail.CanQuery = false
	trail.CastShadow = false
	trail.Material = Enum.Material.Neon
	trail.Color = color
	trail.Transparency = 0.12
	trail.Size = Vector3.new(0.12, 0.12, distance)
	trail.CFrame = CFrame.lookAt((origin + finish) * 0.5, finish)
	trail.Parent = workspace
	TweenService:Create(trail, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
		Size = Vector3.new(0.025, 0.025, distance),
	}):Play()
	Debris:AddItem(trail, 0.16)

	if result then
		local impact = Instance.new("Part")
		impact.Name = "LocalCandyImpact"
		impact.Shape = Enum.PartType.Ball
		impact.Anchored = true
		impact.CanCollide = false
		impact.CanTouch = false
		impact.CanQuery = false
		impact.CastShadow = false
		impact.Material = Enum.Material.Neon
		impact.Color = color
		impact.Transparency = 0.18
		impact.Size = Vector3.new(0.22, 0.22, 0.22)
		impact.CFrame = CFrame.new(finish)
		impact.Parent = workspace
		TweenService:Create(impact, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.9, 0.9, 0.9),
			Transparency = 1,
		}):Play()
		Debris:AddItem(impact, 0.22)
	end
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
		if state then
			showWeaponEffect(tool, state)
			showCandyTrail(tool, direction, state)
		end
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
