local RunService = game:GetService("RunService")

-- This presentation script is mapped into both Places. The lobby intentionally
-- has no Town model, so exit cleanly there instead of waiting forever.
local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = worldRoot and worldRoot:FindFirstChild("Town")
local homes = town and town:FindFirstChild("NPC Homes - loot locations")
if not homes then return end

local states = {}

local function isResident(model)
	return model:IsA("Model") and (model.Name == "NPC Resident Display" or string.sub(model.Name, 1, 16) == "Resident Display")
end

local function normalize(name)
	return string.lower(string.gsub(name, "[%s_]", ""))
end

local function attach(model)
	if not isResident(model) or states[model] then return end
	local joints = {}
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("Motor6D") then
			local key = normalize(item.Name)
			if key == "leftshoulder" then joints.LeftArm = item
			elseif key == "rightshoulder" then joints.RightArm = item
			elseif key == "lefthip" then joints.LeftLeg = item
			elseif key == "righthip" then joints.RightLeg = item
			elseif key == "neck" then joints.Neck = item end
		end
	end
	local state = {Joints = joints}
	states[model] = state
	model.Destroying:Connect(function() states[model] = nil end)
end

for _, item in ipairs(homes:GetDescendants()) do
	if item:IsA("Model") then attach(item) end
end
homes.DescendantAdded:Connect(function(item)
	if item:IsA("Model") then attach(item) end
end)

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for model, state in pairs(states) do
		if model.Parent then
			local joints = state.Joints
			local swing = model:GetAttribute("ChocoCitizenWalking") == true and math.sin(now * 8) * 0.52 or 0
			if joints.RightArm then joints.RightArm.Transform = CFrame.Angles(swing * 0.8, 0, 0.08) end
			if joints.LeftArm then joints.LeftArm.Transform = CFrame.Angles(-swing * 0.8, 0, -0.08) end
			if joints.RightLeg then joints.RightLeg.Transform = CFrame.Angles(-swing, 0, 0) end
			if joints.LeftLeg then joints.LeftLeg.Transform = CFrame.Angles(swing, 0, 0) end
			if joints.Neck then joints.Neck.Transform = CFrame.Angles(0, math.sin(now * 2) * 0.025, 0) end
		end
	end
end)
