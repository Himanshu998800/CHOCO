local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local useRemote = remotes:WaitForChild("UseConsumable")

local items = {
	{Id = "Bandage", Name = "Bandage", Icon = "＋", Key = "1"},
	{Id = "FirstAidKit", Name = "First Aid", Icon = "✚", Key = "2"},
	{Id = "RevivalKit", Name = "Revive", Icon = "↻", Key = "3"},
	{Id = "HealingPotion", Name = "Heal Potion", Icon = "♥", Key = "4"},
	{Id = "SpeedBoostPotion", Name = "Speed", Icon = "»", Key = "5"},
	{Id = "JumpBoostPotion", Name = "Jump", Icon = "↑", Key = "6"},
	{Id = "DamageBoostPotion", Name = "Damage", Icon = "✦", Key = "7"},
}
local colors = {
	Background = Color3.fromRGB(34, 25, 27),
	Panel = Color3.fromRGB(54, 38, 39),
	Accent = Color3.fromRGB(218, 164, 95),
	Text = Color3.fromRGB(255, 235, 204),
	Muted = Color3.fromRGB(183, 160, 146),
	Empty = Color3.fromRGB(77, 65, 66),
}

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosConsumableHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 25
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "ConsumableHotbar"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -18)
panel.Size = UDim2.new(0.92, 0, 0, 94)
panel.BackgroundColor3 = colors.Background
panel.BackgroundTransparency = 0.08
panel.Visible = false
panel.Parent = gui
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = colors.Accent
panelStroke.Transparency = 0.45
panelStroke.Thickness = 1.4
panelStroke.Parent = panel

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(650, 94)
sizeConstraint.MinSize = Vector2.new(280, 94)
sizeConstraint.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(12, 4)
title.Size = UDim2.new(0, 130, 0, 18)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = colors.Muted
title.Text = "MATCH SUPPLIES  •  1–7"
title.Parent = panel

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.AnchorPoint = Vector2.new(1, 0)
status.Position = UDim2.new(1, -12, 0, 4)
status.Size = UDim2.new(0, 250, 0, 18)
status.Font = Enum.Font.GothamMedium
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Right
status.TextColor3 = colors.Text
status.Text = ""
status.Parent = panel

local healthPanel = Instance.new("Frame")
healthPanel.Name = "HealthMeter"
healthPanel.AnchorPoint = Vector2.new(0.5, 1)
healthPanel.Position = UDim2.new(0.5, 0, 1, -116)
healthPanel.Size = UDim2.fromOffset(240, 24)
healthPanel.BackgroundColor3 = colors.Background
healthPanel.Visible = false
healthPanel.Parent = gui
local healthCorner = Instance.new("UICorner"); healthCorner.CornerRadius = UDim.new(0, 8); healthCorner.Parent = healthPanel
local healthTrack = Instance.new("Frame")
healthTrack.Position = UDim2.fromOffset(5, 5)
healthTrack.Size = UDim2.new(1, -10, 1, -10)
healthTrack.BackgroundColor3 = colors.Empty
healthTrack.BorderSizePixel = 0
healthTrack.Parent = healthPanel
local trackCorner = Instance.new("UICorner"); trackCorner.CornerRadius = UDim.new(0, 6); trackCorner.Parent = healthTrack
local healthFill = Instance.new("Frame")
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = Color3.fromRGB(104, 183, 125)
healthFill.BorderSizePixel = 0
healthFill.Parent = healthTrack
local fillCorner = Instance.new("UICorner"); fillCorner.CornerRadius = UDim.new(0, 6); fillCorner.Parent = healthFill
local healthText = Instance.new("TextLabel")
healthText.BackgroundTransparency = 1
healthText.Size = UDim2.fromScale(1, 1)
healthText.Font = Enum.Font.GothamBold
healthText.TextSize = 10
healthText.TextColor3 = colors.Text
healthText.ZIndex = 2
healthText.Parent = healthTrack

