local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local useRemote = remotes:WaitForChild("UseConsumable")

local ITEMS = {
	{Id = "Bandage", Name = "Bandage", Icon = "＋", Key = "1"},
	{Id = "FirstAidKit", Name = "First Aid", Icon = "✚", Key = "2"},
	{Id = "RevivalKit", Name = "Revival", Icon = "↻", Key = "3"},
	{Id = "HealingPotion", Name = "Heal Potion", Icon = "♥", Key = "4"},
	{Id = "SpeedBoostPotion", Name = "Speed", Icon = "»", Key = "5"},
	{Id = "JumpBoostPotion", Name = "Jump", Icon = "↑", Key = "6"},
	{Id = "DamageBoostPotion", Name = "Damage", Icon = "✦", Key = "7"},
}

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosSurvivalHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 18
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
end
local function stroke(parent, color, thickness)
	local item = Instance.new("UIStroke")
	item.Color, item.Thickness = color, thickness
	item.Parent = parent
end

local status = Instance.new("Frame")
status.Name = "MatchStatus"
status.Position = UDim2.fromOffset(18, 18)
status.Size = UDim2.fromOffset(248, 104)
status.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
status.BackgroundTransparency = 0.08
status.Parent = gui
corner(status, 12)
stroke(status, Color3.fromRGB(195, 145, 88), 1.5)
local statusStroke = status:FindFirstChildOfClass("UIStroke")
local statusScale = Instance.new("UIScale")
statusScale.Scale = 1
statusScale.Parent = status

local dayText = Instance.new("TextLabel")
dayText.BackgroundTransparency = 1
dayText.Position = UDim2.fromOffset(12, 7)
dayText.Size = UDim2.new(1, -24, 0, 25)
dayText.Font = Enum.Font.GothamBold
dayText.TextSize = 17
dayText.TextXAlignment = Enum.TextXAlignment.Left
dayText.TextColor3 = Color3.fromRGB(255, 225, 184)
dayText.Text = "DAY 1  •  DAY"
dayText.Parent = status

local cashText = Instance.new("TextLabel")
cashText.BackgroundTransparency = 1
cashText.Position = UDim2.fromOffset(12, 34)
cashText.Size = UDim2.new(1, -24, 0, 20)
cashText.Font = Enum.Font.GothamMedium
cashText.TextSize = 13
cashText.TextXAlignment = Enum.TextXAlignment.Left
cashText.TextColor3 = Color3.fromRGB(232, 205, 165)
cashText.Parent = status

local boostPanel = Instance.new("Frame")
boostPanel.Name = "ActiveBoosts"
boostPanel.Position = UDim2.fromOffset(18, 130)
boostPanel.Size = UDim2.fromOffset(248, 34)
boostPanel.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
boostPanel.BackgroundTransparency = 0.08
boostPanel.Visible = false
boostPanel.Parent = gui
corner(boostPanel, 9)
stroke(boostPanel, Color3.fromRGB(122, 177, 220), 1)
local boostText = Instance.new("TextLabel")
boostText.BackgroundTransparency = 1
boostText.Position = UDim2.fromOffset(8, 0)
boostText.Size = UDim2.new(1, -16, 1, 0)
boostText.Font = Enum.Font.GothamBold
boostText.TextSize = 11
boostText.TextXAlignment = Enum.TextXAlignment.Left
boostText.TextColor3 = Color3.fromRGB(192, 226, 255)
boostText.Parent = boostPanel

local function updateBoosts()
	local active = {}
	if player:GetAttribute("ChocoSpeedBoostActive") == true then table.insert(active, "SPEED") end
	if player:GetAttribute("ChocoJumpBoostActive") == true then table.insert(active, "JUMP") end
	if player:GetAttribute("ChocoDamageBoostActive") == true then table.insert(active, "DAMAGE") end
	boostPanel.Visible = player:GetAttribute("InChocoMatch") == true and #active > 0
	boostText.Text = "ACTIVE BOOSTS  •  " .. table.concat(active, "  /  ")
end

