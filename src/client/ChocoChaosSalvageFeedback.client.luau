local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local resultRemote = remotes:WaitForChild("SalvageResult")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosSalvageFeedback", false, 25
gui.Parent = player:WaitForChild("PlayerGui")

local toast = Instance.new("TextLabel")
toast.Name = "SalvageToast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 82)
toast.Size = UDim2.fromOffset(420, 42)
toast.BackgroundColor3 = Color3.fromRGB(42, 29, 27)
toast.BackgroundTransparency = 0.08
toast.TextColor3 = Color3.fromRGB(255, 230, 190)
toast.Font = Enum.Font.GothamBold
toast.TextSize = 14
toast.TextWrapped = true
toast.Visible = false
toast.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = toast
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(205, 158, 94)
stroke.Thickness = 1.4
stroke.Parent = toast

local sequence = 0
resultRemote.OnClientEvent:Connect(function(success, message)
	sequence += 1
	local current = sequence
	toast.Text = tostring(message or (success and "Salvaged" or "Could not salvage"))
	toast.TextColor3 = success and Color3.fromRGB(190, 244, 190) or Color3.fromRGB(255, 172, 156)
	toast.Visible = true
	task.delay(2.8, function()
		if current == sequence then toast.Visible = false end
	end)
end)
