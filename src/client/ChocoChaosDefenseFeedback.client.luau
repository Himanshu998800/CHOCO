local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("ChocoChaosRemotes"):WaitForChild("DefenseActionResult")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosDefenseFeedback", false, 40
gui.Parent = player:WaitForChild("PlayerGui")

local toast = Instance.new("Frame")
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 116)
toast.Size = UDim2.new(0.82, 0, 0, 42)
toast.BackgroundColor3 = Color3.fromRGB(42, 31, 31)
toast.BackgroundTransparency = 1
toast.Visible = false
toast.Parent = gui
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(440, 42)
constraint.MinSize = Vector2.new(220, 42)
constraint.Parent = toast
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = toast
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(215, 165, 94)
stroke.Transparency = 1
stroke.Parent = toast
local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Size = UDim2.new(1, -18, 1, 0)
label.Position = UDim2.fromOffset(9, 0)
label.Font = Enum.Font.GothamBold
label.TextSize = 13
label.TextColor3 = Color3.fromRGB(255, 231, 192)
label.TextWrapped = true
label.Parent = toast

local sequence = 0
remote.OnClientEvent:Connect(function(success, message)
	sequence += 1
	local current = sequence
	toast.Visible = true
	toast.BackgroundColor3 = success and Color3.fromRGB(42, 65, 48) or Color3.fromRGB(76, 39, 38)
	label.Text = tostring(message or (success and "Defense action complete" or "Defense action failed"))
	toast.BackgroundTransparency = 0.12
	stroke.Transparency = 0.2
	task.delay(2.6, function()
		if current ~= sequence then return end
		local fade = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(toast, fade, {BackgroundTransparency = 1}):Play()
		TweenService:Create(stroke, fade, {Transparency = 1}):Play()
		task.delay(0.3, function()
			if current == sequence then toast.Visible = false end
		end)
	end)
end)