local slots = {}
for index, item in ipairs(items) do
	local button = Instance.new("TextButton")
	button.Name = item.Id
	button.LayoutOrder = index
	button.Size = UDim2.new(1 / 7, -6, 0, 62)
	button.Position = UDim2.new((index - 1) / 7, 0, 0, 26)
	button.BackgroundColor3 = colors.Panel
	button.AutoButtonColor = true
	button.Text = ""
	button.Parent = panel
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 9)
	corner.Parent = button
	local key = Instance.new("TextLabel")
	key.BackgroundTransparency = 1
	key.Position = UDim2.fromOffset(6, 3)
	key.Size = UDim2.fromOffset(14, 12)
	key.Font = Enum.Font.GothamBold
	key.TextSize = 10
	key.TextColor3 = colors.Muted
	key.Text = item.Key
	key.Parent = button
	local icon = Instance.new("TextLabel")
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.new(0, 0, 0, 9)
	icon.Size = UDim2.new(1, 0, 0, 25)
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 22
	icon.TextColor3 = colors.Accent
	icon.Text = item.Icon
	icon.Parent = button
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Position = UDim2.new(0, 2, 0, 34)
	name.Size = UDim2.new(1, -4, 0, 13)
	name.Font = Enum.Font.GothamMedium
	name.TextSize = 9
	name.TextColor3 = colors.Text
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Text = item.Name
	name.Parent = button
	local count = Instance.new("TextLabel")
	count.Name = "Count"
	count.AnchorPoint = Vector2.new(1, 0)
	count.Position = UDim2.new(1, -5, 0, 3)
	count.Size = UDim2.fromOffset(22, 15)
	count.BackgroundColor3 = colors.Accent
	count.TextColor3 = colors.Background
	count.Font = Enum.Font.GothamBold
	count.TextSize = 10
	count.Text = "0"
	count.Parent = button
	local countCorner = Instance.new("UICorner")
	countCorner.CornerRadius = UDim.new(0, 5)
	countCorner.Parent = count
	slots[item.Id] = {Button = button, Count = count}
	button.Activated:Connect(function()
		local n = tonumber(player:GetAttribute("Consumable_" .. item.Id)) or 0
		if n <= 0 then status.Text = "No " .. item.Name .. " available"; return end
		local targetUserId
		if item.Id == "RevivalKit" then
			local nearest, nearestDistance
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and other:GetAttribute("InChocoMatch") == true then
					local otherCharacter = other.Character
					local otherHumanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")
					local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
					if root and otherHumanoid and otherHumanoid.Health <= 0 and otherRoot then
						local distance = (root.Position - otherRoot.Position).Magnitude
						if distance <= 16 and (not nearestDistance or distance < nearestDistance) then
							nearest, nearestDistance = other, distance
						end
					end
				end
			end
			targetUserId = nearest and nearest.UserId
			if not targetUserId then status.Text = "No eliminated teammate nearby"; return end
		end
		button.Active = false
		status.Text = "Using " .. item.Name .. "..."
		task.spawn(function()
			local ok, success, message = pcall(function()
				return useRemote:InvokeServer(item.Id, targetUserId)
			end)
			status.Text = ok and (message or (success and "Used" or "Could not use item")) or "Connection error"
			task.wait(1.8)
			if status.Parent then status.Text = "" end
			button.Active = true
		end)
	end)
end

local function refreshHealth()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local health = humanoid and humanoid.Health or 0
	local maximum = humanoid and humanoid.MaxHealth or 100
	local ratio = maximum > 0 and math.clamp(health / maximum, 0, 1) or 0
	healthFill.Size = UDim2.fromScale(ratio, 1)
	healthFill.BackgroundColor3 = ratio <= 0.25 and Color3.fromRGB(204, 82, 75) or ratio <= 0.55 and Color3.fromRGB(220, 167, 77) or Color3.fromRGB(104, 183, 125)
	healthText.Text = string.format("HEALTH  %d / %d", math.ceil(health), math.ceil(maximum))
end

local function refresh()
	local active = player:GetAttribute("InChocoMatch") == true
	panel.Visible, healthPanel.Visible = active, active
	refreshHealth()
	if not active then status.Text = ""; return end
	for _, item in ipairs(items) do
		local amount = math.max(0, math.floor(tonumber(player:GetAttribute("Consumable_" .. item.Id)) or 0))
		local slot = slots[item.Id]
		slot.Count.Text = tostring(amount)
		slot.Button.BackgroundColor3 = amount > 0 and colors.Panel or colors.Empty
		slot.Button.TextTransparency = amount > 0 and 0 or 0.35
		slot.Button.AutoButtonColor = amount > 0
	end
end

for _, item in ipairs(items) do
	player:GetAttributeChangedSignal("Consumable_" .. item.Id):Connect(refresh)
end
player:GetAttributeChangedSignal("InChocoMatch"):Connect(refresh)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not panel.Visible then return end
	if input.KeyCode.Value >= Enum.KeyCode.One.Value and input.KeyCode.Value <= Enum.KeyCode.Seven.Value then
		local index = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		local item = items[index]
		if item and slots[item.Id] then slots[item.Id].Button:Activate() end
	end
end)

local function bindHealth()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	humanoid.HealthChanged:Connect(function() refreshHealth() end)
end
player.CharacterAdded:Connect(function() task.wait(0.25); bindHealth(); refresh() end)
if player.Character then bindHealth() end
refresh()