local healthTrack = Instance.new("Frame")
healthTrack.Position = UDim2.fromOffset(12, 65)
healthTrack.Size = UDim2.new(1, -24, 0, 22)
healthTrack.BackgroundColor3 = Color3.fromRGB(76, 49, 53)
healthTrack.BorderSizePixel = 0
healthTrack.Parent = status
corner(healthTrack, 7)
local healthFill = Instance.new("Frame")
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = Color3.fromRGB(89, 183, 116)
healthFill.BorderSizePixel = 0
healthFill.Parent = healthTrack
corner(healthFill, 7)
local healthLabel = Instance.new("TextLabel")
healthLabel.BackgroundTransparency = 1
healthLabel.Size = UDim2.fromScale(1, 1)
healthLabel.Font = Enum.Font.GothamBold
healthLabel.TextSize = 12
healthLabel.TextColor3 = Color3.new(1, 1, 1)
healthLabel.ZIndex = 2
healthLabel.Parent = healthTrack

local hotbar = Instance.new("Frame")
hotbar.Name = "ConsumableHotbar"
hotbar.AnchorPoint = Vector2.new(0.5, 1)
hotbar.Position = UDim2.new(0.5, 0, 1, -18)
hotbar.Size = UDim2.new(0.82, 0, 0, 78)
hotbar.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
hotbar.BackgroundTransparency = 0.08
hotbar.Parent = gui
corner(hotbar, 13)
stroke(hotbar, Color3.fromRGB(195, 145, 88), 1.5)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(690, 78)
sizeConstraint.MinSize = Vector2.new(310, 78)
sizeConstraint.Parent = hotbar
local grid = Instance.new("UIGridLayout")
grid.CellPadding = UDim2.fromOffset(5, 5)
grid.CellSize = UDim2.new(1/7, -7, 1, -10)
grid.FillDirectionMaxCells = 7
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = hotbar

local slots = {}
local busy = false
local toastSequence = 0
local statusToast = Instance.new("TextLabel")
statusToast.AnchorPoint = Vector2.new(0.5, 1)
statusToast.Position = UDim2.new(0.5, 0, 1, -105)
statusToast.Size = UDim2.fromOffset(360, 30)
statusToast.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
statusToast.BackgroundTransparency = 0.12
statusToast.TextColor3 = Color3.fromRGB(255, 225, 184)
statusToast.Font = Enum.Font.GothamMedium
statusToast.TextSize = 13
statusToast.Visible = false
statusToast.Parent = gui
corner(statusToast, 8)

local function toast(message)
	toastSequence += 1
	local sequence = toastSequence
	statusToast.Text = tostring(message)
	statusToast.Visible = true
	task.delay(2.4, function()
		if sequence == toastSequence then statusToast.Visible = false end
	end)
end

local function nearestEliminatedTeammate()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, bestDistance
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other:GetAttribute("InChocoMatch") == true then
			local otherCharacter = other.Character
			local humanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")
			local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health <= 0 and otherRoot then
				local distance = (root.Position - otherRoot.Position).Magnitude
				if distance <= 16 and (not bestDistance or distance < bestDistance) then best, bestDistance = other, distance end
			end
		end
	end
	return best
end

local function useItem(index)
	if busy or player:GetAttribute("InChocoMatch") ~= true then return end
	local item = ITEMS[index]
	if not item then return end
	local count = tonumber(player:GetAttribute("Consumable_" .. item.Id)) or 0
	if count <= 0 then toast("No " .. item.Name .. " in your inventory"); return end
	local targetId
	if item.Id == "RevivalKit" then
		local target = nearestEliminatedTeammate()
		if not target then toast("No eliminated teammate nearby"); return end
		targetId = target.UserId
	end
	busy = true
	local ok, success, message = pcall(function() return useRemote:InvokeServer(item.Id, targetId) end)
	if ok then toast(message or (success and "Item used" or "Could not use item")) else toast("Connection error; try again") end
	busy = false
end

