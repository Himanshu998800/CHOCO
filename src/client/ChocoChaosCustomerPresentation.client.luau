local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.PresentationConfig)

local town = workspace:WaitForChild("ChocoChaos_Phase1"):WaitForChild("Town")
local customerFolder = town:WaitForChild("Active Customers")
local active = {}

local function validId(value)
	return type(value) == "string" and value ~= "" and string.match(value, "^%d+$") ~= nil
end

local function attach(model)
	if not model:IsA("Model") or active[model] then return end
	active[model] = true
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
		local function play(name)
			local track = tracks[name]
			if not track then return end
			for otherName, otherTrack in pairs(tracks) do
				if otherName ~= name then otherTrack:Stop(0.12) end
			end
			track:Play(0.12)
		end
		local action = model:GetAttribute("ChocoCustomerAction")
		if action == "Eat" or action == "Happy" then play(action) end
		local actionConnection = model:GetAttributeChangedSignal("ChocoCustomerAction"):Connect(function()
			local nextAction = model:GetAttribute("ChocoCustomerAction")
			if nextAction == "Eat" or nextAction == "Happy" then play(nextAction)
			elseif nextAction == "Walk" and tracks.Walk then play("Walk") end
		end)
		local runningConnection = humanoid.Running:Connect(function(speed)
			if model:GetAttribute("ChocoCustomerAction") == "Eat" or model:GetAttribute("ChocoCustomerAction") == "Happy" then return end
			if speed > 0.5 then play("Walk")
			elseif tracks.Walk then tracks.Walk:Stop(0.15) end
		end)
		model.Destroying:Connect(function()
			actionConnection:Disconnect()
			runningConnection:Disconnect()
			for _, track in pairs(tracks) do pcall(function() track:Stop(0.1); track:Destroy() end) end
			active[model] = nil
		end)
	end)
end

for _, child in ipairs(customerFolder:GetChildren()) do attach(child) end
customerFolder.ChildAdded:Connect(attach)
