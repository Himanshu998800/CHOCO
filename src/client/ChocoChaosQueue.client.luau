-- CHOCO CHAOS — responsive queue panel for Solo/Duo/Trio/Squad lobby pads.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ChocolateUI = require(script.Parent:WaitForChild("ChocoChaosChocolateUI"))

local player = Players.LocalPlayer
local worldRoot = workspace:WaitForChild("ChocoChaos_Phase1", 30)
if not (worldRoot and worldRoot:FindFirstChild("Lobby")) then return end

local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local stateRemote = remotes:WaitForChild("QueueStateChanged")
local chooseDifficulty = remotes:WaitForChild("ChooseQueueDifficulty")
local leaveQueue = remotes:WaitForChild("LeaveQueue")
local controlQueue = remotes:WaitForChild("ControlQueue")

local PALETTE = {
	Cocoa = Color3.fromRGB(53, 31, 29),
	CocoaLight = Color3.fromRGB(91, 52, 40),
	Cream = Color3.fromRGB(255, 231, 192),
	Gold = Color3.fromRGB(231, 183, 105),
	GoldLight = Color3.fromRGB(255, 205, 119),
	Mint = Color3.fromRGB(130, 220, 174),
	Coral = Color3.fromRGB(245, 128, 137),
	Sky = Color3.fromRGB(112, 192, 245),
	Purple = Color3.fromRGB(184, 145, 242),
	Lemon = Color3.fromRGB(255, 219, 118),
}

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosQueuePanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 45
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "QueuePanel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -22)
panel.Size = UDim2.fromOffset(460, 204)
panel.BackgroundColor3 = PALETTE.Cocoa
panel.Visible = false
panel.Parent = gui
ChocolateUI.DecoratePanel(panel, 16)

local headerIcon = ChocolateUI.CreateIcon(panel, "3D Chocolate Queue Emblem", UDim2.fromOffset(36, 36), "mascot")
headerIcon.Position = UDim2.fromOffset(10, 3)
headerIcon.BackgroundTransparency = 1

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Position = UDim2.fromOffset(54, 8)
title.Size = UDim2.new(1, -70, 0, 30)
title.BackgroundTransparency = 1
title.TextColor3 = PALETTE.GoldLight
title.Font = Enum.Font.GothamBlack
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "MATCH QUEUE"
title.Parent = panel

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Position = UDim2.fromOffset(16, 40)
status.Size = UDim2.new(1, -32, 0, 27)
status.BackgroundTransparency = 1
status.TextColor3 = PALETTE.Cream
status.Font = Enum.Font.GothamMedium
status.TextSize = 14
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextWrapped = true
status.Text = "Waiting for queue..."
status.Parent = panel

local playersLabel = Instance.new("TextLabel")
playersLabel.Name = "PartyMembers"
playersLabel.Position = UDim2.fromOffset(16, 67)
playersLabel.Size = UDim2.new(1, -32, 0, 24)
playersLabel.BackgroundTransparency = 1
playersLabel.TextColor3 = PALETTE.Mint
playersLabel.Font = Enum.Font.Gotham
playersLabel.TextSize = 13
playersLabel.TextXAlignment = Enum.TextXAlignment.Left
playersLabel.TextTruncate = Enum.TextTruncate.AtEnd
playersLabel.Text = "PARTY: —"
playersLabel.Parent = panel

local buttons = Instance.new("Frame")
buttons.Name = "DifficultyButtons"
buttons.Position = UDim2.fromOffset(14, 99)
buttons.Size = UDim2.new(1, -28, 0, 42)
buttons.BackgroundTransparency = 1
buttons.Parent = panel
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = buttons

local currentHost = false
local currentQueued = false
local currentStarted = false
local difficultyButtons = {}
local difficultyStrokes = {}
local optionColors = {
	Easy = Color3.fromRGB(62, 104, 79),
	Medium = Color3.fromRGB(55, 91, 125),
	Hard = Color3.fromRGB(132, 70, 73),
	Insane = Color3.fromRGB(94, 65, 127),
}
local function makeDifficultyButton(difficulty, index)
	local button = Instance.new("TextButton")
	button.Name = difficulty
	button.LayoutOrder = index
	button.Size = UDim2.new(0.25, -6, 1, 0)
	local optionColor = optionColors[difficulty] or PALETTE.CocoaLight
	button.BackgroundColor3 = optionColor
	button.Text = ""
	button.TextColor3 = PALETTE.Cream
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.Parent = buttons
	ChocolateUI.DecorateButton(button, optionColor)
	difficultyStrokes[difficulty] = button:FindFirstChildOfClass("UIStroke")

	local iconVariant = ({Easy = "bonbon", Medium = "coin", Hard = "wafer", Insane = "golem"})[difficulty] or "bonbon"
	local icon = ChocolateUI.CreateIcon(button, "3D " .. difficulty .. " Icon", UDim2.fromOffset(22, 22), iconVariant)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 0)
	icon.BackgroundTransparency = 1
	local caption = Instance.new("TextLabel")
	caption.Name = "DifficultyCaption"
	caption.Position = UDim2.new(0, 1, 0, 23)
	caption.Size = UDim2.new(1, -2, 0, 17)
	caption.BackgroundTransparency = 1
	caption.Text = string.upper(difficulty)
	caption.TextColor3 = PALETTE.Cream
	caption.Font = Enum.Font.GothamBlack
	caption.TextSize = 10
	caption.Parent = button
	button.Activated:Connect(function()
		if not currentQueued or not currentHost or currentStarted then return end
		status.Text = "SETTING " .. string.upper(difficulty) .. "..."
		local ok, accepted, message = pcall(function()
			return chooseDifficulty:InvokeServer(difficulty)
		end)
		if not ok or not accepted then
			status.Text = message or "Could not set difficulty"
		end
	end)
	difficultyButtons[difficulty] = button
