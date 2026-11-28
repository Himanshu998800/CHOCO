local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

-- Zombie presentation is Match-only. Avoid an idle RenderStepped listener in Lobby.
local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
local townRoot = worldRoot and worldRoot:FindFirstChild("Town")
local zombieFolder = townRoot and townRoot:FindFirstChild("Active Zombies")
if not zombieFolder then return end

local activeTracks = {}
local warnedProfiles = {}

local function makeSpawnPulse(position, isSpecial)
	local pulse = Instance.new("Part")
	pulse.Name = isSpecial and "ChocoExploderBurstVisual" or "ChocoZombieSpawnPulse"
	pulse.Shape = Enum.PartType.Cylinder
	pulse.Material = Enum.Material.Neon
	pulse.Color = isSpecial and Color3.fromRGB(255, 112, 65) or Color3.fromRGB(111, 224, 190)
	pulse.Transparency = 0.22
	pulse.Anchored = true
	pulse.CanCollide = false
	pulse.CanTouch = false
	pulse.CanQuery = false
	pulse.Size = Vector3.new(0.22, 1.4, 1.4)
	pulse.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	pulse.Parent = workspace
	local targetSize = isSpecial and Vector3.new(0.22, 18, 18) or Vector3.new(0.22, 6, 6)
	TweenService:Create(pulse, TweenInfo.new(isSpecial and 0.5 or 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetSize,
		Transparency = 1,
	}):Play()
	Debris:AddItem(pulse, 0.7)
end

local function revealZombie(model)
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("BasePart") then
			local original = item.LocalTransparencyModifier
			item.LocalTransparencyModifier = 1
			TweenService:Create(item, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				LocalTransparencyModifier = original,
			}):Play()
		end
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "ChocoZombieSpawnReveal"
	highlight.Adornee = model
	highlight.FillColor = Color3.fromRGB(140, 229, 199)
	highlight.OutlineColor = Color3.fromRGB(255, 224, 162)
	highlight.FillTransparency = 0.72
	highlight.OutlineTransparency = 0.25
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = model
	TweenService:Create(highlight, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FillTransparency = 1,
		OutlineTransparency = 1,
	}):Play()
	Debris:AddItem(highlight, 0.75)
end

