local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Lobby")) then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local stateRemote = remotes:WaitForChild("QueueStateChanged")
local chooseDifficulty = remotes:WaitForChild("ChooseQueueDifficulty")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosQueuePanel", false, 35
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -22), UDim2.fromOffset(410, 150)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 14); corner.Parent = panel
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(231, 183, 105); stroke.Thickness = 2; stroke.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 30)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 19
title.Text = "MATCH QUEUE"
title.Parent = panel
local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(14, 40), UDim2.new(1, -28, 0, 30)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 235, 198), Enum.Font.Gotham, 14
status.Text = "Waiting for queue..."
status.Parent = panel
local buttons = Instance.new("Frame")
buttons.Position, buttons.Size, buttons.BackgroundTransparency = UDim2.fromOffset(12, 82), UDim2.new(1, -24, 0, 48), 1
buttons.Parent = panel
local layout = Instance.new("UIListLayout"); layout.FillDirection = Enum.FillDirection.Horizontal; layout.Padding = UDim.new(0, 7); layout.Parent = buttons
local currentHost = false
for _, difficulty in ipairs({"Easy", "Medium", "Hard", "Insane"}) do
	local button = Instance.new("TextButton")
	button.Size, button.BackgroundColor3 = UDim2.new(0.25, -6, 1, 0), Color3.fromRGB(91, 52, 40)
	button.Text, button.TextColor3, button.Font, button.TextSize = difficulty, Color3.fromRGB(255, 231, 192), Enum.Font.GothamBold, 13
	button.Parent = buttons
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = button
	button.Activated:Connect(function()
		if not currentHost then return end
		local ok, accepted, message = pcall(function() return chooseDifficulty:InvokeServer(difficulty) end)
		if not ok or not accepted then status.Text = message or "Could not set difficulty" end
	end)
end

stateRemote.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	panel.Visible = true
	title.Text = string.format("%s MODE  •  %d/%d", string.upper(data.Mode or ("QUEUE " .. tostring(data.Index or 0))), data.Count or 0, data.Capacity or 4)
	currentHost = data.HostUserId == player.UserId
	local timer = data.Countdown and (" • " .. data.Countdown .. "s") or ""
	status.Text = (data.Error or (currentHost and "YOU ARE HOST • CHOOSE DIFFICULTY" or ("HOST: " .. (data.HostName or "Waiting"))))
		.. (data.Difficulty and (" • " .. data.Difficulty) or "") .. timer
	for _, button in ipairs(buttons:GetChildren()) do
		if button:IsA("TextButton") then button.Active = currentHost; button.AutoButtonColor = currentHost; button.TextTransparency = currentHost and 0 or 0.45 end
	end
end)

player:GetAttributeChangedSignal("ChocoChaosLobbyQueue"):Connect(function()
	if player:GetAttribute("ChocoChaosLobbyQueue") == nil then panel.Visible = false end
end)