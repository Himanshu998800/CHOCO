local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

-- This LocalScript is mapped into both Places. Customer rigs exist only
-- in the Match Place; the Town-free Lobby should not yield on this hierarchy.
local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = worldRoot and worldRoot:FindFirstChild("Town")
local customerFolder = town and town:FindFirstChild("Active Customers")
if not customerFolder then return end

local active = {}

local function validId(value)
	return type(value) == "string" and value ~= "" and string.match(value, "^%d+$") ~= nil
end

local function normalized(name)
	return string.lower(string.gsub(name, "[%s_]", ""))
end

local function attach(model)
	if not model:IsA("Model") or active[model] then return end
	active[model] = {Ready = false}
	task.spawn(function()
		local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 4)
		if not humanoid or not model.Parent then active[model] = nil; return end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then animator = Instance.new("Animator"); animator.Parent = humanoid end
		local profile = Config.Customer or {}
		local tracks = {}
		for name, id in pairs(profile) do
			if validId(id) then
				local animation = Instance.new("Animation")
				animation.AnimationId = "rbxassetid://" .. id
				local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
				if ok and track then
					track.Priority = name == "Walk" and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action
					tracks[name] = track
				end
				animation:Destroy()
			end
		end
		local joints = {}
		for _, item in ipairs(model:GetDescendants()) do
			if item:IsA("Motor6D") then
				local key = normalized(item.Name)
				if key == "leftshoulder" then joints.LeftArm = item
				elseif key == "rightshoulder" then joints.RightArm = item
				elseif key == "lefthip" then joints.LeftLeg = item
				elseif key == "righthip" then joints.RightLeg = item
				elseif key == "neck" then joints.Neck = item
				elseif key == "waist" then joints.Waist = item
				elseif key == "rootjoint" then joints.Root = item end
			end
		end
		local state = active[model]
		if not state then return end
		state.Ready, state.Humanoid, state.Tracks, state.Joints = true, humanoid, tracks, joints
		state.Speed = 0
		state.PhaseOffset = math.random() * math.pi * 2
		state.Action = model:GetAttribute("ChocoCustomerAction") or "Idle"
		local function play(name)
			local track = tracks[name]
			for otherName, otherTrack in pairs(tracks) do
				if otherName ~= name then otherTrack:Stop(0.12) end
			end
			if not track then return false end
			if not track.IsPlaying then track:Play(0.12) end
			return true
		end
		local function setAction(action)
			state.Action = action
			if action == "Walk" then
				play("Walk")
			elseif action == "Eat" then
				play("Eat")
			elseif action == "Happy" then
				play("Happy")
			elseif action == "Browse" or action == "Idle" then
				if not play("Idle") then
					for _, track in pairs(tracks) do track:Stop(0.12) end
				end
			else
				for _, track in pairs(tracks) do track:Stop(0.12) end
			end
		end
		setAction(state.Action)
		state.ActionConnection = model:GetAttributeChangedSignal("ChocoCustomerAction"):Connect(function()
			setAction(model:GetAttribute("ChocoCustomerAction") or "Idle")
		end)
		state.RunningConnection = humanoid.Running:Connect(function(speed)
			state.Speed = speed
			if state.Action ~= "Eat" and state.Action ~= "Happy" and speed > 0.5 then setAction("Walk")
			elseif speed <= 0.5 and state.Action == "Walk" then setAction("Idle") end
		end)
		model.Destroying:Connect(function()
			local current = active[model]
			if current then
				if current.ActionConnection then current.ActionConnection:Disconnect() end
				if current.RunningConnection then current.RunningConnection:Disconnect() end
				for _, track in pairs(current.Tracks or {}) do pcall(function() track:Stop(0.1); track:Destroy() end) end
			end
			active[model] = nil
		end)
	end)
end

for _, child in ipairs(customerFolder:GetChildren()) do attach(child) end
customerFolder.ChildAdded:Connect(attach)

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for model, state in pairs(active) do
		if state.Ready and model.Parent and state.Humanoid.Health > 0 then
			local customPlaying = false
			local preferred = state.Action == "Eat" and state.Tracks.Eat
				or state.Action == "Happy" and state.Tracks.Happy
				or state.Action == "Walk" and state.Tracks.Walk
				or (state.Action == "Browse" or state.Action == "Idle") and state.Tracks.Idle
			if preferred and preferred.IsPlaying then customPlaying = true end
			if not customPlaying then
				local joints = state.Joints
				local walk = state.Speed > 0.5 and state.Action ~= "Eat" and state.Action ~= "Happy"
				local phase = now * (walk and 8.2 or 1.65) + (state.PhaseOffset or 0)
				local swing = walk and math.sin(phase) * 0.55 or 0
				local idleWave = math.sin(now * 1.1 + (state.PhaseOffset or 0))
				local rightArm, leftArm, rightLeg, leftLeg, neck = CFrame.new(), CFrame.new(), CFrame.new(), CFrame.new(), CFrame.new()
				local root = CFrame.new()
				local waist = CFrame.new()
				if walk then
					rightArm = CFrame.Angles(swing, 0, 0.08)
					leftArm = CFrame.Angles(-swing, 0, -0.08)
					rightLeg = CFrame.Angles(-swing, 0, 0)
					leftLeg = CFrame.Angles(swing, 0, 0)
				elseif state.Action == "Eat" then
					rightArm = CFrame.Angles(-1.05, 0, 0.42)
					leftArm = CFrame.Angles(-0.42, 0, -0.22)
					neck = CFrame.Angles(-0.16 + math.sin(now * 3.4 + state.PhaseOffset) * 0.045, 0, 0.12)
					root = CFrame.new(0, math.abs(math.sin(now * 3.4 + state.PhaseOffset)) * 0.025, 0)
				elseif state.Action == "Happy" then
					local cheer = math.sin(now * 5.8 + state.PhaseOffset)
					rightArm = CFrame.Angles(-1.15 - math.max(0, cheer) * 0.15, 0, 0.72)
					leftArm = CFrame.Angles(-1.15 - math.max(0, -cheer) * 0.15, 0, -0.72)
					neck = CFrame.Angles(math.sin(now * 4 + state.PhaseOffset) * 0.08, 0, 0)
					root = CFrame.new(0, math.abs(cheer) * 0.11, 0)
				elseif state.Action == "Browse" then
					rightArm = CFrame.Angles(-0.25, 0, 0.22)
					neck = CFrame.Angles(-0.08 + idleWave * 0.035, math.sin(now * 0.7 + state.PhaseOffset) * 0.14, 0.08)
					waist = CFrame.Angles(0, idleWave * 0.035, 0)
				else
					neck = CFrame.Angles(idleWave * 0.035, math.sin(now * 0.8 + state.PhaseOffset) * 0.12, 0)
					root = CFrame.new(0, idleWave * 0.018, 0) * CFrame.Angles(0, 0, idleWave * 0.018)
				end
				if joints.Root then joints.Root.Transform = root end
				if joints.Waist then joints.Waist.Transform = waist end
				if joints.RightArm then joints.RightArm.Transform = rightArm end
				if joints.LeftArm then joints.LeftArm.Transform = leftArm end
				if joints.RightLeg then joints.RightLeg.Transform = rightLeg end
				if joints.LeftLeg then joints.LeftLeg.Transform = leftLeg end
				if joints.Neck then joints.Neck.Transform = neck end
			end
		end
	end
end)