local function makeChocolateDeathBurst(model)
	local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local palette = {
		Color3.fromRGB(78, 42, 34),
		Color3.fromRGB(142, 83, 55),
		Color3.fromRGB(221, 157, 91),
		Color3.fromRGB(255, 222, 164),
	}
	for index = 1, 10 do
		local angle = (math.pi * 2 * index) / 10
		local direction = Vector3.new(math.cos(angle), 0.45 + (index % 3) * 0.12, math.sin(angle)).Unit
		local crumb = Instance.new("Part")
		crumb.Name = "ChocoDeathSprinkle"
		crumb.Shape = index % 3 == 0 and Enum.PartType.Ball or Enum.PartType.Block
		crumb.Size = Vector3.new(0.22, 0.22, 0.22) * (index % 2 == 0 and 1.35 or 1)
		crumb.Material = Enum.Material.SmoothPlastic
		crumb.Color = palette[((index - 1) % #palette) + 1]
		crumb.Anchored = true
		crumb.CanCollide = false
		crumb.CanTouch = false
		crumb.CanQuery = false
		crumb.CFrame = CFrame.new(root.Position + Vector3.new(0, 1.1, 0))
		crumb.Parent = workspace
		local distance = 2.2 + (index % 3) * 0.65
		local target = crumb.Position + direction * distance + Vector3.new(0, 0.7, 0)
		TweenService:Create(crumb, TweenInfo.new(0.58, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = target,
			Size = Vector3.new(0.04, 0.04, 0.04),
			Transparency = 1,
		}):Play()
		Debris:AddItem(crumb, 0.7)
	end
	local flash = Instance.new("Highlight")
	flash.Name = "ChocoDeathHighlight"
	flash.Adornee = model
	flash.FillColor = Color3.fromRGB(255, 214, 147)
	flash.OutlineColor = Color3.fromRGB(116, 65, 46)
	flash.FillTransparency = 0.35
	flash.OutlineTransparency = 0.18
	flash.DepthMode = Enum.HighlightDepthMode.Occluded
	flash.Parent = model
	TweenService:Create(flash, TweenInfo.new(0.62, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FillTransparency = 1,
		OutlineTransparency = 1,
	}):Play()
	Debris:AddItem(flash, 0.7)
	task.delay(0.72, function()
		if not model.Parent then return end
		for _, item in ipairs(model:GetDescendants()) do
			if item:IsA("BasePart") then
				TweenService:Create(item, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					LocalTransparencyModifier = 1,
				}):Play()
			end
		end
	end)
end

local function attachBossHealthBar(model, humanoid, root)
	if model:GetAttribute("IsBoss") ~= true or not root then return nil end
	local gui = Instance.new("BillboardGui")
	gui.Name = "ChocoBossHealthBar"
	gui.Adornee = root
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.MaxDistance = 220
	gui.Size = UDim2.fromOffset(250, 58)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.7 + (tonumber(model:GetAttribute("ChocoChaosRigScale")) or 1) * 0.65, 0)
	gui.Parent = model

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(48, 27, 25)
	card.BackgroundTransparency = 0.12
	card.BorderSizePixel = 0
	card.Parent = gui
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 12)
	cardCorner.Parent = card
	local border = Instance.new("UIStroke")
	border.Color = Color3.fromRGB(231, 177, 103)
	border.Thickness = 1.6
	border.Transparency = 0.08
	border.Parent = card

	local name = Instance.new("TextLabel")
	name.Name = "BossName"
	name.BackgroundTransparency = 1
	name.Position = UDim2.fromOffset(12, 4)
	name.Size = UDim2.new(1, -24, 0, 22)
	name.Font = Enum.Font.GothamBlack
	name.Text = string.upper(tostring(model:GetAttribute("DisplayName") or model.Name))
	name.TextColor3 = Color3.fromRGB(255, 231, 190)
	name.TextSize = 14
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Parent = card

	local track = Instance.new("Frame")
	track.Name = "HealthTrack"
	track.Position = UDim2.fromOffset(12, 31)
	track.Size = UDim2.new(1, -24, 0, 14)
	track.BackgroundColor3 = Color3.fromRGB(83, 49, 41)
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Parent = card
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Name = "HealthFill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(224, 103, 75)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local value = Instance.new("TextLabel")
	value.Name = "HealthValue"
	value.BackgroundTransparency = 1
	value.Size = UDim2.fromScale(1, 1)
	value.Font = Enum.Font.GothamBold
	value.TextColor3 = Color3.fromRGB(255, 249, 231)
	value.TextSize = 10
	value.Text = string.format("%d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
	value.Parent = track

	local function update(animate)
		if not gui.Parent then return end
		local maximum = math.max(1, humanoid.MaxHealth)
		local ratio = math.clamp(humanoid.Health / maximum, 0, 1)
		value.Text = string.format("%d / %d", math.max(0, math.ceil(humanoid.Health)), math.ceil(maximum))
		local goal = {Size = UDim2.fromScale(ratio, 1)}
		if animate then
			TweenService:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
		else
			fill.Size = goal.Size
		end
		fill.BackgroundColor3 = ratio <= 0.25 and Color3.fromRGB(225, 74, 66)
			or ratio <= 0.55 and Color3.fromRGB(235, 151, 72)
			or Color3.fromRGB(224, 103, 75)
	end
	update(false)
	return {Gui = gui, Update = update}
end

local function makeHitFlash(model)
	local flash = Instance.new("Highlight")
	flash.Name = "ChocoZombieHitFlash"
	flash.Adornee = model
	flash.FillColor = Color3.fromRGB(255, 226, 185)
	flash.OutlineColor = Color3.fromRGB(255, 145, 137)
	flash.FillTransparency = 0.48
	flash.OutlineTransparency = 0.12
	flash.DepthMode = Enum.HighlightDepthMode.Occluded
	flash.Parent = model
	TweenService:Create(flash, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FillTransparency = 1,
		OutlineTransparency = 1,
	}):Play()
	Debris:AddItem(flash, 0.4)