end

for index, difficulty in ipairs({"Easy", "Medium", "Hard", "Insane"}) do
	makeDifficultyButton(difficulty, index)
end

local function makeActionButton(name, label, x, color)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = UDim2.fromOffset(x, 151)
	button.Size = UDim2.fromOffset(132, 38)
	button.BackgroundColor3 = color
	button.Text = label
	button.TextColor3 = PALETTE.Cocoa
	button.Font = Enum.Font.GothamBlack
	button.TextSize = 12
	button.Selectable = true
	button.Parent = panel
	ChocolateUI.DecorateButton(button, color)
	return button
end

local startButton = makeActionButton("StartQueue", "START", 14, PALETTE.Mint)
local cancelButton = makeActionButton("CancelCountdown", "CANCEL", 154, PALETTE.Lemon)
local leaveButton = makeActionButton("LeaveOrClose", "LEAVE QUEUE", 294, PALETTE.Coral)
cancelButton.Visible = false

local countdownTrack = Instance.new("Frame")
countdownTrack.Name = "CountdownTrack"
countdownTrack.Position = UDim2.fromOffset(16, 143)
countdownTrack.Size = UDim2.new(1, -32, 0, 4)
countdownTrack.BackgroundColor3 = PALETTE.CocoaLight
countdownTrack.BorderSizePixel = 0
countdownTrack.Visible = false
countdownTrack.Parent = panel
local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = countdownTrack
local countdownFill = Instance.new("Frame")
countdownFill.Name = "CountdownFill"
countdownFill.Size = UDim2.fromScale(1, 1)
countdownFill.BackgroundColor3 = PALETTE.GoldLight
countdownFill.BorderSizePixel = 0
countdownFill.Parent = countdownTrack
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = countdownFill
leaveButton.BackgroundColor3 = PALETTE.Coral
leaveButton.Text = "LEAVE QUEUE"
leaveButton.TextColor3 = PALETTE.Cocoa
leaveButton.Font = Enum.Font.GothamBlack
leaveButton.TextSize = 13
leaveButton.Selectable = true
leaveButton.Parent = panel
ChocolateUI.DecorateButton(leaveButton, PALETTE.Coral)
startButton.Activated:Connect(function()
	if currentQueued and currentHost then
		startButton.Text = "STARTING..."
		controlQueue:FireServer("Start")
	end
end)
cancelButton.Activated:Connect(function()
	if currentQueued and currentHost then
		controlQueue:FireServer("Cancel")
	end
end)
leaveButton.Activated:Connect(function()
	if currentQueued then
		leaveButton.Text = "LEAVING..."
		leaveQueue:FireServer()
	else
		panel.Visible = false
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
	end
end)

-- Explicit selection paths make the difficulty row and Leave action reliable on controllers.
local difficultyOrder = {"Easy", "Medium", "Hard", "Insane"}
for index, difficulty in ipairs(difficultyOrder) do
	local button = difficultyButtons[difficulty]
	button.NextSelectionLeft = difficultyButtons[difficultyOrder[index - 1]] or button
	button.NextSelectionRight = difficultyButtons[difficultyOrder[index + 1]] or button
	button.NextSelectionDown = leaveButton
end
leaveButton.NextSelectionUp = difficultyButtons.Insane
leaveButton.NextSelectionLeft = cancelButton
leaveButton.NextSelectionRight = leaveButton
startButton.NextSelectionRight = cancelButton
startButton.NextSelectionUp = difficultyButtons.Easy
cancelButton.NextSelectionLeft = startButton
cancelButton.NextSelectionRight = leaveButton
cancelButton.NextSelectionUp = difficultyButtons.Insane
leaveButton.NextSelectionLeft = cancelButton

local function focusQueuePanel()
	if not UserInputService.GamepadEnabled or not panel.Visible then return end
	local selected = GuiService.SelectedObject
	-- Queue status republishes every second; preserve a valid controller selection
	-- instead of forcing focus back to Easy throughout the countdown.
	if selected and selected:IsA("GuiButton") and selected:IsDescendantOf(panel)
		and selected.Selectable and selected.Active then
		return
	end
	GuiService.SelectedObject = currentQueued and currentHost and difficultyButtons.Easy or leaveButton