for index, item in ipairs(ITEMS) do
	local button = Instance.new("TextButton")
	button.Name = item.Id
	button.LayoutOrder = index
	button.BackgroundColor3 = Color3.fromRGB(68, 44, 43)
	button.Text = ""
	button.AutoButtonColor = true
	button.Parent = hotbar
	corner(button, 9)
	local key = Instance.new("TextLabel")
	key.BackgroundTransparency = 1
	key.Position = UDim2.fromOffset(5, 2)
	key.Size = UDim2.fromOffset(16, 14)
	key.Font = Enum.Font.GothamBold
	key.TextSize = 10
	key.TextColor3 = Color3.fromRGB(216, 183, 137)
	key.Text = item.Key
	key.Parent = button
	local icon = Instance.new("TextLabel")
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.new(0, 0, 0, 7)
	icon.Size = UDim2.new(1, 0, 0, 30)
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 22
	icon.TextColor3 = Color3.fromRGB(255, 224, 180)
	icon.Text = item.Icon
	icon.Parent = button
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Position = UDim2.new(0, 2, 1, -20)
	name.Size = UDim2.new(1, -4, 0, 16)
	name.Font = Enum.Font.GothamMedium
	name.TextSize = 9
	name.TextColor3 = Color3.fromRGB(240, 220, 194)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Text = item.Name
	name.Parent = button
	local count = Instance.new("TextLabel")
	count.Name = "Count"
	count.BackgroundTransparency = 1
	count.AnchorPoint = Vector2.new(1, 0)
	count.Position = UDim2.new(1, -4, 0, 1)
	count.Size = UDim2.fromOffset(22, 16)
	count.Font = Enum.Font.GothamBold
	count.TextSize = 12
	count.TextColor3 = Color3.fromRGB(255, 242, 210)
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.Parent = button
	slots[index] = count
	button.Activated:Connect(function() useItem(index) end)
	player:GetAttributeChangedSignal("Consumable_" .. item.Id):Connect(function()
		count.Text = tostring(player:GetAttribute("Consumable_" .. item.Id) or 0)
	end)
	count.Text = tostring(player:GetAttribute("Consumable_" .. item.Id) or 0)
end

local keyCodes = {
	Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four,
	Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven,
}
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	for index, keyCode in ipairs(keyCodes) do
		if input.KeyCode == keyCode then useItem(index); return end
	end
end)

local healthConnection
local maxHealthConnection
local function watchCharacter(character)
	if healthConnection then healthConnection:Disconnect(); healthConnection = nil end
	if maxHealthConnection then maxHealthConnection:Disconnect(); maxHealthConnection = nil end
	local humanoid = character:WaitForChild("Humanoid", 8)
	if not humanoid then return end
	local previousHealth
	local function update()
		local ratio = humanoid.MaxHealth > 0 and math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1) or 0
		local fillColor = ratio <= 0.25 and Color3.fromRGB(203, 74, 75)
			or ratio <= 0.55 and Color3.fromRGB(222, 164, 83)
			or Color3.fromRGB(89, 183, 116)
		TweenService:Create(healthFill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(ratio, 1),
			BackgroundColor3 = fillColor,
		}):Play()
		healthLabel.Text = string.format("HEALTH  %d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))

		if previousHealth and humanoid.Health < previousHealth and statusStroke then
			TweenService:Create(statusScale, TweenInfo.new(0.075, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Scale = 1.035,
			}):Play()
			TweenService:Create(statusStroke, TweenInfo.new(0.08), {
				Color = Color3.fromRGB(220, 96, 96),
				Thickness = 2.1,
			}):Play()
			task.delay(0.1, function()
				if not status.Parent then return end
				TweenService:Create(statusScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Scale = 1,
				}):Play()
				if statusStroke.Parent then
					TweenService:Create(statusStroke, TweenInfo.new(0.22), {
						Color = Color3.fromRGB(195, 145, 88),
						Thickness = 1.5,
					}):Play()
				end
			end)
		end
		previousHealth = humanoid.Health
	end
	healthConnection = humanoid.HealthChanged:Connect(update)
	maxHealthConnection = humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(update)
	update()
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then task.spawn(watchCharacter, player.Character) end

local function updateStatus()
	local day = player:GetAttribute("MatchDay") or 1
	local phase = string.upper(tostring(player:GetAttribute("MatchPhase") or "DAY"))
	local cash = player:GetAttribute("MatchCash") or 0
	dayText.Text = string.format("DAY %s  •  %s", tostring(day), phase)
	cashText.Text = string.format("MATCH CASH  %s", tostring(cash))
	local active = player:GetAttribute("InChocoMatch") == true
	status.Visible = active
	hotbar.Visible = active
end
for _, name in ipairs({"InChocoMatch", "MatchDay", "MatchPhase", "MatchCash"}) do
	player:GetAttributeChangedSignal(name):Connect(updateStatus)
end
for _, name in ipairs({"ChocoSpeedBoostActive", "ChocoJumpBoostActive", "ChocoDamageBoostActive"}) do
	player:GetAttributeChangedSignal(name):Connect(updateBoosts)
end
updateStatus()
updateBoosts()