end

local function validAnimationId(value)
	return type(value) == "string" and value ~= "" and string.match(value, "^%d+$") ~= nil
end

local function stopLocomotion(state)
	for _, name in ipairs({"Idle", "Walk", "Run"}) do
		local track = state.Tracks[name]
		if track and track.IsPlaying then track:Stop(Config.Playback.FadeTime) end
	end
end

local function playMovement(state)
	if state.ActionUntil and os.clock() < state.ActionUntil then return end
	local speed = state.LastSpeed or 0
	if speed < Config.Playback.MovementThreshold then
		local idle = state.Tracks.Idle
		if idle and not idle.IsPlaying then stopLocomotion(state); idle:Play(Config.Playback.FadeTime) end
	elseif speed >= Config.Playback.RunSpeedThreshold and state.Tracks.Run then
		local run = state.Tracks.Run
		if not run.IsPlaying then stopLocomotion(state); run:Play(Config.Playback.FadeTime) end
	else
		local walk = state.Tracks.Walk
		if walk and not walk.IsPlaying then stopLocomotion(state); walk:Play(Config.Playback.FadeTime)
		elseif not walk then
			local idle = state.Tracks.Idle
			if idle and not idle.IsPlaying then idle:Play(Config.Playback.FadeTime) end
		end
	end
end

local ACTION_DURATIONS = {
	Spawn = 0.72,
	Attack = 0.68,
	HitReact = 0.5,
	Special = 0.82,
}

local function playAction(state, name)
	local track = state.Tracks[name]
	stopLocomotion(state)
	state.Action = name
	state.ActionToken = (state.ActionToken or 0) + 1
	local actionToken = state.ActionToken
	local fallbackDuration = tonumber(state.Model:GetAttribute("ChocoActionDuration")) or ACTION_DURATIONS[name] or 0.5
	state.ActionStarted = os.clock()
	state.ActionDuration = math.max(track and track.Length or 0, fallbackDuration)
	state.ActionUntil = state.ActionStarted + state.ActionDuration
	if track then
		track:Play(Config.Playback.FadeTime)
		track.Ended:Once(function()
			if state.Destroyed or state.Dead or state.ActionToken ~= actionToken then return end
			state.ActionUntil = 0
			state.Action = nil
			playMovement(state)
		end)
	end
	return true
end