end

local function updateScale()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	scale.Scale = math.clamp(math.min(viewport.X / 510, viewport.Y / 250), 0.68, 1)
end

local viewportConnection
local cameraConnection
local function bindCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	local camera = Workspace.CurrentCamera
	if camera then
		updateScale()
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
end
bindCamera()
cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)

local function updateDifficultyButtons()
	for _, button in pairs(difficultyButtons) do
		button.Active = currentQueued and currentHost and not currentStarted
		button.AutoButtonColor = currentQueued and currentHost and not currentStarted
		button.TextTransparency = 0
		local caption = button:FindFirstChild("DifficultyCaption")
		if caption then caption.TextTransparency = currentQueued and currentHost and not currentStarted and 0 or 0.48 end
	end
	leaveButton.NextSelectionUp = currentHost and difficultyButtons.Insane or leaveButton
	startButton.Visible = currentQueued and currentHost and not currentStarted
	cancelButton.Visible = currentQueued and currentHost and currentStarted
	startButton.Active = startButton.Visible
	cancelButton.Active = cancelButton.Visible
	countdownTrack.Visible = currentQueued and currentStarted
end

stateRemote.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	if data.Left == true then
		currentQueued = false
		currentHost = false
		currentStarted = false
		panel.Visible = false
		updateDifficultyButtons()
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
		return
	end

	currentQueued = data.Queued == true
	currentHost = currentQueued and data.HostUserId == player.UserId
	currentStarted = data.Started == true
	panel.Visible = true

	local mode = string.upper(data.Mode or ("QUEUE " .. tostring(data.Index or "")))
	title.Text = string.format("%s MODE  •  %d/%d", mode, data.Count or 0, data.Capacity or 4)
	status.TextColor3 = data.Error and PALETTE.Coral or (data.Launching and PALETTE.Lemon or PALETTE.Cream)
	local chosenDifficulty = tostring(data.Difficulty or "")
	for difficulty, outline in pairs(difficultyStrokes) do
		local selected = string.lower(chosenDifficulty) == string.lower(difficulty)
		outline.Color = selected and PALETTE.GoldLight or optionColors[difficulty]
		outline.Thickness = selected and 2.5 or 1.25
		outline.Transparency = selected and 0.02 or 0.18
	end
	local countdown = data.Countdown and (tostring(data.Countdown) .. "s") or nil
	if data.Error then
		status.Text = data.Error
	elseif data.Launching then
		status.Text = "MATCH IS DEPLOYING..."
	elseif not data.Difficulty then
		status.Text = currentHost and "YOU ARE HOST • SELECT A DIFFICULTY" or ("HOST: " .. (data.HostName or "Waiting"))
	elseif currentStarted then
		status.Text = string.upper(data.Difficulty) .. (countdown and (" • STARTS IN " .. countdown) or " • COUNTDOWN")
	else
		status.Text = string.upper(data.Difficulty) .. " • HOST CAN START WHEN PARTY IS FULL"
	end

	local names = type(data.Players) == "table" and data.Players or {}
	playersLabel.Text = "PARTY: " .. (#names > 0 and table.concat(names, "  •  ") or "—")
	leaveButton.Text = currentQueued and "LEAVE" or "CLOSE"
	leaveButton.BackgroundColor3 = currentQueued and PALETTE.Coral or PALETTE.Gold
	startButton.Visible = currentQueued and currentHost and not currentStarted
	cancelButton.Visible = currentQueued and currentHost and currentStarted
	local canStart = currentQueued and currentHost and not currentStarted
		and data.Count == data.Capacity and data.Difficulty ~= nil
	startButton.Active = canStart
	startButton.AutoButtonColor = canStart
	startButton.TextTransparency = canStart and 0 or 0.42
	startButton.Text = canStart and "START" or "WAIT"
	cancelButton.Active = cancelButton.Visible
	countdownTrack.Visible = currentQueued and currentStarted
	if countdownTrack.Visible then
		local remaining = math.clamp((tonumber(data.Countdown) or 0) / 20, 0, 1)
		countdownFill.Size = UDim2.fromScale(remaining, 1)
	else
		countdownFill.Size = UDim2.fromScale(1, 1)
	end
	updateDifficultyButtons()

	focusQueuePanel()
end)

UserInputService.GamepadConnected:Connect(function()
	task.defer(focusQueuePanel)
end)
UserInputService.LastInputTypeChanged:Connect(function(inputType)
	if tostring(inputType):find("Gamepad") then
		task.defer(focusQueuePanel)
	end
end)

player:GetAttributeChangedSignal("ChocoChaosLobbyQueue"):Connect(function()
	if player:GetAttribute("ChocoChaosLobbyQueue") == nil and currentQueued then
		currentQueued = false
		currentHost = false
		currentStarted = false
		panel.Visible = false
		updateDifficultyButtons()
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
	end
end)

gui.Destroying:Connect(function()
	if viewportConnection then viewportConnection:Disconnect() end
	if cameraConnection then cameraConnection:Disconnect() end
end)
