local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

local localPlayer = Players.LocalPlayer
local activeTracks = {}
local warnedProfiles = {}

local function validAnimationId(value)
	return type(value) == "string" and value ~= "" and string.match(value, "^%d+$") ~= nil
end

local function stopTrack(state, name)
	local track = state.Tracks[name]
	if track and track.IsPlaying then track:Stop(Config.Playback.FadeTime) end
end

local function playTrack(state, name)
	local track = state.Tracks[name]
	if not track then return end
	for otherName, otherTrack in pairs(state.Tracks) do
		if otherName ~= name and otherTrack.IsPlaying and (name == "Idle" or name == "Walk" or name == "Run") then
			otherTrack:Stop(Config.Playback.FadeTime)
		end
	end
	if not track.IsPlaying then track:Play(Config.Playback.FadeTime) end
end

local function attachZombie(model)
	if activeTracks[model] or not model:IsA("Model") then return end
	local folder = model.Parent
	if not folder or folder.Name ~= "Active Zombies" then return end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local profileName = model:GetAttribute("ChocoAnimationProfile") or "Walker"
	local profile = Config.Profiles[profileName] or Config.Profiles.Walker
	local state = {Tracks = {}, Connections = {}}
	activeTracks[model] = state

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
		if speed < Config.Playback.MovementThreshold then
			playTrack(state, "Idle")
		elseif speed >= Config.Playback.RunSpeedThreshold then
			if state.Tracks.Run then playTrack(state, "Run") else playTrack(state, "Walk") end
		else
			playTrack(state, "Walk")
		end
	end)
	state.Connections.Died = humanoid.Died:Connect(function()
		stopTrack(state, "Idle"); stopTrack(state, "Walk"); stopTrack(state, "Run")
		playTrack(state, "Death")
	end)
	state.Connections.Destroying = model.Destroying:Connect(function()
		for _, connection in pairs(state.Connections) do connection:Disconnect() end
		for _, track in pairs(state.Tracks) do pcall(function() track:Stop(0); track:Destroy() end) end
		activeTracks[model] = nil
	end)
	playTrack(state, "Idle")
end

local function watchFolder(folder)
	for _, child in ipairs(folder:GetChildren()) do attachZombie(child) end
	folder.ChildAdded:Connect(function(child)
		task.defer(attachZombie, child)
	end)
end

local function watchTown()
	local world = workspace:WaitForChild("ChocoChaos_Phase1")
	local town = world:WaitForChild("Town")
	local folder = town:WaitForChild("Active Zombies")
	watchFolder(folder)
end

task.spawn(watchTown)
