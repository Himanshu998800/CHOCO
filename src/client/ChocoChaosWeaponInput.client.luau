local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end
local remote = ReplicatedStorage:WaitForChild("ChocoChaosRemotes"):WaitForChild("FireWeapon")
local connected = {}

local function hook(instance)
	if not instance:IsA("Tool") or connected[instance] then return end
	connected[instance] = true
	instance.Activated:Connect(function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local camera = workspace.CurrentCamera
		if not humanoid or humanoid.Health <= 0 or not camera then return end
		remote:FireServer(instance.Name, camera.CFrame.LookVector)
	end)
	instance.Destroying:Connect(function() connected[instance] = nil end)
end

local function watch(container)
	for _, child in ipairs(container:GetChildren()) do hook(child) end
	container.ChildAdded:Connect(hook)
end
local backpack = player:WaitForChild("Backpack")
watch(backpack)
player.CharacterAdded:Connect(function(character)
	watch(character)
end)
if player.Character then watch(player.Character) end