local function attachZombie(model)
	if activeTracks[model] or not model:IsA("Model") then return end
	local folder = model.Parent
	if not folder or folder.Name ~= "Active Zombies" then return end
	local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 5)
	if not humanoid or not model.Parent then return end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local profileName = model:GetAttribute("ChocoAnimationProfile") or "Walker"
	local profile = Config.Profiles[profileName] or Config.Profiles.Walker
	local motors = {}
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("Motor6D") then motors[item.Name] = item end
	end
	local state = {Model = model, Tracks = {}, Connections = {}, Motors = motors, LastSpeed = 0, ActionUntil = 0, Destroyed = false, Dead = false, PhaseOffset = math.random() * math.pi * 2}
	activeTracks[model] = state
	local initialRoot = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if model:GetAttribute("IsBoss") == true then
		state.BossBar = attachBossHealthBar(model, humanoid, initialRoot)
		state.Connections.BossHealth = humanoid.HealthChanged:Connect(function()
			if state.BossBar then state.BossBar.Update(true) end
		end)
	end
	if initialRoot then
		local special = model:GetAttribute("ChocoSpawnEffect") == "CocoaBurst" or model:GetAttribute("ChocoSpawnEffect") == "Portal"
		makeSpawnPulse(initialRoot.Position, special)
		revealZombie(model)
	end

	for clipName, assetId in pairs(profile) do
		if validAnimationId(assetId) then
			local animation = Instance.new("Animation")
			animation.Name = "Choco" .. clipName
			animation.AnimationId = "rbxassetid://" .. assetId
			local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
			if ok and track then
				track.Priority = (clipName == "Idle" or clipName == "Walk" or clipName == "Run") and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action
				state.Tracks[clipName] = track
			end
			animation:Destroy()
		end
	end

	if next(state.Tracks) == nil and not warnedProfiles[profileName] then
		warnedProfiles[profileName] = true
		warn("[CHOCO] No published animation IDs configured for zombie profile:", profileName)
	end

	state.Connections.Running = humanoid.Running:Connect(function(speed)
		state.LastSpeed = speed
		playMovement(state)
	end)
	state.Connections.Action = model:GetAttributeChangedSignal("ChocoActionId"):Connect(function()
		local action = model:GetAttribute("ChocoAction")
		if action == "Spawn" or action == "Attack" or action == "HitReact" or action == "Special" then
			if action == "HitReact" then makeHitFlash(model) end
			playAction(state, action)
		end
	end)
	state.Connections.Died = humanoid.Died:Connect(function()
		state.Dead = true
		state.DeathStarted = os.clock()
		state.ActionUntil = 0
		stopLocomotion(state)
		makeChocolateDeathBurst(model)
		if state.BossBar and state.BossBar.Gui then
			local bossGui = state.BossBar.Gui
			TweenService:Create(bossGui, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(250, 0),
			}):Play()
			Debris:AddItem(bossGui, 0.4)
		end
		local death = state.Tracks.Death
		if death then
			death:Play(Config.Playback.FadeTime)
		else
			state.DeathUntil = state.DeathStarted + 0.72
		end
		local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
		if root and profileName == "Exploder" then makeSpawnPulse(root.Position, true) end
	end)
	local initialAction = model:GetAttribute("ChocoAction")
	if initialAction == "Spawn" or initialAction == "Attack" or initialAction == "HitReact" or initialAction == "Special" then
		if initialAction == "HitReact" then makeHitFlash(model) end
		playAction(state, initialAction)
	else
		playMovement(state)
	end
	state.Connections.Destroying = model.Destroying:Connect(function()
		state.Destroyed = true
		for _, connection in pairs(state.Connections) do connection:Disconnect() end
		for _, track in pairs(state.Tracks) do pcall(function() track:Stop(0); track:Destroy() end) end
		activeTracks[model] = nil
	end)
	if not initialAction and state.Tracks.Spawn then playAction(state, "Spawn") end
end

local function watchFolder(folder)
	for _, child in ipairs(folder:GetChildren()) do task.spawn(attachZombie, child) end
	folder.ChildAdded:Connect(function(child) task.defer(attachZombie, child) end)
end

