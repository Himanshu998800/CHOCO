local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Lobby")) then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getStatus = remotes:WaitForChild("GetDailySpinStatus")
local spin = remotes:WaitForChild("SpinDailyReward")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosDailySpin", false, 27
gui.Parent = player:WaitForChild("PlayerGui")
local open = Instance.new("TextButton")
open.AnchorPoint, open.Position, open.Size = Vector2.new(0, 1), UDim2.new(0, 654, 1, -20), UDim2.fromOffset(130, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "DAILY SPIN", 13, Enum.Font.GothamBold
open.Parent = gui
local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 10); oc.Parent = open
local os = Instance.new("UIStroke"); os.Color = Color3.fromRGB(231, 183, 105); os.Parent = open
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(360, 220)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(231, 183, 105); ps.Thickness = 2; ps.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 30)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 19
title.Text, title.Parent = "DAILY SPIN", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -42, 0, 8), UDim2.fromOffset(30, 28)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "X", Enum.Font.GothamBold
close.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close
local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(18, 52), UDim2.new(1, -36, 0, 56)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 15
status.TextWrapped, status.Parent = true, panel
local button = Instance.new("TextButton")
button.Position, button.Size = UDim2.fromOffset(42, 132), UDim2.new(1, -84, 0, 46)
button.BackgroundColor3, button.TextColor3, button.Text = Color3.fromRGB(116, 68, 44), Color3.fromRGB(255, 231, 192), "SPIN"
button.Font, button.TextSize, button.Parent = Enum.Font.GothamBold, 17, panel
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 9); bc.Parent = button

local function refresh()
	local ok, state, message = pcall(function() return getStatus:InvokeServer() end)
	if not ok or type(state) ~= "table" then
		status.Text = message or "Daily Spin unavailable"
		button.Active, button.TextTransparency = false, 0.5
		return
	end
	if not state.RewardsConfigured then
		status.Text = "Daily rewards are being configured."
		button.Active, button.TextTransparency = false, 0.5
	elseif state.Ready then
		status.Text = "Your daily spin is ready. Visit the pavilion."
		button.Active, button.TextTransparency = true, 0
	else
		status.Text = "Next spin available in " .. tostring(state.RemainingSeconds) .. " seconds."
		button.Active, button.TextTransparency = false, 0.5
	end
end
button.Activated:Connect(function()
	button.Active = false
	local ok, accepted, message = pcall(function() return spin:InvokeServer() end)
	status.Text = ok and (message or (accepted and "Reward claimed" or "Spin failed")) or "Spin request failed"
	refresh()
end)
open.Activated:Connect(function() panel.Visible = not panel.Visible; if panel.Visible then refresh() end end)
close.Activated:Connect(function() panel.Visible = false end)