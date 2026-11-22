local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end
local remote = ReplicatedStorage:WaitForChild("ChocoChaosRemotes"):WaitForChild("LootResult")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosLootNotifications", false, 50
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 20), UDim2.fromOffset(430, 44)
label.BackgroundColor3, label.BackgroundTransparency = Color3.fromRGB(53, 31, 29), 0.05
label.TextColor3, label.Font, label.TextSize = Color3.fromRGB(255, 231, 192), Enum.Font.GothamBold, 15
label.Visible, label.Parent = false, gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = label
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(231, 183, 105); stroke.Parent = label
local token = 0
remote.OnClientEvent:Connect(function(success, message)
	token += 1
	local current = token
	label.Text = tostring(message or (success and "Loot collected" or "Unable to loot"))
	label.TextColor3 = success and Color3.fromRGB(255, 231, 192) or Color3.fromRGB(255, 180, 160)
	label.Visible = true
	task.delay(3, function() if token == current then label.Visible = false end end)
end)