local function watchTown()
	watchFolder(zombieFolder)
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for model, state in pairs(activeTracks) do
		if state.Destroyed or not model.Parent then continue end

		local joints = state.Motors
		if state.Dead then
			local deathTrack = state.Tracks.Death
			if deathTrack and deathTrack.IsPlaying then continue end
			local progress = math.clamp((now - (state.DeathStarted or now)) / 0.72, 0, 1)
			for _, joint in pairs(joints) do joint.Transform = CFrame.identity end
			local rootJoint = joints.RootJoint
			local neck = joints.Neck
			local leftShoulder, rightShoulder = joints["Left Shoulder"], joints["Right Shoulder"]
			if rootJoint then rootJoint.Transform = CFrame.Angles(-1.1 * progress, 0, 0.18 * progress) end
			if neck then neck.Transform = CFrame.Angles(0.45 * progress, 0, -0.12 * progress) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.8 * progress, 0, -0.2 * progress) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.8 * progress, 0, 0.2 * progress) end
			continue
		end

		local actionTrack = state.Action and state.Tracks[state.Action]
		local actionTrackPlaying = actionTrack and actionTrack.IsPlaying
		local speed = state.LastSpeed or 0
		local movementTrack = speed > Config.Playback.MovementThreshold
			and ((speed >= Config.Playback.RunSpeedThreshold and state.Tracks.Run) or state.Tracks.Walk)
			or state.Tracks.Idle
		if actionTrackPlaying or (state.ActionUntil <= now and movementTrack and movementTrack.IsPlaying) then
			continue
		end
		if state.ActionUntil > 0 and now >= state.ActionUntil then
			state.ActionUntil = 0
			state.Action = nil
		end

		for _, joint in pairs(joints) do
			joint.Transform = CFrame.identity
		end

		local profile = model:GetAttribute("ChocoAnimationProfile") or "Walker"
		local moving = speed > 0.5
		local phaseOffset = state.PhaseOffset or 0
		local frequency = profile == "Runner" and 12.5
			or profile == "Crawler" and 5.2
			or (profile == "Heavy" or profile == "Boss") and 4.6
			or profile == "Exploder" and 7.2
			or 7.8
		local amplitude = profile == "Runner" and 0.82
			or profile == "Crawler" and 0.28
			or (profile == "Heavy" or profile == "Boss") and 0.34
			or profile == "Exploder" and 0.58
			or 0.53
		local phase = now * frequency + phaseOffset
		local gait = moving and math.sin(phase) * amplitude or 0
		local idleWave = math.sin(now * 1.55 + phaseOffset)
		local bob = moving and math.abs(math.sin(phase * 2)) * (profile == "Heavy" and 0.045 or 0.075)
			or math.sin(now * 2.1 + phaseOffset) * (profile == "Exploder" and 0.045 or 0.025)

		local rootJoint = joints.RootJoint
		local neck = joints.Neck
		local waist = joints.Waist
		local leftHip, rightHip = joints["Left Hip"], joints["Right Hip"]
		local leftShoulder, rightShoulder = joints["Left Shoulder"], joints["Right Shoulder"]

		if state.Action == "Attack" and state.ActionUntil > now then
			local duration = math.max(0.1, state.ActionDuration or ACTION_DURATIONS.Attack)
			local progress = math.clamp((now - (state.ActionStarted or now)) / duration, 0, 1)
			local windup = math.clamp(progress / 0.38, 0, 1)
			local recovery = math.clamp((1 - progress) / 0.36, 0, 1)
			local strike = math.sin(math.clamp((progress - 0.32) / 0.42, 0, 1) * math.pi)
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.45 - 1.45 * strike + 0.55 * windup * recovery, 0, 0.18) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.2 - 0.38 * strike, 0, -0.22) end
			if rootJoint then rootJoint.Transform = CFrame.new(0, 0.04 * strike, 0) * CFrame.Angles(0.32 * strike - 0.16 * windup, 0, 0) end
			if neck then neck.Transform = CFrame.Angles(0.2 * strike, 0, 0) end
		elseif state.Action == "HitReact" and state.ActionUntil > now then
			local progress = math.clamp((now - (state.ActionStarted or now)) / math.max(0.1, state.ActionDuration or ACTION_DURATIONS.HitReact), 0, 1)
			local recoil = math.sin(progress * math.pi) * (1 - progress * 0.25)
			if rootJoint then rootJoint.Transform = CFrame.Angles(-0.42 * recoil, 0, 0.2 * recoil) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.85 * recoil, 0, -0.4 * recoil) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.85 * recoil, 0, 0.4 * recoil) end
			if neck then neck.Transform = CFrame.Angles(-0.3 * recoil, 0, -0.16 * recoil) end
		elseif state.Action == "Spawn" and state.ActionUntil > now then
			local progress = math.clamp((now - (state.ActionStarted or now)) / math.max(0.1, state.ActionDuration or ACTION_DURATIONS.Spawn), 0, 1)
			local rise = 1 - progress
			local lift = math.sin(progress * math.pi * 0.5)
			if rootJoint then rootJoint.Transform = CFrame.new(0, -0.2 * rise, 0) * CFrame.Angles(0.2 * rise, 0, 0) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.62 * rise + 0.08 * lift, 0, -0.24 * rise) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.62 * rise + 0.08 * lift, 0, 0.24 * rise) end
			if neck then neck.Transform = CFrame.Angles(-0.2 * rise, 0, 0) end
		elseif state.Action == "Special" and state.ActionUntil > now then
			local progress = math.clamp((now - (state.ActionStarted or now)) / math.max(0.1, state.ActionDuration or ACTION_DURATIONS.Special), 0, 1)
			local pulse = math.sin(progress * math.pi)
			if rootJoint then rootJoint.Transform = CFrame.new(0, 0.12 * pulse, 0) * CFrame.Angles(-0.3 * pulse, 0, 0) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-1.25 * pulse, 0, -0.55 * pulse) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-1.25 * pulse, 0, 0.55 * pulse) end
			if neck then neck.Transform = CFrame.Angles(0.2 * pulse, 0, 0) end
		else
			local lean = profile == "Crawler" and -0.48
				or profile == "Runner" and -0.18
				or (profile == "Heavy" or profile == "Boss") and -0.1
				or profile == "Exploder" and 0.015
				or 0.07
			local roll = profile == "Runner" and math.sin(phase) * 0.045
				or profile == "Exploder" and idleWave * 0.045
				or math.sin(now * 0.8 + phaseOffset) * 0.018
			if rootJoint then
				rootJoint.Transform = CFrame.new(0, bob, 0) * CFrame.Angles(lean, 0, roll)
			end

			if profile == "Crawler" then
				if leftHip then leftHip.Transform = CFrame.Angles(gait * 0.42, 0, -0.12) end
				if rightHip then rightHip.Transform = CFrame.Angles(-gait * 0.42, 0, 0.12) end
				if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.55 + gait * 0.38, 0, -0.5) end
				if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.68 - gait * 0.38, 0, 0.48) end
			elseif profile == "Runner" then
				if leftHip then leftHip.Transform = CFrame.Angles(gait, 0, 0) end
				if rightHip then rightHip.Transform = CFrame.Angles(-gait, 0, 0) end
				if leftShoulder then leftShoulder.Transform = CFrame.Angles(-gait * 0.9 - 0.12, 0, -0.12) end
				if rightShoulder then rightShoulder.Transform = CFrame.Angles(gait * 0.9 - 0.12, 0, 0.12) end
			elseif profile == "Heavy" or profile == "Boss" then
				local heavySwing = gait * 0.68
				if leftHip then leftHip.Transform = CFrame.Angles(heavySwing, 0, 0) end
				if rightHip then rightHip.Transform = CFrame.Angles(-heavySwing, 0, 0) end
				if leftShoulder then leftShoulder.Transform = CFrame.Angles(-heavySwing * 0.55 - 0.16, 0, -0.15) end
				if rightShoulder then rightShoulder.Transform = CFrame.Angles(heavySwing * 0.55 - 0.16, 0, 0.15) end
			elseif profile == "Exploder" then
				if leftHip then leftHip.Transform = CFrame.Angles(gait * 0.75, 0, 0) end
				if rightHip then rightHip.Transform = CFrame.Angles(-gait * 0.75, 0, 0) end
				local lift = moving and -0.34 or -0.2 - math.max(0, idleWave) * 0.06
				if leftShoulder then leftShoulder.Transform = CFrame.Angles(lift, 0, -0.16) end
				if rightShoulder then rightShoulder.Transform = CFrame.Angles(lift, 0, 0.16) end
			else
				if leftHip then leftHip.Transform = CFrame.Angles(gait, 0, 0) end
				if rightHip then rightHip.Transform = CFrame.Angles(-gait, 0, 0) end
				if leftShoulder then leftShoulder.Transform = CFrame.Angles(-gait * 0.72 - 0.12, 0, -0.08 + idleWave * 0.025) end
				if rightShoulder then rightShoulder.Transform = CFrame.Angles(gait * 0.72 - 0.05, 0, 0.08) end
			end

			if neck then
				local nod = moving and math.sin(phase * 2) * 0.045 or math.sin(now * 1.2 + phaseOffset) * 0.075
				local look = math.sin(now * 0.72 + phaseOffset) * (profile == "Crawler" and 0.12 or 0.075)
				neck.Transform = CFrame.Angles(nod, look, idleWave * 0.025)
			end
			if waist then
				waist.Transform = CFrame.Angles(0, math.sin(phase) * (moving and 0.035 or 0.015), roll * 0.35)
			end
		end
	end
end)

task.spawn(watchTown)
