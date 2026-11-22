local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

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

local function playAction(state, name)
	local track = state.Tracks[name]
	stopLocomotion(state)
	state.Action = name
	state.ActionToken = (state.ActionToken or 0) + 1
	local actionToken = state.ActionToken
	state.ActionUntil = os.clock() + math.max(track and track.Length or 0, name == "Spawn" and 0.65 or 0.42)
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
	local state = {Tracks = {}, Connections = {}, Motors = motors, LastSpeed = 0, ActionUntil = 0, Destroyed = false, Dead = false, PhaseOffset = math.random() * math.pi * 2}
	activeTracks[model] = state
	local initialRoot = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if initialRoot then makeSpawnPulse(initialRoot.Position, model:GetAttribute("ChocoSpawnEffect") == "CocoaBurst" or model:GetAttribute("ChocoSpawnEffect") == "Portal") end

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
		if action == "Spawn" or action == "Attack" or action == "HitReact" or action == "Special" then playAction(state, action) end
	end)
	state.Connections.Died = humanoid.Died:Connect(function()
		state.Dead = true
		state.ActionUntil = 0
		stopLocomotion(state)
		local death = state.Tracks.Death
		if death then death:Play(Config.Playback.FadeTime) end
		local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
		if root and profileName == "Exploder" then makeSpawnPulse(root.Position, true) end
	end)
	local initialAction = model:GetAttribute("ChocoAction")
	if initialAction == "Spawn" or initialAction == "Attack" or initialAction == "HitReact" or initialAction == "Special" then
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
	if state.Tracks.Spawn then playAction(state, "Spawn") else playMovement(state) end
end

local function watchFolder(folder)
	for _, child in ipairs(folder:GetChildren()) do task.spawn(attachZombie, child) end
	folder.ChildAdded:Connect(function(child) task.defer(attachZombie, child) end)
end

local function watchTown()
	local world = workspace:WaitForChild("ChocoChaos_Phase1")
	local town = world:WaitForChild("Town")
	local folder = town:WaitForChild("Active Zombies")
	watchFolder(folder)
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for model, state in pairs(activeTracks) do
		if state.Destroyed or state.Dead or not model.Parent then continue end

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

		local joints = state.Motors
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
			local progress = 1 - math.clamp((state.ActionUntil - now) / 0.42, 0, 1)
			local strike = math.sin(progress * math.pi)
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-1.7 * strike, 0, 0.15) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.32 * strike, 0, -0.18) end
			if rootJoint then rootJoint.Transform = CFrame.Angles(0.25 * strike, 0, 0) end
			if neck then neck.Transform = CFrame.Angles(0.18 * strike, 0, 0) end
		elseif state.Action == "HitReact" and state.ActionUntil > now then
			local progress = math.clamp((state.ActionUntil - now) / 0.42, 0, 1)
			if rootJoint then rootJoint.Transform = CFrame.Angles(-0.35 * progress, 0, 0.12 * progress) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.7 * progress, 0, -0.35) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.7 * progress, 0, 0.35) end
			if neck then neck.Transform = CFrame.Angles(-0.22 * progress, 0, -0.12 * progress) end
		elseif state.Action == "Spawn" and state.ActionUntil > now then
			local progress = math.clamp((state.ActionUntil - now) / 0.65, 0, 1)
			if rootJoint then rootJoint.Transform = CFrame.new(0, -0.18 * progress, 0) * CFrame.Angles(0.2 * progress, 0, 0) end
			if leftShoulder then leftShoulder.Transform = CFrame.Angles(-0.55 * progress, 0, -0.2) end
			if rightShoulder then rightShoulder.Transform = CFrame.Angles(-0.55 * progress, 0, 0.2) end
			if neck then neck.Transform = CFrame.Angles(-0.18 * progress, 0, 0) end
		elseif state.Action == "Special" and state.ActionUntil > now then
			local progress = 1 - math.clamp((state.ActionUntil - now) / 0.42, 0, 1)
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
